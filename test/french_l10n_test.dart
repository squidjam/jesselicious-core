import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_fr.dart';

void main() {
  final fr = AppLocalizationsFr();

  test('French keeps Jesselicious privacy and gender-profile copy', () {
    expect(fr.nutritionAboutScanTitle, "Le scan, c'est ton choix");
    expect(fr.nutritionAboutScan, contains('Open Food Facts'));
    expect(fr.nutritionAboutScan, contains('choix séparé'));
    expect(
      fr.planBody('Femme', 30, '170 cm', '70 kg', 'Femme'),
      'Femme, 30 ans, 170 cm, 70 kg.',
    );
  });
}