import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_ja.dart';

void main() {
  final ja = AppLocalizationsJa();

  test('Japanese keeps Jesselicious privacy and gender-profile copy', () {
    expect(ja.nutritionAboutScanTitle, 'スキャンは任意です');
    expect(ja.nutritionAboutScan, contains('Open Food Facts'));
    expect(ja.nutritionAboutScan, contains('別途許可'));
    expect(
      ja.planBody('女性', 30, '170 cm', '70 kg', '女性'),
      '女性、30歳、身長170 cm、体重70 kg。',
    );
  });
}