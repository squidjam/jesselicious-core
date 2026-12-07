class RoutineDraftExercise {
  const RoutineDraftExercise({required this.id, required this.sets});

  final String id;
  final int sets;
}

enum RoutineDraftIssue { emptyName, emptyExercises, duplicateExercise, unknownExercise, unavailableEquipment, invalidSets }

class RoutineDraft {
  const RoutineDraft({required this.name, required this.exercises});

  final String name;
  final List<RoutineDraftExercise> exercises;

  Set<RoutineDraftIssue> validate({
    required bool Function(String id) exerciseExists,
    required bool Function(String id) equipmentAvailable,
  }) {
    final issues = <RoutineDraftIssue>{};
    if (name.trim().isEmpty) issues.add(RoutineDraftIssue.emptyName);
    if (exercises.isEmpty) issues.add(RoutineDraftIssue.emptyExercises);
    final seen = <String>{};
    for (final exercise in exercises) {
      if (!seen.add(exercise.id)) issues.add(RoutineDraftIssue.duplicateExercise);
      if (!exerciseExists(exercise.id)) {
        issues.add(RoutineDraftIssue.unknownExercise);
      } else if (!equipmentAvailable(exercise.id)) {
        issues.add(RoutineDraftIssue.unavailableEquipment);
      }
      if (exercise.sets < 1 || exercise.sets > 12) issues.add(RoutineDraftIssue.invalidSets);
    }
    return issues;
  }
}