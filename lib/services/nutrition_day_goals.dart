import '../models/nutrition.dart';
import '../state/fit_state.dart';

class NutritionDayGoals {
  const NutritionDayGoals._();

  static bool isTrainingDay(FitState state, DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    if (state.sessions.any((session) {
      final start = DateTime(session.day.year, session.day.month, session.day.day);
      return start == key || DateTime(session.date.year, session.date.month, session.date.day) == key;
    })) {
      return true;
    }
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    if (key.isBefore(todayKey)) return false;
    return state.routinesOn(key).isNotEmpty;
  }

  static NutritionGoals goalsFor(FitState state, DateTime day) {
    final rest = state.restGoals;
    if (rest == null || isTrainingDay(state, day)) return state.activeGoals;
    final active = state.activeGoals;
    return rest.copyWith(
      waterMl: active.waterMl,
      glassMl: active.glassMl,
      fiber: active.fiber,
      sugar: active.sugar,
      sodium: active.sodium,
      iron: active.iron,
      potassium: active.potassium,
    );
  }

  static int kcalBudget(FitState state, DateTime day) =>
      goalsFor(state, day).kcal + (state.addBurned ? state.burnedOn(day) : 0);
}
