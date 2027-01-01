import 'package:sync/detailed_muscles.dart' show detailedMusclesKey;
import 'package:sync/sync.dart' show mediaGroups;

import '../catalog/detailed_muscles.dart' show detailedMuscleFiltersKey;
import '../models/note.dart';

const Set<String> _watchOwn = {
  'keepAwake',
  'live',
  'liveStart',
  'liveElapsed',
  'livePaused',
  'recoveryLive',
  'wearHeart',
  'startCountdown',
  'changedExerciseAlert',
  'changedExerciseAlertWrist',
  'restVibration',
  'restSound',
  'countdownSound',
  'alarmSound',
  'alarmSoundName',
};

const Set<String> _phoneOnly = {
  detailedMusclesKey,
  detailedMuscleFiltersKey,
  'notes',
  'exNotes',
  'shots',
  'moments',
  'bodyTl',
  'nutrition',
  'measures',
  'steps',
  'health',
  'media',
};

String sessionKey(Object? session) => session is Map ? '${session['d'] ?? ''}' : '';

Map<String, dynamic> mirrorPhone(Map<String, dynamic> watch, Map<String, dynamic> phone) {
  final out = slimForWatch(phone);
  for (final key in _watchOwn) {
    if (watch.containsKey(key)) out[key] = watch[key];
  }
  final seen = <String>{};
  final sessions = <Object?>[];
  for (final session in [
    ...(phone['sessions'] as List? ?? const []),
    ...(watch['sessions'] as List? ?? const []),
  ]) {
    final key = sessionKey(session);
    if (key.isEmpty || seen.add(key)) sessions.add(session);
  }
  sessions.sort((a, b) => sessionKey(a).compareTo(sessionKey(b)));
  out['sessions'] = sessions;
  out['onboarded'] = true;
  return out;
}

Map<String, dynamic> slimForWatch(Map<String, dynamic> phone) {
  final out = <String, dynamic>{};
  for (final entry in phone.entries) {
    if (_phoneOnly.contains(entry.key) || mediaGroups.contains(entry.key) || _watchOwn.contains(entry.key)) {
      continue;
    }
    out[entry.key] = entry.value;
  }
  final profile = out['profile'];
  if (profile is Map) {
    out['profile'] = {...profile}
      ..remove('photo')
      ..remove('banner');
  }
  final notes = <Map<String, dynamic>>[];
  for (final note in (phone['notes'] as List? ?? const [])) {
    if (note is Map &&
        '${note['x'] ?? ''}'.isNotEmpty &&
        '${note['t'] ?? ''}'.trim().isNotEmpty &&
        (note['p'] == true || note['k'] == NoteKind.plan.index)) {
      notes.add({
        for (final key in const ['id', 'x', 'd', 'k', 't', 'c', 'p'])
          if (note.containsKey(key)) key: note[key],
      });
    }
  }
  out['notes'] = notes;
  return out;
}

Map<String, dynamic> watchExport(Map<String, dynamic> watch, Iterable<String> mine) {
  final keep = mine.toSet();
  return {
    'sessions': [
      for (final session in (watch['sessions'] as List? ?? const []))
        if (keep.contains(sessionKey(session))) session,
    ],
  };
}
