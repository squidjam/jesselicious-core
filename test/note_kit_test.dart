import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart';
import 'package:jesselicious/widgets/note_kit.dart';

void main() {
  tearDown(() {
    dayCutoffHour = 0;
    setAppLanguage('en');
  });

  test('note labels follow logical Today and Yesterday across midnight and year boundaries', () {
    setAppLanguage('en');
    dayCutoffHour = 4;
    final now = DateTime(2026, 1, 1, 2);
    expect(noteDayLabel(DateTime(2026, 1, 1, 1), now: now), t.noteToday);
    expect(noteDayLabel(DateTime(2025, 12, 31, 2), now: now), t.noteYesterday);
    expect(noteDayLabel(DateTime(2025, 12, 29, 12), now: now), isNot(t.noteYesterday));
  });
}