import 'dart:convert';

import 'byok_ai_transport.dart';
import 'byok_ai_types.dart';
import 'byok_provider_adapter.dart';

final class OpenAiCompatibleByokProvider implements ByokProviderAdapter {
  const OpenAiCompatibleByokProvider();

  static const String protocolVersion = 'openai-chat-completions-v1';

  @override
  AiProviderId get id => AiProviderId.openAi;

  @override
  String get displayName => AiProviderId.openAi.displayName;

  @override
  String get protocolVersionId => protocolVersion;

  @override
  Uri endpointFor(ByokAiConfig config) {
    _validateConfig(config);
    return config.endpoint.replace(
      path: '${config.endpoint.path}/chat/completions',
      query: null,
      fragment: null,
    );
  }

  @override
  ByokProviderRequest buildRequest({required ByokAiConfig config, required ByokRequest request}) {
    _validateConfig(config);
    final validationError = request.validationError;
    if (validationError != null) {
      throw ByokPreviewException(_failureForValidation(validationError));
    }

    final userContent = <Map<String, Object?>>[
      {'type': 'text', 'text': request.userText},
      for (final attachment in request.attachments)
        {
          'type': 'image_url',
          'image_url': {'url': 'data:${attachment.mimeType};base64,${base64Encode(attachment.bytes)}'},
        },
    ];
    final bodyBytes = utf8.encode(
      jsonEncode({
        'model': config.model,
        'messages': [
          {'role': 'system', 'content': request.systemText},
          {'role': 'user', 'content': userContent},
        ],
        'response_format': {'type': 'json_object'},
        'max_completion_tokens': request.maxOutputTokens,
      }),
    );
    if (bodyBytes.length > byokMaxSerializedRequestBytes) {
      throw const ByokPreviewException(ByokFailureKind.requestTooLarge);
    }
    return ByokProviderRequest(
      method: 'POST',
      uri: endpointFor(config),
      bodyBytes: bodyBytes,
      credentialAuth: ByokCredentialAuth.bearerToken,
    );
  }

  @override
  ByokResult parseResponse({required int statusCode, required List<int> responseBytes}) {
    if (statusCode < 200 || statusCode >= 300) {
      return ByokFailure(_failureForStatus(statusCode), httpStatus: statusCode);
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(responseBytes));
    } on FormatException {
      return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    }
    if (decoded is! Map) return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map) {
      return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    }
    final choice = choices.first as Map;
    if (choice['finish_reason'] == 'length') return const ByokFailure(ByokFailureKind.incompleteResponse);
    final message = choice['message'];
    if (message is! Map) return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    if (message['refusal'] is String && (message['refusal'] as String).isNotEmpty) {
      return const ByokFailure(ByokFailureKind.blocked);
    }
    final content = message['content'];
    if (content is! String || content.isEmpty) {
      return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    }
    return ByokSuccess(content);
  }

  void _validateConfig(ByokAiConfig config) {
    if (!config.isValid || config.providerId != AiProviderId.openAi) {
      throw const ByokPreviewException(ByokFailureKind.invalidConfiguration);
    }
  }

  ByokFailureKind _failureForStatus(int statusCode) => switch (statusCode) {
    401 => ByokFailureKind.authentication,
    403 => ByokFailureKind.permission,
    404 => ByokFailureKind.modelUnavailable,
    429 => ByokFailureKind.rateLimited,
    >= 500 => ByokFailureKind.providerUnavailable,
    _ => ByokFailureKind.invalidProviderResponse,
  };

  ByokFailureKind _failureForValidation(ByokRequestValidationError error) => switch (error) {
    ByokRequestValidationError.textTooLarge ||
    ByokRequestValidationError.tooManyAttachments ||
    ByokRequestValidationError.attachmentTooLarge ||
    ByokRequestValidationError.serializedRequestTooLarge => ByokFailureKind.requestTooLarge,
    ByokRequestValidationError.missingRequestId ||
    ByokRequestValidationError.unsupportedAttachmentType ||
    ByokRequestValidationError.invalidAttachmentBytes => ByokFailureKind.invalidRequest,
  };
}
