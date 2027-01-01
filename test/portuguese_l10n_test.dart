import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_pt.dart';

void main() {
  final pt = AppLocalizationsPt();

  test('Portuguese keeps Jesselicious privacy and gender-profile copy', () {
    expect(pt.nutritionAboutScanTitle, 'A decisão de escanear é sua');
    expect(
      pt.nutritionAboutScan,
      contains('A busca opcional por código de barras'),
    );
    expect(pt.nutritionAboutScan, contains('autorização separada'));
    expect(
      pt.scannerKicker,
      'App da comunidade · não faz parte do Jesselicious',
    );
    expect(pt.stickerAnimated, 'Vídeo animado');
    expect(pt.streakByGoalSetting, 'Sequência pelo objetivo semanal');
    expect(pt.useRuler, 'Usar régua');
    expect(
      pt.planBody('Mulher', 30, '170 cm', '70 kg', 'Mulher'),
      'Mulher, 30 anos, 170 cm de altura, 70 kg.',
    );
  });
}