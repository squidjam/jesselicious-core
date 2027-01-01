import '../l10n/l10n.dart';
import '../state/fit_state.dart';

String medalAsset(AwardId id) => 'assets/badges/${id.name}.webp';

String medalOffAsset(AwardId id) => 'assets/badges/${id.name}_off.webp';

String medalSpinAsset(AwardId id) => 'assets/badges/spin/${id.name}.webp';

const medal3dMaps = ['fs', 'fc', 'fb', 'bs', 'bc', 'bb', 'fn', 'bn'];

String medal3dAsset(AwardId id, String map) => 'assets/badges3d/${id.name}_$map.webp';

double medal3dSpan(AwardId id) => id == AwardId.sets10000 ? 3.0 : 2.2;

double medal3dZoom(AwardId id) => id == AwardId.sets10000 ? 0.8 : 1.0;

double medal3dWidth(AwardId id) => id == AwardId.sets10000 ? 1.4 : 1.0;

String awardName(AwardId id) => switch (id) {
  AwardId.firstStep => t.awardFirstStepName,
  AwardId.firstWorkout => t.awardFirstWorkoutName,
  AwardId.firstRoutine => t.awardFirstRoutineName,
  AwardId.firstRecord => t.awardFirstRecordName,
  AwardId.streak3 => t.awardStreak3Name,
  AwardId.streak7 => t.awardStreak7Name,
  AwardId.workouts10 => t.awardWorkouts10Name,
  AwardId.tonne1 => t.awardTonne1Name,
  AwardId.sets100 => t.awardSets100Name,
  AwardId.hours10 => t.awardHours10Name,
  AwardId.workouts50 => t.awardWorkouts50Name,
  AwardId.tonnes10 => t.awardTonnes10Name,
  AwardId.hours50 => t.awardHours50Name,
  AwardId.streak30 => t.awardStreak30Name,
  AwardId.sets1000 => t.awardSets1000Name,
  AwardId.workouts100 => t.awardWorkouts100Name,
  AwardId.hours100 => t.awardHours100Name,
  AwardId.streak100 => t.awardStreak100Name,
  AwardId.tonnes100 => t.awardTonnes100Name,
  AwardId.workouts365 => t.awardWorkouts365Name,
  AwardId.workouts500 => t.awardWorkouts500Name,
  AwardId.winter => t.awardWinterName,
  _ => _fallbackAwardName(id),
};

String awardLine(AwardId id) => switch (id) {
  AwardId.firstStep => t.awardFirstStepLine,
  AwardId.firstWorkout => t.awardFirstWorkoutLine,
  AwardId.firstRoutine => t.awardFirstRoutineLine,
  AwardId.firstRecord => t.awardFirstRecordLine,
  AwardId.streak3 => t.awardStreak3Line,
  AwardId.streak7 => t.awardStreak7Line,
  AwardId.workouts10 => t.awardWorkouts10Line,
  AwardId.tonne1 => t.awardTonne1Line,
  AwardId.sets100 => t.awardSets100Line,
  AwardId.hours10 => t.awardHours10Line,
  AwardId.workouts50 => t.awardWorkouts50Line,
  AwardId.tonnes10 => t.awardTonnes10Line,
  AwardId.hours50 => t.awardHours50Line,
  AwardId.streak30 => t.awardStreak30Line,
  AwardId.sets1000 => t.awardSets1000Line,
  AwardId.workouts100 => t.awardWorkouts100Line,
  AwardId.hours100 => t.awardHours100Line,
  AwardId.streak100 => t.awardStreak100Line,
  AwardId.tonnes100 => t.awardTonnes100Line,
  AwardId.workouts365 => t.awardWorkouts365Line,
  AwardId.workouts500 => t.awardWorkouts500Line,
  AwardId.winter => t.awardWinterLine,
  _ => '',
};

String _fallbackAwardName(AwardId id) {
  final words = id.name
      .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (match) => '${match[1]} ${match[2]}')
      .replaceAllMapped(RegExp(r'([a-z])(\d)'), (match) => '${match[1]} ${match[2]}');
  return '${words[0].toUpperCase()}${words.substring(1)}';
}
