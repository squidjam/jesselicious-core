import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_de.dart';

void main() {
  final de = AppLocalizationsDe();

  test('German keeps Jesselicious privacy and gender-profile copy', () {
    expect(de.nutritionAboutScanTitle, 'Scannen ist deine Entscheidung');
    expect(de.nutritionAboutScan, contains('Open Food Facts'));
    expect(de.nutritionAboutScan, contains('separate Einwilligung'));
    expect(
      de.planBody('Frau', 30, '170 cm', '70 kg', 'Frau'),
      'Frau, 30 Jahre, 170 cm groß, 70 kg.',
    );
    expect(
      de.scannerKicker,
      'Community-App · gehört nicht zu Jesselicious',
    );
  });

  test('German uses local English fallbacks for source-only shared APIs', () {
    expect(de.helpStreakQ, 'Why did my streak break?');
    expect(
      de.helpStreakA('Profile', 'Weekly goal'),
      contains('Profile › Weekly goal'),
    );
    expect(de.notifRecoveryGoal, 'Recovery goal reached');
    expect(
      de.notifRecoveryPhaseNow('Rest', 'Work'),
      'Rest complete · Work begins',
    );
  });

  test('German streak and rest copy keeps correct spelling', () {
    expect(
      de.finishBodyStreak(3),
      '3 Tage am Stück. Der schwierige Teil ist nicht aufzuhören.',
    );
    expect(de.restOverTitle, 'Pause vorbei');
    expect(de.restOverBody, 'Weiter gehts, der nächste Satz wartet.');
  });
}