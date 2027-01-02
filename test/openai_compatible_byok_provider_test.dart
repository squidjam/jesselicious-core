import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/byok_ai_service.dart';
import 'package:jesselicious/services/byok_ai_transport.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/openai_compatible_byok_provider.dart';

import 'support/fake_byok_credential_store.dart';

void main() {
  const provider = OpenAiCompatibleByokProvider();
  final config = ByokAiConfig(
    providerId: AiProviderId.openAi,
    model: 'gpt-4.1-mini',
    endpoint: AiProviderId.openAi.defaultEndpoint,
    schemaVersion: ByokAiConfig.currentSchemaVersion,
  );

  ByokRequest request({String userText = 'Read this label.'}) => ByokRequest(
    requestId: 'openai-request-1',
    workflowId: AiWorkflowId.foodFromLabel,
    systemText: 'Return the food schema as JSON.',
    userText: userText,
    dataCategories: const ['food label'],
    attachments: [
      ByokAttachment(name: 'label.jpg', mimeType: 'image/jpeg', bytes: [1, 2, 3]),
    ],
  );

  test('builds exact OpenAI chat request with system, user, JSON mode, and image data URI', () {
    final providerRequest = provider.buildRequest(config: config, request: request());
    final body = jsonDecode(utf8.decode(providerRequest.bodyBytes)) as Map<String, dynamic>;
    final messages = body['messages'] as List;
    final userContent = (messages[1] as Map)['content'] as List;

    expect(providerRequest.method, 'POST');
    expect(providerRequest.uri, Uri.parse('https://api.openai.com/v1/chat/completions'));
    expect(providerRequest.credentialAuth, ByokCredentialAuth.bearerToken);
    expect(body['model'], config.model);
    expect(messages[0], {'role': 'system', 'content': 'Return the food schema as JSON.'});
    expect((userContent[0] as Map)['text'], 'Read this label.');
    expect((userContent[1] as Map)['image_url'], {'url': 'data:image/jpeg;base64,AQID'});
    expect(body['response_format'], {'type': 'json_object'});
    expect(body['max_completion_tokens'], byokMaxOutputTokens);
    expect(providerRequest.toString(), isNot(contains('Read this label.')));
  });

  test('rejects invalid config and over-limit request without changing provider host', () {
    final unsafe = ByokAiConfig(
      providerId: AiProviderId.openAi,
      model: config.model,
      endpoint: Uri.parse('https://api.openai.com.evil.example/v1'),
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

  test('parses only first completion and maps errors, refusal, and truncation', () {
    final success = provider.parseResponse(
      statusCode: 200,
      responseBytes: utf8.encode(
        jsonEncode({
          'choices': [
            {
              'finish_reason': 'stop',
              'message': {'content': '{"food":"apple"}'},
            },
            {
              'finish_reason': 'stop',
              'message': {'content': 'not used'},
            },
          ],
        }),
      ),
    );
    expect((success as ByokSuccess).text, '{"food":"apple"}');
    expect(
      provider.parseResponse(
        statusCode: 200,
        responseBytes: utf8.encode(
          jsonEncode({
            'choices': [
              {
                'finish_reason': 'length',
                'message': {'content': '{}'},
              },
            ],
          }),
        ),
      ),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.incompleteResponse),
    );
    expect(
      provider.parseResponse(
        statusCode: 200,
        responseBytes: utf8.encode(
          jsonEncode({
            'choices': [
              {
                'finish_reason': 'stop',
                'message': {'refusal': 'declined', 'content': null},
              },
            ],
          }),
        ),
      ),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.blocked),
    );
    expect(
      provider.parseResponse(statusCode: 401, responseBytes: const []),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.authentication),
    );
    expect(
      provider.parseResponse(statusCode: 429, responseBytes: const []),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.rateLimited),
    );
  });

  test('service previews and sends OpenAI with its bound key through the shared boundary', () async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-openai-key', providerId: AiProviderId.openAi);
    final transport = _CapturingTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    final preview = service.createPreview(config: config, request: request());

    expect(preview.endpoint, Uri.parse('https://api.openai.com/v1/chat/completions'));
    final result = await service.sendPreview(preview, enabled: true, activeConfig: config);

    expect(result, isA<ByokSuccess>());
    expect(transport.sendCalls, 1);
    expect(transport.lastRequest!.credentialAuth, ByokCredentialAuth.bearerToken);
    expect(transport.lastRequest!.uri.host, 'api.openai.com');
    expect(transport.lastApiKey, 'test-openai-key');
  });

  test('service does not read or send a Gemini key for an OpenAI configuration', () async {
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
          'choices': [
            {
              'finish_reason': 'stop',
              'message': {'content': '{"result":"ok"}'},
            },
          ],
        }),
      ),
    );
  }
}
