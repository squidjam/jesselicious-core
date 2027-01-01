import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/services/home_widget_bridge.dart';

void main() {
  test('home widget stamps use logical today', () {
    final oldCutoff = day_clock.dayCutoffHour;
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = oldCutoff);

    expect(
      HomeWidgetBridge.widgetDay(DateTime(2026, 12, 30, 2, 15)),
      DateTime(2026, 12, 29),
    );
  });
}