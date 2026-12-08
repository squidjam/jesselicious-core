import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('every tool in the menu has a screen behind it', () {
    expect(kToolMeta.map((t) => t.id).toSet(),
        {'rm', 'bmi', 'cal', 'bf', 'ffmi', 'plate', 'warmup', 'rpe', 'dots', 'wilks', 'protein', 'water'});
    for (final t in kToolMeta) {
      expect(t.name.trim(), isNotEmpty);
      expect(t.desc.trim(), isNotEmpty);
    }
  });

  group('Wilks', () {
    test('score is independent of the selected gender', () {
      fit.dotsBody = 80;
      fit.dotsSquat = 160;
      fit.dotsBench = 100;
      fit.dotsDeadlift = 160;
      final scores = <double>[];
      for (final gender in ['male', 'female', 'both', 'none']) {
        fit.setDotsGender(gender);
        scores.add(fit.wilksScore);
      }
      expect(scores.toSet(), hasLength(1));
      expect(scores.first, greaterThan(0));
    });
  });

  group('FFMI', () {
    test('175 cm, 75 kg, 15 % produces a neutral score and level', () {
      fit.ffmiHeight = 175;
      fit.ffmiWeight = 75;
      fit.ffmiBf = 15;
      expect(fit.ffmiLean, closeTo(63.75, 0.01));
      expect(fit.ffmiScore, closeTo(21.1, 0.05));
      final level = fit.ffmiLevel;
      for (final gender in ['male', 'female', 'both', 'none']) {
        fit.setFfmiGender(gender);
        expect(fit.ffmiLevel, level);
      }
    });
  });

  group('1RM (Epley)', () {
    test('100 kg x 5 → 116.7', () {
      fit.rmWeight = 100;
      fit.rmReps = 5;
      expect(fit.rmResult, closeTo(116.7, 0.05));
    });

    test('a single rep is the max itself', () {
      fit.rmWeight = 140;
      fit.rmReps = 1;
      expect(fit.rmResult, closeTo(144.7, 0.05));
    });
  });

  group('BMI', () {
    test('75 kg, 175 cm → 24.5 Normal', () {
      fit.bmiWeight = 75;
      fit.bmiHeight = 175;
      expect(fit.bmiVal, closeTo(24.5, 0.05));
      expect(fit.bmiCat, 'Normal');
    });

    test('the categories land on the WHO cut-offs', () {
      fit.bmiHeight = 100;
      fit.bmiWeight = 18.4;
      expect(fit.bmiCat, 'Underweight');
      fit.bmiWeight = 18.5;
      expect(fit.bmiCat, 'Normal');
      fit.bmiWeight = 25;
      expect(fit.bmiCat, 'Overweight');
      fit.bmiWeight = 30;
      expect(fit.bmiCat, 'Obese');
    });
  });

  group('Calories (goal-adjusted neutral estimate)', () {
    setUp(() {
      fit.calAge = 28;
      fit.calHeight = 175;
      fit.calWeight = 75;
      fit.calActivity = 1.55;
      fit.calGoal = 'hold';
    });

    test('maintenance ignores selected gender', () {
      final values = <int>[];
      for (final gender in ['male', 'female', 'both', 'none']) {
        fit.setCalGender(gender);
        values.add(fit.tdee);
      }
      expect(values.toSet(), hasLength(1));
    });

    test('lose, keep and grow change the same neutral base by goal', () {
      final hold = fit.tdee;
      fit.setCalGoal('lose');
      final lose = fit.tdee;
      fit.setCalGoal('gain');
      final gain = fit.tdee;
      expect(lose, lessThan(hold));
      expect(gain, greaterThan(hold));
    });

    test('macros split 30/40/30 and add back up to the target', () {
      final kcal = fit.calProtein * 4 + fit.calCarbs * 4 + fit.calFat * 9;
      expect(kcal, closeTo(fit.tdee, 6));
    });

    test('the activity label matches the factor', () {
      for (final (factor, label) in [
        (1.2, 'Sedentary'),
        (1.375, 'Light'),
        (1.55, 'Moderate'),
        (1.725, 'Active'),
      ]) {
        fit.calActivity = factor;
        expect(fit.activityLabel, label);
      }
    });
  });

  group('Body fat (neutral estimate)', () {
    test('uses height, weight and age without a gender selector', () {
      fit.bfHeight = 175;
      fit.bfWeight = 75;
      fit.bfAge = 28;
      final value = fit.bfVal;
      for (final gender in ['male', 'female', 'both', 'none']) {
        fit.setBfGender(gender);
        expect(fit.bfVal, value);
      }
    });

    test('absurd input is clamped instead of returning nonsense', () {
      fit.bfHeight = 175;
      fit.bfWeight = 30;
      fit.bfAge = 10;
      expect(fit.bfVal, greaterThanOrEqualTo(3));
      fit.bfWeight = 300;
      fit.bfAge = 90;
      expect(fit.bfVal, lessThanOrEqualTo(50));
    });
  });

  group('Plates', () {
    test('100 kg on a 20 kg bar → 25 + 15 per side', () {
      fit.plateTarget = 100;
      fit.plateBar = 20;
      final b = fit.plateBreakdown;
      expect(b.map((p) => '${fmt(p.weight)}x${p.count}'), ['25x1', '15x1']);
    });

    test('the plates always add up to the target', () {
      for (final target in [60.0, 82.5, 100.0, 142.5, 227.5]) {
        fit.plateTarget = target;
        fit.plateBar = 20;
        final perSide = fit.plateBreakdown.fold(0.0, (a, p) => a + p.weight * p.count);
        expect(perSide * 2 + 20, closeTo(target, 0.01), reason: 'con $target kg');
      }
    });

    test('an empty or lighter-than-bar target asks for no plates', () {
      fit.plateBar = 20;
      fit.plateTarget = 20;
      expect(fit.plateBreakdown, isEmpty);
      fit.plateTarget = 10;
      expect(fit.plateBreakdown, isEmpty);
    });
  });

  group('Warm-up', () {
    test('ramps 40/60/80/90% of the target, rounded to 2.5', () {
      fit.warmupTarget = 100;
      final sets = fit.warmupSets;
      expect(sets.map((s) => s.pct), ['40%', '60%', '80%', '90%']);
      expect(sets.map((s) => s.weight), [40.0, 60.0, 80.0, 90.0]);
      expect(sets.map((s) => s.reps), [10, 5, 3, 1]);
    });

    test('weights land on loadable plate increments', () {
      fit.warmupTarget = 137;
      for (final s in fit.warmupSets) {
        expect(s.weight % 2.5, closeTo(0, 0.001), reason: '${s.pct} = ${s.weight}');
      }
    });
  });

  test('the profile feeds calculators with body and activity data, not gender', () {
    fit.updateProfile(name: 'Test', gender: 'female');
    final compatibilityGender = fit.calGender;
    expect(fit.calHeight, fit.profile.heightCm);
    expect(fit.bmiWeight, fit.profile.weightKg);
    fit.updateProfile(gender: 'male');
    expect(fit.calGender, compatibilityGender);
  });

  test('protein and water follow weight, goal and training', () {
    fit.protWeight = 80;
    fit.setProtGoal('hold');
    expect((fit.protLow, fit.protHigh), (110, 145));
    fit.setProtGoal('lose');
    expect((fit.protLow, fit.protHigh), (145, 175));
    fit.waterWeight = 80;
    fit.waterMinutes = 0;
    expect(fit.waterLiters, 2.8);
    fit.bumpWaterMinutes(60);
    expect(fit.waterLiters, 3.5);
  });
}
