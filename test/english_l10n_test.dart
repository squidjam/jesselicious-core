import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_en.dart';

void main() {
  final en = AppLocalizationsEn();

  test('English generated placeholders preserve local call semantics', () {
    expect(en.arrangePairDone(1), 'Made 1 superset');
    expect(en.arrangePairDone(2), 'Made 2 supersets');
    expect(en.bpReadings(0), 'No readings yet');
    expect(en.bpReadings(1), '1 reading');
    expect(en.bpReadings(2), '2 readings');
    expect(en.bpShare(8, 10), '8 of 10 readings are in the normal range.');
    expect(
      en.notifRecoveryPhaseNow('Cold', 'Hot'),
      'Cold complete · Hot begins',
    );
    expect(
      en.planBody('Woman', 30, '170 cm', '70 kg', 'Woman'),
      'Woman, 30 years old, 170 cm tall, 70 kg.',
    );
    expect(en.startRepHold(2, 8), 'Hold for 2 s on each of 8 reps');
  });
}