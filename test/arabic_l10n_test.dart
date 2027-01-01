import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_ar.dart';

void main() {
  final ar = AppLocalizationsAr();

  test('Arabic keeps Jesselicious privacy and gender-profile copy', () {
    expect(ar.nutritionAboutScanTitle, 'المسح خيارك');
    expect(ar.nutritionAboutScan, contains('Open Food Facts'));
    expect(ar.nutritionAboutScan, contains('موافقة منفصلة'));
    expect(
      ar.planBody('امرأة', 30, '170 cm', '70 kg', 'امرأة'),
      'امرأة، 30 سنة، الطول 170 cm، الوزن 70 kg.',
    );
  });
}