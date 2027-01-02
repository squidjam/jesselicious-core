import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/nutrition_screen.dart';
import 'package:jesselicious/services/byok_ai_service.dart';
import 'package:jesselicious/services/byok_ai_transport.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/byok_food_image.dart';
import 'package:jesselicious/services/food_library.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/meal_ai.dart';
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

  testWidgets('food source is previewed, explicit Send uses the existing parser, and nothing is saved', (
    tester,
  ) async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    credentials.resetCallCounts();
    final transport = _FoodTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    final result = _FoodSheetResult();
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await _openFoodSheet(tester, service, result);
    final sourceField = find.byKey(const ValueKey('byok-food-source'));
    await tester.enterText(sourceField, 'Old food entry');
    await tester.enterText(sourceField, '');
    await tester.pumpAndSettle();
    final generateButton = tester.widget<FilledButton>(find.byKey(const ValueKey('byok-food-generate')));
    expect(generateButton.onPressed, isNull);
    await tester.enterText(sourceField, 'https://foods.example/product?id=4');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('byok-food-generate')));
    await tester.tap(find.byKey(const ValueKey('byok-food-generate')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('byok-preview-send')), findsOneWidget, reason: _directFailure(tester));
    final preview = tester.widget<SelectableText>(find.byKey(const ValueKey('byok-preview-user-text')));
    expect(preview.data, contains('https://foods.example/product?id=4'));
    expect(preview.data, isNot(contains('Old food entry')));
    expect(preview.data, contains('Jesselicious has not fetched any URL'));
    expect(transport.sendCalls, 0);
    expect(credentials.readCalls, 0);

    await tester.tap(find.byKey(const ValueKey('byok-preview-cancel')));
    await tester.pumpAndSettle();
    expect(transport.sendCalls, 0);
    expect(credentials.readCalls, 0);

    await tester.ensureVisible(find.byKey(const ValueKey('byok-food-generate')));
    await tester.tap(find.byKey(const ValueKey('byok-food-generate')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('byok-preview-send')), findsOneWidget, reason: _directFailure(tester));
    await tester.ensureVisible(find.byKey(const ValueKey('byok-preview-send')));
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(transport.sendCalls, 1);
    expect(credentials.readCalls, 1);
    expect(transport.sentBody, contains('https://foods.example/product?id=4'));
    expect(transport.sentBody, contains('Do not open or fetch URLs'));
    expect(fit.entriesOn(fit.nutritionDay), isEmpty);
    expect(find.text(t.foodAiFill), findsOneWidget);

    await tester.ensureVisible(find.text(t.foodAiFill));
    await tester.tap(find.text(t.foodAiFill));
    await tester.pumpAndSettle();
    final picked = await result.future;

    expect(picked, isNotNull);
    expect(picked!.food.name, 'Test food');
    expect(picked.food.kcal, 123);
    expect(fit.entriesOn(fit.nutritionDay), isEmpty);
  });

  testWidgets('BYOK-off food sheet keeps the original copy/paste path', (tester) async {
    await _openFoodSheet(tester, null, _FoodSheetResult());

    expect(find.byKey(const ValueKey('byok-food-source')), findsNothing);
    expect(find.byKey(const ValueKey('byok-food-generate')), findsNothing);
    expect(find.text(t.foodAiHow), findsOneWidget);
    expect(find.text(t.foodAiCheck), findsOneWidget);
    expect(find.text(t.mealAiCopy), findsOneWidget);
    expect(find.text(t.mealAiShowText), findsOneWidget);
  });

  testWidgets('food image is visible in the preview and discarded after Send', (tester) async {
    final imageBytes = img.encodeJpg(img.Image(width: 2, height: 2));
    final normalizedImage = const ByokFoodImageNormalizer().normalize(imageBytes);
    final previousPicker = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = _FakeImagePickerPlatform(imageBytes);
    addTearDown(() => ImagePickerPlatform.instance = previousPicker);

    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _FoodTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await _openFoodSheet(tester, service, _FoodSheetResult());
    await tester.tap(find.byKey(const ValueKey('byok-food-image-pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.chooseGallery));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('byok-food-image-remove')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('byok-food-generate')));
    await tester.tap(find.byKey(const ValueKey('byok-food-generate')));
    await tester.pumpAndSettle();

    expect(find.text('food-source.jpg'), findsOneWidget);
    expect(transport.sendCalls, 0);
    await tester.ensureVisible(find.byKey(const ValueKey('byok-preview-send')));
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(transport.sendCalls, 1);
    expect(transport.sentBody, contains(base64Encode(normalizedImage.bytes)));
    await tester.tap(find.byKey(const ValueKey('byok-food-use-gemini')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('byok-food-image-remove')), findsNothing);
    expect(find.text(t.addPhoto), findsOneWidget);
  });

  testWidgets('food photo can be removed before preview without sending it', (tester) async {
    final previousPicker = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = _FakeImagePickerPlatform(img.encodeJpg(img.Image(width: 2, height: 2)));
    addTearDown(() => ImagePickerPlatform.instance = previousPicker);

    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _FoodTransport();
    final service = ByokAiService(credentials: credentials, transport: transport);
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await _openFoodSheet(tester, service, _FoodSheetResult());
    await tester.tap(find.byKey(const ValueKey('byok-food-image-pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.chooseGallery));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('byok-food-image-remove')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('byok-food-image-remove')), findsNothing);
    final sourceField = find.byKey(const ValueKey('byok-food-source'));
    await tester.ensureVisible(sourceField);
    await tester.enterText(sourceField, 'Nutrition facts: oats');
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(sourceField).controller!.text, 'Nutrition facts: oats');
    await tester.ensureVisible(find.byKey(const ValueKey('byok-food-generate')));
    expect(
      tester.widget<FilledButton>(find.byKey(const ValueKey('byok-food-generate'))).onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const ValueKey('byok-food-generate')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('byok-preview-send')), findsOneWidget, reason: _directFailure(tester));
    final preview = tester.widget<SelectableText>(find.byKey(const ValueKey('byok-preview-user-text')));
    expect(preview.data, contains('Nutrition facts: oats'));
    expect(find.text('food-source.jpg'), findsNothing);
    expect(transport.sendCalls, 0);
  });

  testWidgets('provider failure offers the existing copy/paste route', (tester) async {
    final credentials = FakeByokCredentialStore();
    await credentials.save('test-only-key');
    final transport = _FoodTransport(statusCode: 401);
    final service = ByokAiService(credentials: credentials, transport: transport);
    fit.byokAiState = ByokAiState(enabled: true, config: config);

    await _openFoodSheet(tester, service, _FoodSheetResult());
    await tester.enterText(find.byKey(const ValueKey('byok-food-source')), 'Rolled oats');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('byok-food-generate')));
    await tester.tap(find.byKey(const ValueKey('byok-food-generate')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('byok-preview-send')));
    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('byok-food-failure')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('byok-food-copy-paste-fallback')));
    await tester.tap(find.byKey(const ValueKey('byok-food-copy-paste-fallback')));
    await tester.pumpAndSettle();
    expect(find.text(t.pasteAction), findsOneWidget);
    expect(find.text(t.foodAiFill), findsOneWidget);
  });
}

