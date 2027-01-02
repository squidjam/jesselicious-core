import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'byok_ai_transport.dart';
import 'byok_ai_types.dart';
import 'anthropic_byok_provider.dart';
import 'byok_credential_store.dart';
import 'gemini_byok_provider.dart';
import 'openai_compatible_byok_provider.dart';
import 'byok_provider_adapter.dart';

const String byokConnectionTestExpectedMarker = '{"jesselicious_byok_test":"ok"}';
const String byokConnectionTestSystemInstruction =
    'Return exactly this JSON object with no Markdown or explanation: $byokConnectionTestExpectedMarker';
const String byokConnectionTestUserContent =
    'Perform the Jesselicious BYOK connection check and return the required marker.';

final class ByokAiService {
  ByokAiService({
    required ByokCredentialStore credentials,
    ByokTransport? transport,
    List<ByokProviderAdapter> providers = const [
      GeminiByokProvider(),
      OpenAiCompatibleByokProvider(),
      AnthropicByokProvider(),
    ],
  }) : _credentials = credentials,
       _transport = transport ?? HttpByokTransport(),
       _providers = {for (final provider in providers) provider.id: provider};

  final ByokCredentialStore _credentials;
  final ByokTransport _transport;
  final Map<AiProviderId, ByokProviderAdapter> _providers;

  Future<CredentialStoreResult<void>> saveCredential(
    String key, {
    AiProviderId providerId = AiProviderId.gemini,
  }) => _credentials.save(key, providerId: providerId);

  Future<CredentialStoreResult<String?>> readCredential({AiProviderId providerId = AiProviderId.gemini}) =>
      _credentials.read(providerId: providerId);

  Future<CredentialStoreResult<void>> removeCredential() => _credentials.delete();

  Future<CredentialStoreResult<bool>> hasCredential({AiProviderId providerId = AiProviderId.gemini}) =>
      _credentials.hasCredential(providerId: providerId);

  ByokPreview createPreview({required ByokAiConfig config, required ByokRequest request}) {
    final provider = _providerFor(config.providerId);
    final providerRequest = provider.buildRequest(config: config, request: request);
    final bodyBytes = providerRequest.bodyBytes;
    final input = utf8.encode(
      jsonEncode({
        'protocol': provider.protocolVersionId,
        'provider': config.providerId.name,
        'model': config.model,
        'endpoint': providerRequest.uri.toString(),
        'schemaVersion': config.schemaVersion,
        'requestId': request.requestId,
        'workflow': request.workflowId.name,
        'dataCategories': request.dataCategories,
        'attachments': [
          for (final attachment in request.attachments)
            {'name': attachment.name, 'mimeType': attachment.mimeType, 'byteLength': attachment.bytes.length},
        ],
        'bodySha256': sha256.convert(bodyBytes).toString(),
      }),
    );
    final hashInput = BytesBuilder(copy: false)
      ..add(input)
      ..addByte(0)
      ..add(bodyBytes);
    final textBytes = utf8.encode(request.systemText).length + utf8.encode(request.userText).length;
    return ByokPreview(
      requestId: request.requestId,
      config: config,
      endpoint: providerRequest.uri,
      request: request,
      requestHash: sha256.convert(hashInput.takeBytes()).toString(),
      estimatedBytes: bodyBytes.length,
      estimatedTokens: (textBytes + 3) ~/ 4,
      requestBodyBytes: bodyBytes,
    );
  }

  ByokPreview createConnectionTestPreview({required ByokAiConfig config, required String dataCategory}) =>
      createPreview(
        config: config,
        request: ByokRequest(
          requestId: 'byok-connection-test',
          workflowId: AiWorkflowId.connectionTest,
          systemText: byokConnectionTestSystemInstruction,
          userText: byokConnectionTestUserContent,
          dataCategories: [dataCategory],
          maxOutputTokens: byokConnectionTestMaxOutputTokens,
        ),
      );

  Future<ByokResult> sendConnectionTestPreview(
    ByokPreview preview, {
    required ByokAiConfig? activeConfig,
    ByokCancellationToken? cancellationToken,
  }) {
    final request = preview.request;
    if (request.workflowId != AiWorkflowId.connectionTest ||
        request.systemText != byokConnectionTestSystemInstruction ||
        request.userText != byokConnectionTestUserContent ||
        request.attachments.isNotEmpty ||
        request.maxOutputTokens != byokConnectionTestMaxOutputTokens) {
      return Future.value(const ByokFailure(ByokFailureKind.invalidRequest));
    }
    return sendPreview(
      preview,
      enabled: true,
      activeConfig: activeConfig,
      cancellationToken: cancellationToken,
    );
  }

