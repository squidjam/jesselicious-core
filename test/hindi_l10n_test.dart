import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_hi.dart';

void main() {
  final hi = AppLocalizationsHi();

  test('Hindi keeps Jesselicious privacy and gender-profile copy', () {
    expect(hi.nutritionAboutScanTitle, 'स्कैन करना आपकी पसंद है');
    expect(hi.nutritionAboutScan, contains('Open Food Facts'));
    expect(hi.nutritionAboutScan, contains('अलग से सहमति'));
    expect(
      hi.planBody('महिला', 30, '170 cm', '70 kg', 'महिला'),
      'महिला, 30 साल, लंबाई 170 cm, 70 kg।',
    );
  });
}