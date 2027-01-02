import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/ai_plan_screen.dart';
import 'package:jesselicious/services/byok_ai_service.dart';
import 'package:jesselicious/services/byok_ai_transport.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/byok_ai_scope.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_byok_credential_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final config = ByokAiConfig(
    providerId: AiProviderId.gemini,
    model: 'gemini-test-model',
    endpoint: Uri.parse('https://generativelanguage.googleapis.com/v1beta'),
    schemaVersion: ByokAiConfig.currentSchemaVersion,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    setAppLanguage('en');
  });

  testWidgets('BYOK routine response is previewed and only applied after Import', (tester) async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _RoutineTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await tester.pumpWidget(_app(service));

    expect(find.byKey(const ValueKey('byok-routine-goal')), findsOneWidget);
    expect(find.byKey(const ValueKey('byok-routine-session-length')), findsOneWidget);
    expect(find.byKey(const ValueKey('byok-routine-constraints')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('byok-routine-goal')), 'Build strength');
    await tester.enterText(find.byKey(const ValueKey('byok-routine-session-length')), '45');
    await tester.enterText(find.byKey(const ValueKey('byok-routine-constraints')), 'Avoid jumping');
    await tester.tap(find.byKey(const ValueKey('byok-routine-generate')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('byok-preview-send')), findsOneWidget);
    expect(transport.sendCalls, 0);
    expect(credentials.readCalls, 0);
    final previewUserText = tester.widget<SelectableText>(
      find.byKey(const ValueKey('byok-preview-user-text')),
    );
    expect(previewUserText.data, contains('Build strength'));
    expect(previewUserText.data, contains('Avoid jumping'));

    await tester.tap(find.byKey(const ValueKey('byok-preview-cancel')));
    await tester.pumpAndSettle();
    expect(transport.sendCalls, 0);

    await tester.tap(find.byKey(const ValueKey('byok-routine-generate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(transport.sendCalls, 1);
    expect(transport.sentBody, contains('Build strength'));
    expect(transport.sentBody, contains('Avoid jumping'));
    expect(transport.sentBody, isNot(contains(t.planAskFirst)));
    expect(fit.routines, isEmpty);
    expect(find.byKey(const ValueKey('byok-routine-answer')), findsOneWidget);

    await tester.ensureVisible(find.text(t.importAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.importAction));
    await tester.pumpAndSettle();

    expect(fit.routines, hasLength(1));
    expect(fit.routines.single.name, 'Generated');
  });

  testWidgets('BYOK-off routine screen retains copy/paste controls', (tester) async {
    await tester.pumpWidget(_app(null));

    expect(find.byKey(const ValueKey('byok-routine-generate')), findsNothing);
    expect(find.text(t.copyForAi), findsOneWidget);
    expect(find.text(t.shareAsFile), findsOneWidget);
    expect(find.text(t.pasteAction), findsOneWidget);
    expect(find.text(t.importAction), findsOneWidget);
  });

  testWidgets('unparseable direct response remains a draft until Import and is not applied', (tester) async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _RoutineTransport(outputText: 'not a routine');
    final service = ByokAiService(credentials: credentials, transport: transport);
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await tester.pumpWidget(_app(service));
    await tester.enterText(find.byKey(const ValueKey('byok-routine-goal')), 'Build strength');
    await tester.enterText(find.byKey(const ValueKey('byok-routine-session-length')), '45');
    await tester.tap(find.byKey(const ValueKey('byok-routine-generate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('byok-routine-answer')), findsOneWidget);
    expect(find.text('not a routine'), findsOneWidget);
    expect(fit.routines, isEmpty);

    await tester.ensureVisible(find.text(t.importAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.importAction));
    await tester.pumpAndSettle();

    expect(find.text(t.planFailed), findsOneWidget);
    expect(fit.routines, isEmpty);
  });

  testWidgets('provider failure keeps the explicit copy/paste fallback available', (tester) async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _RoutineTransport(statusCode: 401);
    final service = ByokAiService(credentials: credentials, transport: transport);
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await tester.pumpWidget(_app(service));
    await tester.enterText(find.byKey(const ValueKey('byok-routine-goal')), 'Build strength');
    await tester.enterText(find.byKey(const ValueKey('byok-routine-session-length')), '45');
    await tester.tap(find.byKey(const ValueKey('byok-routine-generate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(transport.sendCalls, 1);
    expect(find.byKey(const ValueKey('byok-routine-failure')), findsOneWidget);
    expect(find.byKey(const ValueKey('byok-routine-copy-paste-fallback')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('byok-routine-copy-paste-fallback')));
    await tester.pumpAndSettle();

    expect(find.text(t.copyForAi), findsOneWidget);
    expect(find.text(t.pasteAction), findsOneWidget);
    expect(find.text(t.importAction), findsOneWidget);
  });
}

Widget _app(ByokAiService? service) => MaterialApp(
  theme: AppTheme.dark,
  home: Scaffold(
    body: service == null ? const AiPlanScreen() : ByokAiScope(service: service, child: const AiPlanScreen()),
  ),
);

final class _RoutineTransport implements ByokTransport {
  _RoutineTransport({
    this.outputText =
        '{"routines":[{"name":"Generated","exercises":[{"name":"Barbell Bench Press","sets":3,"reps":8}]}]}',
    this.statusCode = 200,
  });

  final String outputText;
  final int statusCode;
  int sendCalls = 0;
  String sentBody = '';

  @override
  Future<ByokTransportResult> send(
    ByokProviderRequest request, {
    required String apiKey,
    required Duration timeout,
    ByokCancellationToken? cancellationToken,
  }) async {
    sendCalls++;
    sentBody = utf8.decode(request.bodyBytes);
    return ByokTransportResponse(
      statusCode: statusCode,
      bodyBytes: utf8.encode(
        jsonEncode({
          'candidates': [
            {
              'finishReason': 'STOP',
              'content': {
                'parts': [
                  {'text': outputText},
                ],
              },
            },
          ],
        }),
      ),
    );
  }
}
