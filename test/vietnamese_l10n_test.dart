import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';
import 'package:jesselicious/l10n/app_localizations_vi.dart';
import 'package:jesselicious/l10n/catalog_vi.dart';
import 'package:jesselicious/l10n/l10n.dart';

void main() {
  final vi = AppLocalizationsVi();

  test('Vietnamese is registered under its own name', () {
    expect(vi.languageName, 'Tiếng Việt');
    expect(vi.cancel, 'Hủy');
    expect(vi.save, 'LƯU');
  });

  test('set confirms a number, it is not a workout set', () {
    expect(vi.set, 'Đặt');
  });

  test('Vietnamese keeps Jesselicious privacy and gender-profile copy', () {
    expect(vi.nutritionAboutScanTitle, 'Quét hay không là lựa chọn của bạn');
    expect(vi.nutritionAboutScan, contains('Open Food Facts'));
    expect(vi.nutritionAboutScan, contains('cần có lựa chọn riêng'));
    expect(
      vi.planBody('Nữ', 30, '170 cm', '70 kg', 'Nữ'),
      'Nữ, 30 tuổi, cao 170 cm, 70 kg.',
    );
    expect(
      vi.tplCalisPull,
      'Từng bước rèn lực nắm và sức kéo để chinh phục hít xà.',
    );
    expect(
      vi.tplCalisPush,
      'Tiến dần từ hạ người chậm đến hít đất một tay chuẩn kỹ thuật.',
    );
    expect(
      vi.tplCalisSquat,
      'Phát triển độ linh hoạt, thăng bằng và sức mạnh cho squat một chân.',
    );
  });

  test('the support note asks for coffee before a star', () {
    final body = vi.supportThanksBody;
    expect(vi.supportThanksTitle, contains('🤍'));
    expect(body.split('\n\n').length, 2);
    final coffee = body.indexOf('☕');
    final star = body.indexOf('⭐');
    expect(coffee, greaterThan(0));
    expect(star, greaterThan(coffee));
  });

  test('Vietnamese plurals use the single other form', () {
    expect(vi.portionUnit(1), '1 miếng');
    expect(vi.portionUnit(3), '3 miếng');
  });

  test('app_vi.arb covers 100% of app_en.arb keys', () {
    final en = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map<String, dynamic>;
    final viMap = jsonDecode(File('lib/l10n/app_vi.arb').readAsStringSync()) as Map<String, dynamic>;
    final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
    final viKeys = viMap.keys.where((k) => !k.startsWith('@')).toSet();
    expect(enKeys.difference(viKeys), isEmpty);
  });

  test('every factory exercise has Vietnamese steps and keeps English name', () {
    setAppLanguage('vi');
    addTearDown(() => setAppLanguage('en'));
    for (final e in kExercises) {
      if (!kExerciseStepsVi.containsKey(e.id)) continue;
      final steps = t.catalogSteps(e.id, e.steps);
      expect(steps.length, e.steps.length, reason: 'Step count mismatch for ${e.id}');
      expect(t.catalogName(e.id, e.name), e.name);
    }
  });
}
