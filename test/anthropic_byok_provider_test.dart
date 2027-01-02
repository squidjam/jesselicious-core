import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/anthropic_byok_provider.dart';
import 'package:jesselicious/services/byok_ai_service.dart';
import 'package:jesselicious/services/byok_ai_transport.dart';
import 'package:jesselicious/services/byok_ai_types.dart';

import 'support/fake_byok_credential_store.dart';

void main() {
  const provider = AnthropicByokProvider();
  final config = ByokAiConfig(
    providerId: AiProviderId.anthropic,
    model: 'claude-test-model',
    endpoint: AiProviderId.anthropic.defaultEndpoint,
    schemaVersion: ByokAiConfig.currentSchemaVersion,
  );

  ByokRequest request({String userText = 'Read this label.'}) => ByokRequest(
    requestId: 'anthropic-request-1',
    workflowId: AiWorkflowId.foodFromLabel,
    systemText: 'Return the food schema as JSON.',
    userText: userText,
    dataCategories: const ['food label'],
    attachments: [
      ByokAttachment(name: 'label.jpg', mimeType: 'image/jpeg', bytes: [1, 2, 3]),
    ],
  );

  test('builds exact Anthropic Messages request with separate system text and image blocks', () {
    final providerRequest = provider.buildRequest(config: config, request: request());
    final body = jsonDecode(utf8.decode(providerRequest.bodyBytes)) as Map<String, dynamic>;
    final messages = body['messages'] as List;
    final content = (messages.single as Map)['content'] as List;

    expect(providerRequest.method, 'POST');
    expect(providerRequest.uri, Uri.parse('https://api.anthropic.com/v1/messages'));
    expect(providerRequest.credentialAuth, ByokCredentialAuth.anthropicApiKey);
    expect(body['model'], config.model);
    expect(body['system'], request().systemText);
    expect(messages.single['role'], 'user');
    expect(content[0], {'type': 'text', 'text': 'Read this label.'});
    expect(content[1], {
      'type': 'image',
      'source': {
        'type': 'base64',
        'media_type': 'image/jpeg',
        'data': base64Encode([1, 2, 3]),
      },
    });
    expect(body['max_tokens'], byokMaxOutputTokens);
    expect(body.containsKey('tools'), isFalse);
    expect(providerRequest.toString(), isNot(contains('Read this label.')));
  });

  test('rejects unsafe configuration and over-limit prompts', () {
    final unsafe = ByokAiConfig(
      providerId: AiProviderId.anthropic,
      model: config.model,
      endpoint: Uri.parse('https://api.anthropic.com.attacker.example/v1'),
      schemaVersion: config.schemaVersion,
    );
    final oversized = ByokRequest(
      requestId: 'too-large',
      workflowId: AiWorkflowId.mealPlan,
      systemText: List.filled(byokMaxTextBytes, 'x').join(),
      userText: 'y',
      dataCategories: const [],
    );

    expect(
      () => provider.buildRequest(config: unsafe, request: request()),
      throwsA(isA<ByokPreviewException>()),
    );
    expect(
      () => provider.buildRequest(config: config, request: oversized),
      throwsA(
        isA<ByokPreviewException>().having((error) => error.kind, 'kind', ByokFailureKind.requestTooLarge),
      ),
    );
  });

  test('parses text blocks and maps refusal, truncation, and provider errors', () {
    final success = provider.parseResponse(
      statusCode: 200,
      responseBytes: utf8.encode(
        jsonEncode({
          'content': [
            {'type': 'text', 'text': '{"food":'},
            {'type': 'text', 'text': '"apple"}'},
          ],
          'stop_reason': 'end_turn',
        }),
      ),
    );
    expect((success as ByokSuccess).text, '{"food":"apple"}');

    ByokFailureKind failureFor(int status) =>
        (provider.parseResponse(statusCode: status, responseBytes: const []) as ByokFailure).kind;
    expect(failureFor(401), ByokFailureKind.authentication);
    expect(failureFor(403), ByokFailureKind.permission);
    expect(failureFor(404), ByokFailureKind.modelUnavailable);
    expect(failureFor(413), ByokFailureKind.requestTooLarge);
    expect(failureFor(429), ByokFailureKind.rateLimited);
    expect(failureFor(529), ByokFailureKind.providerUnavailable);
    expect(
      provider.parseResponse(
        statusCode: 200,
        responseBytes: utf8.encode(jsonEncode({'content': [], 'stop_reason': 'max_tokens'})),
      ),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.incompleteResponse),
    );
    expect(
      provider.parseResponse(
        statusCode: 200,
        responseBytes: utf8.encode(
          jsonEncode({
            'content': [
              {'type': 'text', 'text': 'I cannot help with that request.'},
            ],
            'stop_reason': 'refusal',
          }),
        ),
      ),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.blocked),
    );
    expect(
      provider.parseResponse(statusCode: 200, responseBytes: utf8.encode('{bad')),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.invalidProviderResponse),
    );
  });

  test('serializes Anthropic configuration and sends only its provider-bound key', () async {
    final restored = ByokAiConfig.tryFromJson(config.toJson());
    expect(restored?.providerId, AiProviderId.anthropic);
    expect(restored?.endpoint, config.endpoint);

    final credentials = FakeByokCredentialStore();
    await credentials.save('test-anthropic-key', providerId: AiProviderId.anthropic);
    final transport = _CapturingTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    final preview = service.createPreview(config: config, request: request());

    expect(preview.endpoint, Uri.parse('https://api.anthropic.com/v1/messages'));
    expect(await service.sendPreview(preview, enabled: true, activeConfig: config), isA<ByokSuccess>());
    expect(transport.sendCalls, 1);
    expect(transport.lastRequest!.credentialAuth, ByokCredentialAuth.anthropicApiKey);
    expect(transport.lastRequest!.uri.host, 'api.anthropic.com');
    expect(transport.lastApiKey, 'test-anthropic-key');
  });

  test('service does not send a Gemini key for an Anthropic configuration', () async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-gemini-key');
    credentials.resetCallCounts();
    final transport = _CapturingTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    final preview = service.createPreview(config: config, request: request());

    final result = await service.sendPreview(preview, enabled: true, activeConfig: config);

    expect(
      result,
      isA<ByokFailure>().having(
        (failure) => failure.kind,
        'kind',
        ByokFailureKind.credentialProviderMismatch,
      ),
    );
    expect(credentials.readCalls, 1);
    expect(transport.sendCalls, 0);
  });
}

final class _CapturingTransport implements ByokTransport {
  int sendCalls = 0;
  ByokProviderRequest? lastRequest;
  String? lastApiKey;

  @override
  Future<ByokTransportResult> send(
    ByokProviderRequest request, {
    required String apiKey,
    required Duration timeout,
    ByokCancellationToken? cancellationToken,
  }) async {
    sendCalls++;
    lastRequest = request;
    lastApiKey = apiKey;
    return ByokTransportResponse(
      statusCode: 200,
      bodyBytes: utf8.encode(
        jsonEncode({
          'content': [
            {'type': 'text', 'text': '{"result":"ok"}'},
          ],
          'stop_reason': 'end_turn',
        }),
      ),
    );
  }
}
