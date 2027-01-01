import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_id.dart';

void main() {
  final id = AppLocalizationsId();

  test('Indonesian keeps Jesselicious privacy and gender-profile copy', () {
    expect(id.nutritionAboutScanTitle, 'Pemindaian adalah pilihanmu');
    expect(id.nutritionAboutScan, contains('Open Food Facts'));
    expect(id.nutritionAboutScan, contains('pilihan terpisah'));
    expect(
      id.planBody('Wanita', 30, '170 cm', '70 kg', 'Wanita'),
      'Wanita, 30 tahun, tinggi 170 cm, 70 kg.',
    );
  });
}