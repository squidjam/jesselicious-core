import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_nl.dart';

void main() {
  final nl = AppLocalizationsNl();

  test('Dutch keeps Jesselicious privacy and gender-profile copy', () {
    expect(nl.nutritionAboutScanTitle, 'Scannen is jouw keuze');
    expect(
      nl.nutritionAboutScan,
      contains('Bij optioneel zoeken op barcode'),
    );
    expect(nl.nutritionAboutScan, contains('een aparte keuze nodig'));
    expect(
      nl.planBody('Vrouw', 30, '170 cm', '70 kg', 'Vrouw'),
      'Vrouw, 30 jaar, 170 cm lang, 70 kg.',
    );
  });
}