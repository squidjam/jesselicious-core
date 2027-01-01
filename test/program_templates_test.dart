import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/program_templates.dart';
import 'package:jesselicious/l10n/l10n.dart';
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

  test('all three calis progression template exercise names resolve in the catalog', () {
    final missing = <String>[];
    for (final id in ['calis-push', 'calis-pull', 'calis-squat']) {
      final template = kProgramTemplates.firstWhere((template) => template.id == id);
      expect(template.days, isNotEmpty);
      for (final day in template.days) {
        for (final entry in day.entries) {
          if (fit.matchExerciseByName(entry.name) == null) missing.add('$id · ${entry.name}');
        }
      }
    }
    expect(missing, isEmpty);
  });

  test('the templates land their sets, notes, supersets and ladders in the routine', () {
    final push = kProgramTemplates.firstWhere((template) => template.id == 'calis-push');
    final pull = kProgramTemplates.firstWhere((template) => template.id == 'calis-pull');
    final squat = kProgramTemplates.firstWhere((template) => template.id == 'calis-squat');
    expect(push.days, hasLength(5));
    expect(pull.days, hasLength(6));
    expect(squat.days, hasLength(6));
    expect(fit.applyTemplate(push), greaterThan(0));
    expect(fit.applyTemplate(pull), greaterThan(0));
    expect(fit.applyTemplate(squat), greaterThan(0));

    final l4 = fit.routines.firstWhere((routine) => routine.name == 'Pull-ups · Level 4');
    expect(l4.exerciseIds, ['negative-pull-up', 'kiJ4Z2K', 'incline-row', 'dead-hang-hold', 'uTBt1HV']);
    expect(l4.chained, {'incline-row', 'dead-hang-hold'});
    expect(l4.exerciseNotes['negative-pull-up'], contains('5–10s'));
    final plan = fit.plannedSets(l4, 'negative-pull-up');
    expect((plan.length, plan.first.reps, fit.routineRest(l4.id, 'negative-pull-up')), (5, 1, 60));
    expect(l4.ladders.single, [
      'eZyBC3j',
      'dead-hang-hold',
      'uTBt1HV',
      'incline-row',
      'kiJ4Z2K',
      'negative-pull-up',
      'lBDjFxJ',
    ]);
  });

  test('each template has a distinct blurb in English, Spanish and Vietnamese', () {
    for (final lang in ['en', 'es', 'vi']) {
      setAppLanguage(lang);
      final blurbs = [
        for (final id in ['calis-push', 'calis-pull', 'calis-squat']) t.templateBlurb(id),
      ];
      expect(blurbs.toSet(), hasLength(3), reason: lang);
      expect(blurbs.every((blurb) => blurb.isNotEmpty), isTrue, reason: lang);
    }
  });
}
