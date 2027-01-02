import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/services/byok_ai_service.dart';
import 'package:jesselicious/services/byok_ai_transport.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/byok_credential_store.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/byok_ai_settings_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_byok_credential_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const model = 'gemini-test-model';
  const credential = 'test-only-secret';
  final config = ByokAiConfig(
    providerId: AiProviderId.gemini,
    model: model,
    endpoint: Uri.parse('https://generativelanguage.googleapis.com/v1beta'),
    schemaVersion: ByokAiConfig.currentSchemaVersion,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
  });

  Widget app(FitState state, ByokAiService service) => MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: SingleChildScrollView(
        child: ByokAiSettingsCard(state: state, service: service),
      ),
    ),
  );

  testWidgets('opening settings never reads or displays the saved key', (tester) async {
    final backend = FakeByokCredentialStore();
    final service = ByokAiService(credentials: backend);
    await service.saveCredential(credential);
    backend.resetCallCounts();
    final state = FitState()..byokAiState = ByokAiState(config: config);

    await tester.pumpWidget(app(state, service));

    final keyField = tester.widget<TextField>(find.byKey(const ValueKey('byok-api-key')));
    expect(keyField.obscureText, isTrue);
    expect(keyField.controller?.text, isEmpty);
    expect(find.text(credential), findsNothing);
    expect(backend.readCalls, 0);
    expect(backend.hasCredentialCalls, 0);
    expect(backend.saveCalls, 0);
    expect(find.byKey(const ValueKey('byok-get-provider-key')), findsOneWidget);
  });

  testWidgets('saving a key stores it securely but does not enable BYOK', (tester) async {
    final backend = FakeByokCredentialStore();
    final service = ByokAiService(credentials: backend);
    final state = FitState();

    await tester.pumpWidget(app(state, service));
    await tester.enterText(find.byKey(const ValueKey('byok-model')), model);
    await tester.enterText(find.byKey(const ValueKey('byok-api-key')), credential);
    await tester.tap(find.byKey(const ValueKey('byok-save')));
    await tester.pumpAndSettle();

    expect(state.byokAiState.enabled, isFalse);
    expect(state.byokAiState.config?.model, model);
    expect(backend.saveCalls, 1);
    expect(backend.hasCredentialCalls, 0);
    expect(backend.readCalls, 0);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('byok-api-key'))).controller?.text, isEmpty);
    expect(find.text(credential), findsNothing);
  });

  testWidgets('connection test previews fixed content and sends only after explicit confirmation', (
    tester,
  ) async {
    final backend = FakeByokCredentialStore();
    await backend.save(credential);
    backend.resetCallCounts();
    final transport = _SettingsTransport();
    final service = ByokAiService(credentials: backend, transport: transport);
    final state = FitState()..byokAiState = ByokAiState(config: config);

    await tester.pumpWidget(app(state, service));
    expect(transport.sendCalls, 0);
    expect(backend.readCalls, 0);
    await tester.ensureVisible(find.byKey(const ValueKey('byok-test-connection')));
    await tester.tap(find.byKey(const ValueKey('byok-test-connection')));
    await tester.pumpAndSettle();

    final systemText = tester.widget<SelectableText>(find.byKey(const ValueKey('byok-preview-system-text')));
    final userText = tester.widget<SelectableText>(find.byKey(const ValueKey('byok-preview-user-text')));
    expect(systemText.data, byokConnectionTestSystemInstruction);
    expect(userText.data, byokConnectionTestUserContent);
    expect(find.text(credential), findsNothing);
    expect(transport.sendCalls, 0);
    expect(backend.readCalls, 0);

    await tester.tap(find.byKey(const ValueKey('byok-preview-cancel')));
    await tester.pumpAndSettle();
    expect(transport.sendCalls, 0);
    expect(backend.readCalls, 0);

    await tester.ensureVisible(find.byKey(const ValueKey('byok-test-connection')));
    await tester.tap(find.byKey(const ValueKey('byok-test-connection')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(transport.sendCalls, 1);
    expect(backend.readCalls, 1);
    expect(state.byokAiState.enabled, isFalse);
    expect(find.text(t.byokTestSuccess), findsOneWidget);
  });

  testWidgets('failed secure save keeps the entered key available for retry', (tester) async {
    final backend = FakeByokCredentialStore()..nextSaveError = CredentialStoreError.storageFailure;
    final service = ByokAiService(credentials: backend);
    final state = FitState();

    await tester.pumpWidget(app(state, service));
    await tester.enterText(find.byKey(const ValueKey('byok-model')), model);
    await tester.enterText(find.byKey(const ValueKey('byok-api-key')), credential);
    await tester.tap(find.byKey(const ValueKey('byok-save')));
    await tester.pumpAndSettle();

    expect(state.byokAiState.config, isNull);
    expect(backend.saveCalls, 1);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('byok-api-key'))).controller?.text, credential);
  });

  testWidgets('failed key removal stays disabled and offers a working retry', (tester) async {
    final backend = FakeByokCredentialStore()..nextDeleteError = CredentialStoreError.storageFailure;
    final service = ByokAiService(credentials: backend);
    final state = FitState()..byokAiState = ByokAiState(enabled: true, config: config);

    await service.saveCredential(credential);
    backend.resetCallCounts();
    await tester.pumpWidget(app(state, service));

    expect(tester.widget<CheckboxListTile>(find.byKey(const ValueKey('byok-consent'))).value, isTrue);
    await tester.tap(find.byKey(const ValueKey('byok-remove')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.byokSettingsRemoveKey).last);
    await tester.pumpAndSettle();

    expect(state.byokAiState.enabled, isFalse);
    expect(state.byokAiState.config, same(config));
    expect(backend.deleteCalls, 1);
    expect(find.byKey(const ValueKey('byok-retry-remove')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('byok-retry-remove')));
    await tester.tap(find.byKey(const ValueKey('byok-retry-remove')));
    await tester.pumpAndSettle();

    expect(state.byokAiState.config, isNull);
    expect(backend.deleteCalls, 2);
    expect(find.byKey(const ValueKey('byok-retry-remove')), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('activation requires disclosure consent and a saved credential', (tester) async {
    final backend = FakeByokCredentialStore();
    final service = ByokAiService(credentials: backend);
    await service.saveCredential(credential);
    backend.resetCallCounts();
    final state = FitState()..setByokAiConfiguration(config);

    await tester.pumpWidget(app(state, service));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(state.byokAiState.enabled, isFalse);
    expect(backend.hasCredentialCalls, 0);

    await tester.tap(find.byKey(const ValueKey('byok-consent')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(state.byokAiState.enabled, isTrue);
    expect(backend.hasCredentialCalls, 1);
    expect(backend.readCalls, 0);
  });

  testWidgets('provider selection saves an OpenAI-bound key and configuration', (tester) async {
    final backend = FakeByokCredentialStore();
    final service = ByokAiService(credentials: backend);
    final state = FitState();
    await tester.pumpWidget(app(state, service));

    await tester.tap(find.byKey(const ValueKey('byok-provider')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OpenAI').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('byok-model')), 'gpt-4.1-mini');
    await tester.enterText(find.byKey(const ValueKey('byok-api-key')), 'test-openai-key');
    await tester.tap(find.byKey(const ValueKey('byok-save')));
    await tester.pumpAndSettle();

    expect(state.byokAiState.enabled, isFalse);
    expect(state.byokAiState.config?.providerId, AiProviderId.openAi);
    expect(state.byokAiState.config?.endpoint, AiProviderId.openAi.defaultEndpoint);
    expect(
      (await service.hasCredential(providerId: AiProviderId.openAi) as CredentialStoreSuccess<bool>).value,
      isTrue,
    );
    expect((await service.hasCredential() as CredentialStoreSuccess<bool>).value, isFalse);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('byok-api-key'))).controller?.text, isEmpty);
  });

  testWidgets('provider selection saves an Anthropic-bound key and configuration', (tester) async {
    final backend = FakeByokCredentialStore();
    final service = ByokAiService(credentials: backend);
    final state = FitState();
    await tester.pumpWidget(app(state, service));

    await tester.tap(find.byKey(const ValueKey('byok-provider')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anthropic').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('byok-model')), 'claude-test-model');
    await tester.enterText(find.byKey(const ValueKey('byok-api-key')), 'test-anthropic-key');
    await tester.tap(find.byKey(const ValueKey('byok-save')));
    await tester.pumpAndSettle();

    expect(state.byokAiState.enabled, isFalse);
    expect(state.byokAiState.config?.providerId, AiProviderId.anthropic);
    expect(state.byokAiState.config?.endpoint, AiProviderId.anthropic.defaultEndpoint);
    expect(
      (await service.hasCredential(providerId: AiProviderId.anthropic) as CredentialStoreSuccess<bool>).value,
      isTrue,
    );
    expect((await service.hasCredential() as CredentialStoreSuccess<bool>).value, isFalse);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('byok-api-key'))).controller?.text, isEmpty);
  });
}

final class _SettingsTransport implements ByokTransport {
  int sendCalls = 0;

  @override
  Future<ByokTransportResult> send(
    ByokProviderRequest request, {
    required String apiKey,
    required Duration timeout,
    ByokCancellationToken? cancellationToken,
  }) async {
    sendCalls++;
    return ByokTransportResponse(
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
    );
  }
}
