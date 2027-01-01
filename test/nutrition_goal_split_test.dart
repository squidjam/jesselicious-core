import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/nutrition.dart';

void main() {
  test('nutrition goals derive, edit, serialize, and validate macro shares', () {
    expect(NutritionGoals(protein: 0, carbs: 0, fat: 0).shares, [30, 40, 30]);

    final goals = NutritionGoals(kcal: 2000, protein: 100, carbs: 200, fat: 60);
    expect(goals.shares, [23, 46, 31]);
    final custom = goals.withShares([40, 30, 30]);
    expect(custom.split, [40, 30, 30]);
    expect(custom.withShare(0, 50).shares, [50, 25, 25]);
    expect(NutritionGoals.fromJson(custom.toJson()).split, [40, 30, 30]);

    final legacy = NutritionGoals.fromJson({'k': 2000, 'p': 100, 'c': 200, 'f': 60});
    expect(legacy.split, isNull);
    expect(legacy.shares, goals.shares);
    expect(
      NutritionGoals.fromJson({
        'pc': [40, 30, 29],
      }).split,
      isNull,
    );
    expect(
      NutritionGoals.fromJson({
        'pc': [40, 30],
      }).split,
      isNull,
    );
  });
}
