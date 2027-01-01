import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('warm-up ramp defaults match the pinned three-step sequence', () {
    expect(kWarmupRamp, [(40, 10), (60, 5), (80, 3)]);
    expect(normalizeWarmupRamp(null), kWarmupRamp);
    expect(normalizeWarmupRamp([]), kWarmupRamp);
    expect(normalizeWarmupRamp([(30, 12), (75, 4)]), [(30, 12), (75, 4)]);
  });

  test('warm-up ramp normalization bounds values and drops malformed steps', () {
    expect(
      normalizeWarmupRamp([
        [100, 0],
        ['invalid', 6],
        [25, 30],
      ]),
      [(95, 1), (25, 20)],
    );
  });

  test('state helpers keep editable steps ordered and persist the ramp', () {
    fit.warmupRamp = List.of(kWarmupRamp);
    fit.addRampStep();
    expect(fit.warmupRamp, [(40, 10), (60, 5), (80, 3), (90, 1)]);

    fit.setRampStep(1, pct: 85);
    expect(fit.warmupRamp[1].$1, 75);
    fit.setRampStep(0, reps: 8);
    expect(fit.customRamp, isTrue);
    expect(fit.toJson()['warmupRamp'], [
      [40, 8],
      [75, 5],
      [80, 3],
      [90, 1],
    ]);

    fit.removeRampStep(3);
    expect(fit.warmupRamp, [(40, 8), (75, 5), (80, 3)]);
    fit.resetRamp();
    expect(fit.customRamp, isFalse);
    expect(fit.toJson().containsKey('warmupRamp'), isFalse);
  });

  test('state helpers clamp edits and enforce ramp bounds', () {
    fit.warmupRamp = List.of(kWarmupRamp);
    fit.setRampStep(1, pct: 95, reps: 0);
    expect(fit.warmupRamp[1], (75, 1));
    fit.setRampStep(0, pct: 0, reps: 30);
    expect(fit.warmupRamp[0], (20, 20));

    fit.warmupRamp = [(20, 10), (30, 8), (40, 6), (50, 4), (60, 2)];
    fit.addRampStep();
    expect(fit.warmupRamp, [(20, 10), (30, 8), (40, 6), (50, 4), (60, 2), (70, 1)]);
    final full = List<(int, int)>.of(fit.warmupRamp);
    fit.addRampStep();
    fit.removeRampStep(-1);
    fit.removeRampStep(10);
    expect(fit.warmupRamp, full);

    fit.warmupRamp = [(40, 1)];
    fit.removeRampStep(0);
    expect(fit.warmupRamp, [(40, 1)]);
  });
}
