import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/services/nutrition_widgets.dart';

void main() {
  test('nutrition widget signatures use the logical current day', () {
    final oldCutoff = day_clock.dayCutoffHour;
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = oldCutoff);

    final signature = NutritionWidgets.signature(now: DateTime(2026, 12, 30, 2, 15));

    expect(signature.split('|').last, '29');
  });
}