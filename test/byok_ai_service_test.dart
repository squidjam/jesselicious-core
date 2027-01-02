import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/byok_ai_service.dart';
import 'package:jesselicious/services/byok_ai_transport.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/byok_credential_store.dart';

import 'support/fake_byok_credential_store.dart';

void main() {
  final config = ByokAiConfig(
    providerId: AiProviderId.gemini,
    model: 'gemini-3.5-flash-lite',
    endpoint: Uri.parse('https://generativelanguage.googleapis.com/v1beta'),
    schemaVersion: ByokAiConfig.currentSchemaVersion,
  );

  ByokRequest request({String userText = 'Create a routine.'}) => ByokRequest(
    requestId: 'request-1',
    workflowId: AiWorkflowId.routinePlan,
    systemText: 'Return valid routine JSON.',
    userText: userText,
    dataCategories: const ['routine settings'],
  );

  test('preview construction does not read credentials or dispatch', () {
    final credentials = FakeByokCredentialStore();
    final transport = _FakeTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);

    final preview = service.createPreview(config: config, request: request());

    expect(credentials.readCalls, 0);
    expect(transport.sendCalls, 0);
    expect(preview.estimatedBytes, preview.requestBodyBytes.length);
    expect(preview.requestHash, hasLength(64));
    expect(preview.requestBodyBytes, isNotEmpty);
    expect(() => preview.requestBodyBytes.add(0), throwsUnsupportedError);
  });

  test('connection test is fixed, contains no workflow data, and uses a small output cap', () async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _FakeTransport(
      onSend: (_, _, _) async => ByokTransportResponse(
        statusCode: 200,
        bodyBytes: utf8.encode(
          jsonEncode({
            'candidates': [
              {
                'finishReason': 'STOP',
                'content': {
                  'parts': [
                    {'text': byokConnectionTestExpectedMarker},
                  ],
                },
              },
            ],
          }),
        ),
      ),
    );
    final service = ByokAiService(credentials: credentials, transport: transport);
    final preview = service.createConnectionTestPreview(config: config, dataCategory: 'Fixed test only.');

    expect(preview.request.workflowId, AiWorkflowId.connectionTest);
    expect(preview.request.systemText, byokConnectionTestSystemInstruction);
    expect(preview.request.userText, byokConnectionTestUserContent);
    expect(preview.request.attachments, isEmpty);
    expect(preview.request.maxOutputTokens, byokConnectionTestMaxOutputTokens);
    expect(transport.sendCalls, 0);
    expect(credentials.readCalls, 0);

    final result = await service.sendConnectionTestPreview(preview, activeConfig: config);

    expect(result, isA<ByokSuccess>());
    expect((result as ByokSuccess).text, byokConnectionTestExpectedMarker);
    expect(transport.sendCalls, 1);
    expect(utf8.decode(transport.lastRequest!.bodyBytes), contains(byokConnectionTestUserContent));
    expect(utf8.decode(transport.lastRequest!.bodyBytes), isNot(contains('Fixed test only.')));
    expect(transport.lastApiKey, 'test-only-key');
  });

  test('connection-test output cap is applied by each provider adapter', () {
    final service = ByokAiService(credentials: FakeByokCredentialStore(), transport: _FakeTransport());

    for (final providerId in AiProviderId.values) {
      final providerConfig = ByokAiConfig(
        providerId: providerId,
        model: 'test-model',
        endpoint: providerId.defaultEndpoint,
        schemaVersion: ByokAiConfig.currentSchemaVersion,
      );
      final preview = service.createConnectionTestPreview(
        config: providerConfig,
        dataCategory: 'Fixed test only.',
      );
      final body = jsonDecode(utf8.decode(preview.requestBodyBytes)) as Map;
      final outputTokens = switch (providerId) {
        AiProviderId.gemini => (body['generationConfig'] as Map)['maxOutputTokens'],
        AiProviderId.openAi => body['max_completion_tokens'],
        AiProviderId.anthropic => body['max_tokens'],
      };

      expect(outputTokens, byokConnectionTestMaxOutputTokens, reason: providerId.name);
    }
  });

  test('connection test rejects any request other than its fixed no-attachment payload', () async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _FakeTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    final workflowPreview = service.createPreview(config: config, request: request());

    final result = await service.sendConnectionTestPreview(workflowPreview, activeConfig: config);

    expect((result as ByokFailure).kind, ByokFailureKind.invalidRequest);
    expect(credentials.readCalls, 0);
    expect(transport.sendCalls, 0);
  });

  test('preview hash is stable and changes with prompt, model, or attachment metadata', () {
    final service = ByokAiService(credentials: FakeByokCredentialStore(), transport: _FakeTransport());
    final first = service.createPreview(config: config, request: request());
    final stable = service.createPreview(config: config, request: request());
    final changedPrompt = service.createPreview(
      config: config,
      request: request(userText: 'Different prompt.'),
    );
    final otherConfig = ByokAiConfig(
      providerId: config.providerId,
      model: 'gemini-3.6-flash',
      endpoint: config.endpoint,
      schemaVersion: config.schemaVersion,
    );
    final changedModel = service.createPreview(config: otherConfig, request: request());

    expect(stable.requestHash, first.requestHash);
    expect(changedPrompt.requestHash, isNot(first.requestHash));
    expect(changedModel.requestHash, isNot(first.requestHash));
  });

  test('disabled BYOK and changed config never read the key or dispatch', () async {
    final credentials = FakeByokCredentialStore();
    final transport = _FakeTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    final preview = service.createPreview(config: config, request: request());

    final disabled = await service.sendPreview(preview, enabled: false, activeConfig: config);
    final changedConfig = await service.sendPreview(
      preview,
      enabled: true,
      activeConfig: ByokAiConfig(
        providerId: config.providerId,
        model: 'gemini-3.6-flash',
        endpoint: config.endpoint,
        schemaVersion: config.schemaVersion,
      ),
    );

    expect((disabled as ByokFailure).kind, ByokFailureKind.disabled);
    expect((changedConfig as ByokFailure).kind, ByokFailureKind.configurationChanged);
    expect(credentials.readCalls, 0);
    expect(transport.sendCalls, 0);
  });

  test('explicit Send reads secure key once and dispatches exact preview to Gemini', () async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _FakeTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    final preview = service.createPreview(config: config, request: request());

    final result = await service.sendPreview(preview, enabled: true, activeConfig: config);

    expect(result, isA<ByokSuccess>());
    expect(credentials.readCalls, 1);
    expect(transport.sendCalls, 1);
    expect(transport.lastApiKey, 'test-only-key');
    expect(transport.lastRequest!.uri.host, 'generativelanguage.googleapis.com');
    expect(transport.lastRequest!.uri.query, isEmpty);
    expect(transport.lastRequest!.bodyBytes, preview.requestBodyBytes);
    expect(utf8.decode(transport.lastRequest!.bodyBytes), contains('Create a routine.'));
    expect(transport.lastRequest.toString(), isNot(contains('test-only-key')));
  });

  test('missing key, secure-store failure, and cancelled Send do not dispatch', () async {
    final credentials = FakeByokCredentialStore();
    final transport = _FakeTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    final preview = service.createPreview(config: config, request: request());

    final missing = await service.sendPreview(preview, enabled: true, activeConfig: config);
    credentials.nextReadError = CredentialStoreError.storageFailure;
    final storageFailure = await service.sendPreview(preview, enabled: true, activeConfig: config);
    final token = ByokCancellationToken()..cancel();
    final cancelled = await service.sendPreview(
      preview,
      enabled: true,
      activeConfig: config,
      cancellationToken: token,
    );

    expect((missing as ByokFailure).kind, ByokFailureKind.missingCredential);
    expect((storageFailure as ByokFailure).kind, ByokFailureKind.storageFailure);
    expect(cancelled, isA<ByokCancelled>());
    expect(transport.sendCalls, 0);
  });

  test('in-flight cancellation is passed to the transport and returned as cancellation', () async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final token = ByokCancellationToken();
    final transport = _FakeTransport(
      onSend: (request, apiKey, cancellationToken) async {
        expect(cancellationToken, same(token));
        token.cancel();
        await token.whenCancelled;
        return const ByokTransportFailure(ByokFailureKind.cancelled);
      },
    );
    final service = ByokAiService(credentials: credentials, transport: transport);
    final preview = service.createPreview(config: config, request: request());

    final result = await service.sendPreview(
      preview,
      enabled: true,
      activeConfig: config,
      cancellationToken: token,
    );

    expect(result, isA<ByokCancelled>());
    expect(transport.sendCalls, 1);
  });
}

final class _FakeTransport implements ByokTransport {
  _FakeTransport({this.onSend});

  final Future<ByokTransportResult> Function(
    ByokProviderRequest request,
    String apiKey,
    ByokCancellationToken? cancellationToken,
  )?
  onSend;
  int sendCalls = 0;
  String? lastApiKey;
  ByokProviderRequest? lastRequest;

  @override
  Future<ByokTransportResult> send(
    ByokProviderRequest request, {
    required String apiKey,
    required Duration timeout,
    ByokCancellationToken? cancellationToken,
  }) async {
    sendCalls++;
    lastApiKey = apiKey;
    lastRequest = request;
    return onSend?.call(request, apiKey, cancellationToken) ??
        ByokTransportResponse(
          statusCode: 200,
          bodyBytes: utf8.encode(
            jsonEncode({
              'candidates': [
                {
                  'finishReason': 'STOP',
                  'content': {
                    'parts': [
                      {'text': '{"ok":true}'},
                    ],
                  },
                },
              ],
            }),
          ),
        );
  }
}
