import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/nutrition.dart';
import 'package:jesselicious/screens/nutrition_screen.dart';
import 'package:jesselicious/services/byok_ai_service.dart';
import 'package:jesselicious/services/byok_ai_transport.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/food_library.dart';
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

  setUpAll(() {
    FoodLibrary.parse(File('assets/data/foods.tsv').readAsStringSync());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    setAppLanguage('en');
  });

  testWidgets('BYOK meal response is previewed, sent explicitly, and reviewed before adding', (tester) async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    credentials.resetCallCounts();
    final transport = _MealTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await _openMealSheet(tester, service);
    await tester.enterText(find.byType(TextField).first, 'Avoid peanuts');
    await tester.ensureVisible(find.byKey(const ValueKey('byok-meal-generate')));
    await tester.tap(find.byKey(const ValueKey('byok-meal-generate')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('byok-preview-send')), findsOneWidget);
    expect(transport.sendCalls, 0);
    expect(credentials.readCalls, 0);
    final previewUserText = tester.widget<SelectableText>(
      find.byKey(const ValueKey('byok-preview-user-text')),
    );
    expect(previewUserText.data, contains('Avoid peanuts'));
    expect(previewUserText.data, contains('ONE meal only'));
    expect(
      find.byWidgetPredicate((widget) => widget is SelectableText && widget.data == t.byokMealDataCategories),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('byok-preview-cancel')));
    await tester.pumpAndSettle();
    expect(transport.sendCalls, 0);
    expect(credentials.readCalls, 0);

    await tester.ensureVisible(find.byKey(const ValueKey('byok-meal-generate')));
    await tester.tap(find.byKey(const ValueKey('byok-meal-generate')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('byok-preview-send')));
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(transport.sendCalls, 1);
    expect(credentials.readCalls, 1);
    expect(transport.sentBody, contains('Avoid peanuts'));
    expect(transport.sentBody, contains('Follow the exact meal or full-day JSON format'));
    expect(find.text('Direct meal'), findsOneWidget);
    expect(fit.entriesOn(fit.nutritionDay), isEmpty);
    expect(fit.mealPlans, isEmpty);
  });

  testWidgets('whole-day BYOK uses the existing day prompt and does not save the plan', (tester) async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _MealTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await _openMealSheet(tester, service);
    await tester.tap(find.text(t.mealAiWholeDay));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('byok-meal-generate')));
    await tester.tap(find.byKey(const ValueKey('byok-meal-generate')));
    await tester.pumpAndSettle();

    final previewUserText = tester.widget<SelectableText>(
      find.byKey(const ValueKey('byok-preview-user-text')),
    );
    expect(previewUserText.data, contains('a full day of eating'));
    expect(transport.sendCalls, 0);
    await tester.ensureVisible(find.byKey(const ValueKey('byok-preview-send')));
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(transport.sendCalls, 1);
    expect(transport.sentBody, contains('a full day of eating'));
    expect(find.text('Direct meal'), findsOneWidget);
    expect(fit.mealPlans, isEmpty);
    expect(fit.entriesOn(fit.nutritionDay), isEmpty);
  });

  testWidgets('BYOK-off meal sheet retains the existing copy/paste path', (tester) async {
    await _openMealSheet(tester, null);

    expect(find.byKey(const ValueKey('byok-meal-generate')), findsNothing);
    expect(find.text(t.mealAiCopy), findsOneWidget);
    expect(find.text(t.mealAiShowText), findsOneWidget);
    expect(find.textContaining(t.mealAiStepPaste), findsOneWidget);
  });

  testWidgets('provider failure exposes copy/paste fallback', (tester) async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _MealTransport(statusCode: 401);
    final service = ByokAiService(credentials: credentials, transport: transport);
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await _openMealSheet(tester, service);
    await tester.ensureVisible(find.byKey(const ValueKey('byok-meal-generate')));
    await tester.tap(find.byKey(const ValueKey('byok-meal-generate')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('byok-preview-send')));
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(transport.sendCalls, 1);
    expect(find.byKey(const ValueKey('byok-meal-failure')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('byok-meal-copy-paste-fallback')));
    await tester.tap(find.byKey(const ValueKey('byok-meal-copy-paste-fallback')));
    await tester.pumpAndSettle();

    expect(find.text(t.mealAiReview), findsOneWidget);
    expect(find.text(t.pasteAction), findsOneWidget);
    expect(find.byKey(const ValueKey('byok-meal-use-gemini')), findsOneWidget);
  });
}

Future<void> _openMealSheet(WidgetTester tester, ByokAiService? service) async {
  await tester.pumpWidget(_app(service));
  await tester.tap(find.text('Open meal AI'));
  await tester.pumpAndSettle();
}

Widget _app(ByokAiService? service) {
  final app = MaterialApp(
    theme: AppTheme.dark,
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showMealAiSheet(context, Meal.snacks),
          child: const Text('Open meal AI'),
        ),
      ),
    ),
  );
  return service == null ? app : ByokAiScope(service: service, child: app);
}

final class _MealTransport implements ByokTransport {
  _MealTransport({this.statusCode = 200});

  static const String _mealResponse =
      '{"jesselicious":"jesselicious-meal","v":1,"options":[{"name":"Direct meal","items":['
      '{"food":"Greek yogurt","grams":170,"kcal":100,"protein":17,"carbs":6,"fat":0.7,"meal":"snacks"}]}]}';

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
                  {'text': _mealResponse},
                ],
              },
            },
          ],
        }),
      ),
    );
  }
}
