import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_tr.dart';

void main() {
  final tr = AppLocalizationsTr();

  test('Turkish keeps Jesselicious privacy and gender-profile copy', () {
    expect(tr.languageName, 'Türkçe');
    expect(tr.nutritionAboutScanTitle, 'Tarama senin seçimin');
    expect(tr.nutritionAboutScan, contains('Open Food Facts'));
    expect(tr.nutritionAboutScan, contains('ayrıca izin'));
    expect(
      tr.planBody('Kadın', 30, '170 cm', '70 kg', 'Kadın'),
      'Kadın, 30 yaşında, boy 170 cm, kilo 70 kg.',
    );
  });
}