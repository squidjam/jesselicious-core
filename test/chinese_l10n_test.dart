import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_zh.dart';

void main() {
  final zh = AppLocalizationsZh();

  test('Chinese keeps Jesselicious privacy, profile, and voice copy', () {
    expect(zh.nutritionAboutScanTitle, '是否扫描由你决定');
    expect(zh.nutritionAboutScan, contains('可选的条形码查找'));
    expect(zh.nutritionAboutScan, contains('单独选择'));
    expect(
      zh.planBody('女', 30, '170 cm', '70 kg', '女'),
      '女，30 岁，身高 170 cm，体重 70 kg。',
    );
    expect(zh.voiceAnd, '和');
  });
}