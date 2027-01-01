import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_it.dart';

void main() {
  final it = AppLocalizationsIt();

  test('Italian keeps Jesselicious privacy and gender-profile copy', () {
    expect(it.nutritionAboutScanTitle, 'La scansione è una tua scelta');
    expect(it.nutritionAboutScan, contains('Open Food Facts'));
    expect(it.nutritionAboutScan, contains('consenso separato'));
    expect(
      it.planBody('Donna', 30, '170 cm', '70 kg', 'Donna'),
      'Donna, 30 anni, 170 cm di altezza, 70 kg.',
    );
  });
}