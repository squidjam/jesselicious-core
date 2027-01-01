import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_ur.dart';

void main() {
  final ur = AppLocalizationsUr();

  test('Urdu keeps Jesselicious privacy and gender-profile copy', () {
    expect(ur.languageName, 'اردو');
    expect(ur.nutritionAboutScanTitle, 'اسکین کرنا آپ کی مرضی ہے');
    expect(ur.nutritionAboutScan, contains('Open Food Facts'));
    expect(ur.nutritionAboutScan, contains('الگ اجازت درکار ہے'));
    expect(
      ur.planBody('عورت', 30, '170 cm', '70 kg', 'عورت'),
      'عورت، عمر 30 سال، قد 170 cm، وزن 70 kg۔',
    );
  });
}
