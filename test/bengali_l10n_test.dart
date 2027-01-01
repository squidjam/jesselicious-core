import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_bn.dart';

void main() {
  final bn = AppLocalizationsBn();

  test('Bengali keeps Jesselicious privacy and gender-profile copy', () {
    expect(bn.nutritionAboutScanTitle, 'স্ক্যান করা আপনার পছন্দ');
    expect(bn.nutritionAboutScan, contains('Open Food Facts'));
    expect(bn.nutritionAboutScan, contains('আলাদা সম্মতি লাগে'));
    expect(
      bn.planBody('নারী', 30, '170 cm', '70 kg', 'নারী'),
      'নারী, 30 বছর, উচ্চতা 170 cm, 70 kg।',
    );
  });
}