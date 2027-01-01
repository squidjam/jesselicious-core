import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_ko.dart';

void main() {
  final ko = AppLocalizationsKo();

  test('Korean keeps Jesselicious privacy, profile, and voice copy', () {
    expect(ko.nutritionAboutScanTitle, '스캔은 선택 사항이에요');
    expect(ko.nutritionAboutScan, contains('Open Food Facts'));
    expect(ko.nutritionAboutScan, contains('별도의 동의'));
    expect(
      ko.planBody('여성', 30, '170 cm', '70 kg', '여성'),
      '여성, 30세, 키 170 cm, 몸무게 70 kg.',
    );
    expect(ko.voiceAnd, '그리고');
  });
}