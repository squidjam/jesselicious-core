import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_pl.dart';

void main() {
  final pl = AppLocalizationsPl();

  test('Polish keeps Jesselicious privacy and gender-profile copy', () {
    expect(pl.nutritionAboutScanTitle, 'Skanowanie jest opcjonalne');
    expect(
      pl.nutritionAboutScan,
      contains('Opcjonalne wyszukiwanie kodem kreskowym'),
    );
    expect(pl.nutritionAboutScan, contains('osobnej zgody'));
    expect(
      pl.planBody('Kobieta', 30, '170 cm', '70 kg', 'Kobieta'),
      'Kobieta, 30 lat, 170 cm wzrostu, 70 kg.',
    );
  });
}