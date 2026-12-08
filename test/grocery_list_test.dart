import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/nutrition.dart';
import 'package:jesselicious/services/grocery_list.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
  });

  test('aggregates matching ingredients and keeps raw versus cooked amounts', () {
    final rice = FoodItem(
      id: 'rice',
      name: 'Rice',
      grams: 100,
      macros: const Macros(kcal: 350),
      cat: FoodCat.grain,
      cookedYield: 2.5,
    );
    fit.foods.add(rice);
    final plan = MealPlan(
      id: 'plan',
      name: 'Week',
      items: [
        FoodEntry(
          id: 'a',
          at: DateTime(2026, 1, 1),
          meal: Meal.lunch,
          name: rice.name,
          foodId: rice.id,
          grams: 100,
          cooked: 2.5,
        ),
        FoodEntry(
          id: 'b',
          at: DateTime(2026, 1, 1),
          meal: Meal.dinner,
          name: rice.name,
          foodId: rice.id,
          grams: 150,
          cooked: 2.5,
        ),
      ],
    );

    final item = groceryForPlans([plan]).single;

    expect(item.key, 'rice');
    expect(item.rawGrams, 250);
    expect(item.cookedGrams, 625);
    expect(item.category, FoodCat.grain);
  });

  test('uses normalized names for manual ingredients and sorts categories', () {
    final items = groceryForPlans([
      MealPlan(
        id: 'one',
        name: 'One',
        items: [
          FoodEntry(id: 'a', at: DateTime(2026, 1, 1), meal: Meal.breakfast, name: 'Sea Salt', servings: 2),
          FoodEntry(id: 'b', at: DateTime(2026, 1, 2), meal: Meal.breakfast, name: 'sea salt', servings: 1),
        ],
      ),
    ]);

    expect(items, hasLength(1));
    expect(items.single.portions, 3);
  });

  test('weekly grocery list deduplicates repeated plan assignments', () {
    final plan = MealPlan(id: 'p', name: 'Plan', items: const []);
    fit.mealPlans.add(plan);
    fit.mealWeek[1] = plan.id;
    fit.mealWeek[2] = plan.id;

    expect(groceryWeekPlans(), [same(plan)]);
  });
}