final class _FakeImagePickerPlatform extends ImagePickerPlatform {
  _FakeImagePickerPlatform(this.imageBytes);

  final Uint8List imageBytes;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async => XFile.fromData(imageBytes, name: 'food-source.jpg');
}

Future<void> _openFoodSheet(WidgetTester tester, ByokAiService? service, _FoodSheetResult result) async {
  await tester.pumpWidget(_app(service, result));
  await tester.tap(find.text('Open food AI'));
  await tester.pumpAndSettle();
}

String _directFailure(WidgetTester tester) {
  final failure = find.byKey(const ValueKey('byok-food-failure'));
  return failure.evaluate().isEmpty
      ? 'No direct-generation error was rendered.'
      : tester.widget<Text>(failure).data!;
}

Widget _app(ByokAiService? service, _FoodSheetResult result) {
  final app = MaterialApp(
    theme: AppTheme.dark,
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => result.future = showFoodAiSheet(context),
          child: const Text('Open food AI'),
        ),
      ),
    ),
  );
  return service == null ? app : ByokAiScope(service: service, child: app);
}

final class _FoodSheetResult {
  Future<AiFoodPick?>? future;
}

final class _FoodTransport implements ByokTransport {
  _FoodTransport({this.statusCode = 200});

  static const String _foodResponse =
      '{"jesselicious":"jesselicious-food","v":1,"food":{"name":"Test food","grams":100,'
      '"per100":{"kcal":123,"protein":5,"carbs":6,"fat":7}}}';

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
                  {'text': _foodResponse},
                ],
              },
            },
          ],
        }),
      ),
    );
  }
}
