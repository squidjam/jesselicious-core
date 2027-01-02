import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/gemini_byok_provider.dart';

void main() {
  const provider = GeminiByokProvider();
  final config = ByokAiConfig(
    providerId: AiProviderId.gemini,
    model: 'gemini-3.5-flash-lite',
    endpoint: Uri.parse('https://generativelanguage.googleapis.com/v1beta'),
    schemaVersion: ByokAiConfig.currentSchemaVersion,
  );

  test('builds exact Gemini system, user, image, and generation parts', () {
    final request = ByokRequest(
      requestId: 'request-1',
      workflowId: AiWorkflowId.foodFromLabel,
      systemText: 'Return the food schema as JSON.',
      userText: 'Read this label.',
      dataCategories: const ['food label'],
      attachments: [
        ByokAttachment(name: 'label.jpg', mimeType: 'image/jpeg', bytes: [1, 2, 3]),
      ],
    );

    final result = provider.buildRequest(config: config, request: request);
    final body = jsonDecode(utf8.decode(result.bodyBytes)) as Map<String, dynamic>;
    final contents = body['contents'] as List;
    final userParts = (contents.single as Map)['parts'] as List;

    expect(result.method, 'POST');
    expect(result.uri.host, 'generativelanguage.googleapis.com');
    expect(result.uri.path, '/v1beta/models/gemini-3.5-flash-lite:generateContent');
    expect(result.uri.query, isEmpty);
    expect(body['systemInstruction']['parts'].single['text'], request.systemText);
    expect(userParts.first['text'], request.userText);
    expect(userParts.last['inlineData'], {
      'mimeType': 'image/jpeg',
      'data': base64Encode([1, 2, 3]),
    });
    expect(body['generationConfig'], {
      'responseMimeType': 'application/json',
      'maxOutputTokens': byokMaxOutputTokens,
    });
    expect(result.toString(), isNot(contains(request.userText)));
  });

  test('rejects invalid model IDs and over-limit request text', () {
    final badModel = ByokAiConfig(
      providerId: AiProviderId.gemini,
      model: '../other-host',
      endpoint: config.endpoint,
      schemaVersion: config.schemaVersion,
    );
    final request = ByokRequest(
      requestId: 'request-2',
      workflowId: AiWorkflowId.mealPlan,
      systemText: List.filled(byokMaxTextBytes, 'x').join(),
      userText: 'y',
      dataCategories: const [],
    );

    expect(
      () => provider.buildRequest(config: badModel, request: request),
      throwsA(isA<ByokPreviewException>()),
    );
    expect(
      () => provider.buildRequest(config: config, request: request),
      throwsA(
        isA<ByokPreviewException>().having((error) => error.kind, 'kind', ByokFailureKind.requestTooLarge),
      ),
    );
  });

  test('extracts text only from the first candidate', () {
    final response = provider.parseResponse(
      statusCode: 200,
      responseBytes: utf8.encode(
        jsonEncode({
          'candidates': [
            {
              'finishReason': 'STOP',
              'content': {
                'parts': [
                  {'text': '{"food":"apple"}'},
                  {'text': ' continued'},
                ],
              },
            },
            {
              'content': {
                'parts': [
                  {'text': 'must not be used'},
                ],
              },
            },
          ],
        }),
      ),
    );

    expect((response as ByokSuccess).text, '{"food":"apple"} continued');
  });

  test('maps status, safety, truncation, and malformed responses to typed failures', () {
    ByokFailureKind failureFor(int status) =>
        (provider.parseResponse(statusCode: status, responseBytes: const []) as ByokFailure).kind;

    expect(failureFor(401), ByokFailureKind.authentication);
    expect(failureFor(403), ByokFailureKind.permission);
    expect(failureFor(404), ByokFailureKind.modelUnavailable);
    expect(failureFor(429), ByokFailureKind.rateLimited);
    expect(failureFor(503), ByokFailureKind.providerUnavailable);
    expect(
      provider.parseResponse(statusCode: 200, responseBytes: utf8.encode('{bad')),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.invalidProviderResponse),
    );
    expect(
      provider.parseResponse(
        statusCode: 200,
        responseBytes: utf8.encode(
          jsonEncode({
            'candidates': [
              {'finishReason': 'MAX_TOKENS', 'content': {'parts': []}},
            ],
          }),
        ),
      ),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.incompleteResponse),
    );
    expect(
      provider.parseResponse(
        statusCode: 200,
        responseBytes: utf8.encode(jsonEncode({'promptFeedback': {'blockReason': 'SAFETY'}})),
      ),
      isA<ByokFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.blocked),
    );
  });
}
