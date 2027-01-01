import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/plan_pdf.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('plan detail uses routine-specific sidedness for a slot', () {
    final exercise = fit.exerciseById('EIeI8Vf')!;
    final routine = Routine('pdf-routine', 'PDF routine', [exercise.id], sides: {exercise.id: true});
    fit.routines.add(routine);

    expect(fit.isEachSide(exercise.id), isFalse);
    expect(planPdfDetail(routine, exercise, exercise.id), contains(t.eachSide));
  });
}