  Future<ByokResult> sendPreview(
    ByokPreview preview, {
    required bool enabled,
    required ByokAiConfig? activeConfig,
    ByokCancellationToken? cancellationToken,
  }) async {
    if (!enabled) return const ByokFailure(ByokFailureKind.disabled);
    if (cancellationToken?.isCancelled == true) return const ByokCancelled();
    if (activeConfig == null || !_sameConfig(preview.config, activeConfig)) {
      return const ByokFailure(ByokFailureKind.configurationChanged);
    }

    final ByokPreview currentPreview;
    try {
      currentPreview = createPreview(config: activeConfig, request: preview.request);
    } on ByokPreviewException catch (error) {
      return ByokFailure(error.kind);
    } catch (_) {
      return const ByokFailure(ByokFailureKind.invalidRequest);
    }
    if (currentPreview.requestHash != preview.requestHash ||
        !_sameBytes(currentPreview.requestBodyBytes, preview.requestBodyBytes)) {
      return const ByokFailure(ByokFailureKind.configurationChanged);
    }

    final Object credentialOrCancellation;
    try {
      final credentialRead = _credentials.read(providerId: activeConfig.providerId);
      credentialOrCancellation = await Future.any<Object>([
        credentialRead,
        if (cancellationToken != null)
          cancellationToken.whenCancelled.then((_) => const _ByokCancellationSignal()),
      ]);
    } catch (_) {
      return const ByokFailure(ByokFailureKind.storageFailure);
    }
    if (credentialOrCancellation is _ByokCancellationSignal || cancellationToken?.isCancelled == true) {
      return const ByokCancelled();
    }
    if (credentialOrCancellation is! CredentialStoreResult<String?>) {
      return const ByokFailure(ByokFailureKind.storageFailure);
    }
    if (credentialOrCancellation is CredentialStoreFailure<String?>) {
      return ByokFailure(switch (credentialOrCancellation.error) {
        CredentialStoreError.unsupportedPlatform => ByokFailureKind.unsupportedPlatform,
        CredentialStoreError.providerMismatch => ByokFailureKind.credentialProviderMismatch,
        _ => ByokFailureKind.storageFailure,
      });
    }
    final apiKey = (credentialOrCancellation as CredentialStoreSuccess<String?>).value;
    if (apiKey == null || apiKey.isEmpty) {
      return const ByokFailure(ByokFailureKind.missingCredential);
    }
    if (apiKey.trim() != apiKey || RegExp(r'\s').hasMatch(apiKey)) {
      return const ByokFailure(ByokFailureKind.invalidCredential);
    }
    if (cancellationToken?.isCancelled == true) return const ByokCancelled();

    final provider = _providerFor(activeConfig.providerId);
    final providerRequest = provider.buildRequest(config: activeConfig, request: preview.request);
    if (!_sameBytes(providerRequest.bodyBytes, preview.requestBodyBytes)) {
      return const ByokFailure(ByokFailureKind.configurationChanged);
    }
    final ByokTransportResult transportResult;
    try {
      transportResult = await _transport.send(
        providerRequest,
        apiKey: apiKey,
        timeout: byokRequestTimeout,
        cancellationToken: cancellationToken,
      );
    } catch (_) {
      return const ByokFailure(ByokFailureKind.offline);
    }
    if (transportResult case ByokTransportFailure(:final kind)) {
      return kind == ByokFailureKind.cancelled ? const ByokCancelled() : ByokFailure(kind);
    }
    final response = transportResult as ByokTransportResponse;
    return provider.parseResponse(statusCode: response.statusCode, responseBytes: response.bodyBytes);
  }

  ByokProviderAdapter _providerFor(AiProviderId id) {
    final provider = _providers[id];
    if (provider == null) throw const ByokPreviewException(ByokFailureKind.invalidConfiguration);
    return provider;
  }

  bool _sameConfig(ByokAiConfig a, ByokAiConfig b) =>
      a.providerId == b.providerId &&
      a.model == b.model &&
      a.endpoint == b.endpoint &&
      a.schemaVersion == b.schemaVersion;

  bool _sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }
}

final class _ByokCancellationSignal {
  const _ByokCancellationSignal();
}
