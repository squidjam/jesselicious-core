import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_fa.dart';

void main() {
  final fa = AppLocalizationsFa();

  test('Persian keeps Jesselicious privacy and gender-profile copy', () {
    expect(fa.nutritionAboutScanTitle, 'اسکن‌کردن انتخاب توست');
    expect(fa.nutritionAboutScan, contains('Open Food Facts'));
    expect(fa.nutritionAboutScan, contains('انتخاب جداگانه'));
    expect(
      fa.planBody('زن', 30, '170 cm', '70 kg', 'زن'),
      'زن، 30 ساله، قد 170 cm، وزن 70 kg.',
    );
  });
}