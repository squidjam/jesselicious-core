import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('every tool in the menu has a screen behind it', () {
    expect(kToolMeta.map((t) => t.id).toSet(), {
      'rm',
      'bmi',
      'cal',
      'bf',
      'ffmi',
      'plate',
      'warmup',
      'rpe',
      'dots',
      'wilks',
      'protein',
      'water',
    });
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

  group('Body fat (Navy circumference formula)', () {
    test('uses the sex-specific circumference formula', () {
      fit.bfHeight = 178;
      fit.bfNeck = 38;
      fit.bfWaist = 88;
      fit.bfHip = 95;
      fit.bfSex = 'male';
      expect(fit.bfVal, 18.7);
      fit.setBfSex('female');
      expect(fit.bfVal, 27.5);
    });

    test('seeds the formula sex from profile gender', () {
      fit.updateProfile(gender: 'female');
      expect(fit.bfSex, 'female');
      fit.updateProfile(gender: 'both');
      expect(fit.bfSex, 'male');
    });

    test('clamps extreme girth inputs instead of returning nonsense', () {
      fit.bfHeight = 100;
      fit.bfWaist = 40;
      fit.bfNeck = 60;
      fit.bfSex = 'male';
      expect(fit.bfVal, 3);
      fit.bfWaist = 200;
      fit.bfNeck = 20;
      expect(fit.bfVal, 50);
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
    test('uses the configured three-step ramp', () {
      fit.warmupTarget = 100;
      final sets = fit.warmupSets;
      expect(sets.map((s) => s.pct), ['40%', '60%', '80%']);
      expect(sets.map((s) => s.weight), [40.0, 60.0, 80.0]);
      expect(sets.map((s) => s.reps), [10, 5, 3]);
    });

    test('calculator steps follow the saved custom ramp', () {
      fit.setWarmupRamp([(30, 12), (75, 4)]);
      fit.warmupTarget = 100;

      final sets = fit.warmupSets;

      expect(sets.map((s) => s.pct), ['30%', '75%']);
      expect(sets.map((s) => s.weight), [30.0, 75.0]);
      expect(sets.map((s) => s.reps), [12, 4]);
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

  group('Suggested activity', () {
    setUp(() => fit.sessions.clear());

    test('returns no suggestion without workout history', () {
      expect(fit.suggestedActivity, isNull);
    });

    test('uses four-week workout frequency thresholds', () {
      final now = DateTime.now();
      void log(int count) {
        fit.sessions
          ..clear()
          ..addAll([
            for (var i = 0; i < count; i++) LoggedSession(now.subtract(Duration(days: i)), 1800, []),
          ]);
      }

      fit.sessions.add(LoggedSession(now.subtract(const Duration(days: 60)), 1800, []));
      expect(fit.suggestedActivity, 1.2);
      log(6);
      expect(fit.suggestedActivity, 1.375);
      log(16);
      expect(fit.suggestedActivity, 1.55);
      log(24);
      expect(fit.suggestedActivity, 1.725);
    });

    test('excludes sessions at the 28-day boundary', () {
      fit.sessions.add(LoggedSession(DateTime.now().subtract(const Duration(days: 28)), 1800, []));
      for (var i = 0; i < 3; i++) {
        fit.sessions.add(LoggedSession(DateTime.now().subtract(Duration(days: i)), 1800, []));
      }
      expect(fit.suggestedActivity, 1.2);
      fit.sessions.add(LoggedSession(DateTime.now(), 1800, []));
      expect(fit.suggestedActivity, 1.375);
    });
  });
}
