import '../models/nutrition.dart';
import '../state/fit_state.dart';

class GroceryItem {
  GroceryItem({
    required this.key,
    required this.name,
    required this.category,
    this.rawGrams = 0,
    this.cookedGrams = 0,
    this.liquid = false,
    this.portions = 0,
  });

  final String key;
  final String name;
  final FoodCat? category;
  double rawGrams;
  double cookedGrams;
  final bool liquid;
  double portions;
}

List<GroceryItem> groceryForPlans(Iterable<MealPlan> plans) {
  final items = <String, GroceryItem>{};
  for (final plan in plans) {
    for (final entry in plan.items) {
      final food = fit.foodById(entry.foodId);
      final key = entry.foodId.isNotEmpty ? entry.foodId : entry.name.trim().toLowerCase();
      if (key.isEmpty) continue;
      final item = items.putIfAbsent(
        key,
        () =>
            GroceryItem(key: key, name: food?.name ?? entry.name, category: food?.cat, liquid: entry.liquid),
      );
      item.rawGrams += entry.totalGrams;
      if (entry.cooked > 0) item.cookedGrams += entry.shownGrams;
      if (entry.grams <= 0) item.portions += entry.servings;
    }
  }
  return items.values.toList()..sort((a, b) {
    final ac = a.category?.index ?? FoodCat.values.length;
    final bc = b.category?.index ?? FoodCat.values.length;
    return ac != bc ? ac.compareTo(bc) : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
}

List<MealPlan> groceryWeekPlans() {
  final ids = <String>{};
  for (final weekday in fit.mealWeek.values) {
    if (weekday.isNotEmpty) ids.add(weekday);
  }
  return [for (final id in ids) ?fit.mealPlanById(id)];
}
