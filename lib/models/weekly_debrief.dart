import '../state/fit_state.dart';

class WeeklyDebrief {
  const WeeklyDebrief({
    required this.start,
    required this.end,
    required this.sessions,
    required this.trainingDays,
    required this.sets,
    required this.volumeKg,
    required this.goalPct,
    required this.insights,
  });

  final DateTime start;
  final DateTime end;
  final int sessions;
  final int trainingDays;
  final int sets;
  final double volumeKg;
  final int goalPct;
  final List<({String kind, String text, String? exerciseId})> insights;

  bool get hasData => sessions > 0;

  factory WeeklyDebrief.fromState(FitState state) => WeeklyDebrief(
        start: state.weekStartDate,
        end: shiftDays(state.weekStartDate, 6),
        sessions: state.sessionsThisWeek,
        trainingDays: state.daysDoneThisWeek,
        sets: state.weekSetCount,
        volumeKg: state.volumeThisWeekKg,
        goalPct: state.goalPct,
        insights: List.unmodifiable(state.weekInsights),
      );
}
