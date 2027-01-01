import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/note.dart';
import 'package:jesselicious/wear/wear_payload.dart';

void main() {
  test('session keys use the serialized start timestamp and reject non-maps', () {
    expect(sessionKey({'d': '2026-12-10T18:00:00.000'}), '2026-12-10T18:00:00.000');
    expect(sessionKey({'id': 'missing-date'}), isEmpty);
    expect(sessionKey('invalid'), isEmpty);
  });

  test('slim phone payload retains plan notes and excludes phone-only data', () {
    final plan = {
      'id': 'plan',
      'x': 'bench',
      'd': '2026-12-10',
      'k': NoteKind.plan.index,
      't': 'Press day',
      'c': 'blue',
      'p': false,
      'private': 'drop',
    };
    final regular = {'id': 'regular', 'x': 'bench', 'k': NoteKind.note.index, 't': 'Private note'};
    final legacyPlan = {'id': 'legacy', 'x': 'squat', 'k': NoteKind.note.index, 't': 'Legacy plan', 'p': true};
    final slim = slimForWatch({
      'profile': {'name': 'Ada', 'weightKg': 60, 'photo': 'photo.jpg', 'banner': 'banner.jpg'},
      'keepAwake': false,
      'live': {'id': 'phone-session'},
      'detailedMuscles': {'overrides': {}},
      'detailedMuscleFilters': {'hidden': ['x']},
      'notes': [plan, regular, legacyPlan, {'id': 'blank', 'x': 'bench', 'k': NoteKind.plan.index, 't': '  '}],
      'exNotes': [],
      'shots': [],
      'moments': [],
      'bodyTl': [],
      'nutrition': {},
      'measures': [],
      'steps': [],
      'health': {},
      'media': {},
      'routines': ['routine'],
    });

    expect(slim['keepAwake'], isNull);
    expect(slim['live'], isNull);
    expect(slim['detailedMuscles'], isNull);
    expect(slim['detailedMuscleFilters'], isNull);
    expect(slim['profile'], {'name': 'Ada', 'weightKg': 60});
    expect(slim['notes'], [
      {'id': 'plan', 'x': 'bench', 'd': '2026-12-10', 'k': NoteKind.plan.index, 't': 'Press day', 'c': 'blue', 'p': false},
      {'id': 'legacy', 'x': 'squat', 'k': NoteKind.note.index, 't': 'Legacy plan', 'p': true},
    ]);
  });

  test('phone merge preserves watch-owned settings and de-duplicates sessions', () {
    const date1 = '2026-12-10T18:00:00.000';
    const date2 = '2026-12-11T18:00:00.000';
    final phone = {
      'routines': ['phone-routine'],
      'keepAwake': false,
      'sessions': [
        {'d': date1, 'source': 'phone'},
        {'d': date1, 'source': 'duplicate-phone'},
        {'source': 'empty-phone'},
      ],
    };
    final watch = {
      'keepAwake': true,
      'live': {'id': 'watch-session'},
      'sessions': [
        {'d': date1, 'source': 'duplicate-watch'},
        {'d': date2, 'source': 'watch'},
        {'source': 'empty-watch'},
      ],
    };
    final merged = mirrorPhone(watch, phone);
    final sessions = (merged['sessions'] as List).cast<Map>();
    expect(merged['routines'], ['phone-routine']);
    expect(merged['keepAwake'], isTrue);
    expect(merged['live'], {'id': 'watch-session'});
    expect(merged['onboarded'], isTrue);
    expect(sessions.where((s) => s['d'] == date1).single['source'], 'phone');
    expect(sessions.where((s) => s['d'] == date2).single['source'], 'watch');
    expect(sessions.where((s) => sessionKey(s).isEmpty), hasLength(2));
  });

  test('watch export contains only sessions owned by this watch', () {
    const watchDate = '2026-12-10T18:00:00.000';
    final exported = watchExport({
      'sessions': [
        {'d': watchDate, 'source': 'watch'},
        {'d': '2026-12-11T18:00:00.000', 'source': 'phone'},
      ],
      'profile': {'name': 'phone only'},
    }, [watchDate]);
    expect(exported.keys, ['sessions']);
    expect(exported['sessions'], [
      {'d': watchDate, 'source': 'watch'},
    ]);
  });
}