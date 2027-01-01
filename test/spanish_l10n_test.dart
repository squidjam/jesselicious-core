import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_es.dart';

void main() {
  final es = AppLocalizationsEs();

  test('Spanish keeps Jesselicious privacy and gender-profile copy', () {
    expect(es.nutritionAboutScanTitle, 'Escanear es una elección tuya');
    expect(es.nutritionAboutScan, contains('Open Food Facts'));
    expect(es.nutritionAboutScan, contains('elección aparte'));
    expect(
      es.planBody('Mujer', 30, '170 cm', '70 kg', 'Mujer'),
      'Mujer, 30 años, 170 cm de altura, 70 kg.',
    );
  });

  test('Spanish generated placeholders preserve local call semantics', () {
    expect(es.arrangePairDone(1), 'Se ha creado 1 superserie');
    expect(es.arrangePairDone(2), 'Se han creado 2 superseries');
    expect(es.bpReadings(0), 'Sin lecturas');
    expect(es.bpReadings(1), '1 lectura');
    expect(es.bpReadings(2), '2 lecturas');
    expect(es.bpShare(8, 10), '8 de 10 lecturas están en el rango normal.');
    expect(
      es.notifRecoveryPhaseNow('Frío', 'Caliente'),
      'Frío completado · empieza Caliente',
    );
    expect(
      es.startRepHold(2, 8),
      'Mantén 2 s en cada una de 8 repeticiones',
    );
  });
}