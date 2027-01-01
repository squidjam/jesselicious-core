import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/mood.dart';
import 'package:jesselicious/models/note.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/models/workout.dart';

void main() {
  test('captured persisted records round-trip without changing their JSON shape', () {
    final fixture = jsonDecode(
      File('test/support/modularization_baseline/backup_payload.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    final noteJson = (fixture['notes'] as List).single as Map<String, dynamic>;
    final sessionJson = (fixture['sessions'] as List).single as Map<String, dynamic>;
    final bodyweightJson = (fixture['bodyweight'] as List).single as Map<String, dynamic>;
    final moodJson = ((fixture['mood'] as Map)['log'] as List).single as Map<String, dynamic>;
    final periodJson = ((fixture['period'] as Map)['log'] as List).single as Map<String, dynamic>;

    expect(GymNote.fromJson(noteJson).toJson(), noteJson);
    expect(LoggedSession.fromJson(sessionJson).toJson(), sessionJson);
    expect(BodyweightEntry.fromJson(bodyweightJson).toJson(), bodyweightJson);
    expect(MoodEntry.fromJson(moodJson).toJson(), moodJson);
    expect(PeriodEntry.fromJson(periodJson).toJson(), periodJson);
    expect(bodyweightJson['kg'], 104.1);
    expect((fixture['mood'] as Map)['on'], isTrue);
    expect((fixture['period'] as Map)['on'], isTrue);
  });
}
