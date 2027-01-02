import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final config = ByokAiConfig(
    providerId: AiProviderId.gemini,
    model: 'gemini-3.5-flash-lite',
    endpoint: Uri.parse('https://generativelanguage.googleapis.com/v1beta'),
    schemaVersion: 1,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
  });

  group('BYOK value types', () {
    test('configuration round-trips without credential fields', () {
      final decoded = ByokAiConfig.tryFromJson(config.toJson());

      expect(decoded, isNotNull);
      expect(decoded!.providerId, AiProviderId.gemini);
      expect(decoded.model, config.model);
      expect(decoded.endpoint, config.endpoint);
      expect(decoded.schemaVersion, 1);
      expect(jsonEncode(config.toJson()), isNot(contains('apiKey')));
      expect(jsonEncode(config.toJson()), isNot(contains('credential')));
    });

    test('configuration rejects unsafe or incomplete endpoints', () {
      expect(
        ByokAiConfig.tryFromJson({
          'provider': 'gemini',
          'model': 'gemini-test',
          'endpoint': 'https://user:pass@example.com/v1?x=1',
          'schemaVersion': 1,
        }),
        isNull,
      );
      expect(
        ByokAiConfig.tryFromJson({
          'provider': 'gemini',
          'model': '',
          'endpoint': 'http://example.com/v1',
          'schemaVersion': 1,
        }),
        isNull,
      );
    });

    test('OpenAI config accepts only its exact HTTPS API base endpoint', () {
      final openAi = ByokAiConfig(
        providerId: AiProviderId.openAi,
        model: 'gpt-4.1-mini',
        endpoint: AiProviderId.openAi.defaultEndpoint,
        schemaVersion: ByokAiConfig.currentSchemaVersion,
      );
      expect(openAi.isValid, isTrue);
      expect(ByokAiConfig.tryFromJson(openAi.toJson())?.providerId, AiProviderId.openAi);
      expect(
        ByokAiConfig(
          providerId: AiProviderId.openAi,
          model: openAi.model,
          endpoint: Uri.parse('https://api.openai.com.evil.example/v1'),
          schemaVersion: openAi.schemaVersion,
        ).isValid,
        isFalse,
      );
    });

    test('request collections are immutable and accept an in-limit request', () {
      final bytes = <int>[1, 2, 3];
      final attachment = ByokAttachment(name: 'label.jpg', mimeType: 'image/jpeg', bytes: bytes);
      bytes.add(4);
      final request = ByokRequest(
        requestId: 'request-1',
        workflowId: AiWorkflowId.foodFromLabel,
        systemText: 'Return JSON.',
        userText: 'Read this label.',
        dataCategories: ['food label'],
        attachments: [attachment],
      );

      expect(attachment.bytes, [1, 2, 3]);
      expect(request.validationError, isNull);
      expect(() => request.attachments.add(attachment), throwsUnsupportedError);
      expect(() => request.dataCategories.add('profile'), throwsUnsupportedError);
    });

    test('request validation rejects text and image over the v1 limits', () {
      final oversizedText = ByokRequest(
        requestId: 'request-text-limit',
        workflowId: AiWorkflowId.mealPlan,
        systemText: List.filled(byokMaxTextBytes + 1, 'x').join(),
        userText: '',
        dataCategories: const [],
      );
      final oversizedImage = ByokRequest(
        requestId: 'request-image-limit',
        workflowId: AiWorkflowId.foodFromLabel,
        systemText: '',
        userText: '',
        dataCategories: const [],
        attachments: [
          ByokAttachment(
            name: 'label.jpg',
            mimeType: 'image/jpeg',
            bytes: List.filled(byokMaxAttachmentBytes + 1, 0),
          ),
        ],
      );

      expect(oversizedText.validationError, ByokRequestValidationError.textTooLarge);
      expect(oversizedImage.validationError, ByokRequestValidationError.attachmentTooLarge);
      expect(byokMaxAttachments, 1);
      expect(byokMaxSerializedRequestBytes, 6 * 1024 * 1024);
      expect(byokMaxResponseBytes, 1024 * 1024);
      expect(byokMaxOutputTokens, 16384);
      expect(byokRequestTimeout, const Duration(seconds: 30));
      expect(byokAutomaticRetries, 0);
    });

    test('preview and result contracts keep failures typed and non-sensitive', () {
      final request = ByokRequest(
        requestId: 'request-2',
        workflowId: AiWorkflowId.routinePlan,
        systemText: 'Return JSON.',
        userText: 'Build a routine.',
        dataCategories: ['routine settings'],
      );
      final preview = ByokPreview(
        requestId: request.requestId,
        config: config,
        endpoint: Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/${config.model}:generateContent',
        ),
        request: request,
        requestHash: 'hash',
        estimatedBytes: 32,
        estimatedTokens: 8,
      );

      expect(preview.request, same(request));
      expect(const ByokSuccess('{}'), isA<ByokResult>());
      expect(const ByokCancelled(), isA<ByokResult>());
      expect(const ByokFailure(ByokFailureKind.storageFailure), isA<ByokResult>());
    });
  });

  group('BYOK state persistence', () {
    test('local state round-trips selected config without a credential', () {
      final state = ByokAiState(enabled: true, config: config);
      final encoded = jsonEncode(state.toJson());
      final decoded = ByokAiState.fromJson(jsonDecode(encoded));

      expect(decoded.enabled, isTrue);
      expect(decoded.config?.model, config.model);
      expect(encoded, isNot(contains('apiKey')));
      expect(encoded, isNot(contains('credential')));
    });

    test('FitState loads the enabled non-secret config from local storage', () async {
      final state = FitState()..byokAiState = ByokAiState(enabled: true, config: config);
      await Store.instance.save(state.toJson());

      final loaded = FitState()..loadFromStore();

      expect(loaded.byokAiState.enabled, isTrue);
      expect(loaded.byokAiState.config?.model, config.model);
    });

    test('restoring an enabled BYOK backup preserves config but forces it off', () {
      final state = FitState();
      state.byokAiState = ByokAiState(enabled: true, config: config);

      expect(
        state.tryApplyBackup({
          'byokAi': {...state.byokAiState.toJson(), 'enabled': true, 'apiKey': 'ignored'},
        }),
        isTrue,
      );

      expect(state.byokAiState.enabled, isFalse);
      expect(state.byokAiState.config?.model, config.model);
      expect(state.toJson()['byokAi'], isNot(contains('apiKey')));
    });

    test('old backup without BYOK state disables existing local activation', () {
      final state = FitState()..byokAiState = ByokAiState(enabled: true, config: config);

      expect(state.tryApplyBackup({'profile': const {}}), isTrue);
      expect(state.byokAiState.enabled, isFalse);
      expect(state.byokAiState.config, isNull);
    });

    test('reset clears non-secret BYOK configuration', () {
      final state = FitState()..byokAiState = ByokAiState(enabled: true, config: config);

      state.resetAllData();

      expect(state.byokAiState.enabled, isFalse);
      expect(state.byokAiState.config, isNull);
    });
  });
}
