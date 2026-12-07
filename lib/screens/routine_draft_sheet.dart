import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../catalog/program_templates.dart';
import '../l10n/l10n.dart';
import '../models/exercise.dart';
import '../models/routine_draft.dart';
import '../state/fit_state.dart';
import '../theme/app_theme.dart';
import '../theme/app_colors.dart';
import '../widgets/glass.dart';
import '../widgets/ui_kit.dart';

void showRoutineDraftSheet(BuildContext context) {
  showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _RoutineDraftSheet(),
  );
}

class _RoutineDraftSheet extends StatefulWidget {
  const _RoutineDraftSheet();

  @override
  State<_RoutineDraftSheet> createState() => _RoutineDraftSheetState();
}

class _RoutineDraftSheetState extends State<_RoutineDraftSheet> {
  final _name = TextEditingController();
  late ProgramTemplate _template;
  int _day = 0;
  int _frequency = 3;
  String _goal = 'hold';
  bool _edited = false;
  final List<RoutineDraftExercise> _exercises = [];

  @override
  void initState() {
    super.initState();
    _frequency = fit.profile.weeklyGoal.clamp(1, 7);
    _template = _suggestedTemplate();
    _loadDay();
  }

  ProgramTemplate _suggestedTemplate() {
    final id = _frequency < 3 ? 'fullbody' :
        _goal == 'gain' ? 'ppl' : _frequency <= 3 ? 'fullbody' : _frequency == 4 ? 'upperlower' : 'ppl';
    return kProgramTemplates.firstWhere((template) => template.id == id);
  }

  void _refreshSuggestion() {
    _template = _suggestedTemplate();
    _day = 0;
    _loadDay();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _loadDay() {
    final day = _template.days[_day];
    _name.text = day.name;
    _exercises.clear();
    for (final (name, sets) in day.exercises) {
      final found = fit.matchExerciseByName(name);
        final chosen = found == null ? null : fit.fitsHere(found) && !fit.isArchived(found.id)
          ? found
          : fit.alternativesHere(found, 100).where((exercise) => !fit.isArchived(exercise.id)).firstOrNull;
      final id = chosen?.id ?? 'missing:$name';
      if (_exercises.any((exercise) => exercise.id == id)) continue;
      _exercises.add(RoutineDraftExercise(id: id, sets: sets));
    }
    _edited = false;
  }

  Future<bool> _canReplace() async {
    if (!_edited) return true;
    return await showDialog<bool>(context: context, builder: (dialog) => AlertDialog(
      title: Text(t.discard),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(t.cancel)),
        TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(t.discard)),
      ],
    )) ?? false;
  }

  RoutineDraft get _draft => RoutineDraft(name: _name.text, exercises: List.unmodifiable(_exercises));

  Future<void> _addExercise() async {
    final picked = await showDialog<Exercise>(context: context, builder: (_) => const _ExercisePicker());
    if (picked == null || !mounted || _exercises.any((exercise) => exercise.id == picked.id)) return;
    setState(() { _exercises.add(RoutineDraftExercise(id: picked.id, sets: 3)); _edited = true; });
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final issues = fit.validateRoutineDraft(_draft);
    return Container(
      padding: sheetPad(context),
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      decoration: sheetDecoration(gc),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          SheetTitle(t.newRoutine),
          const SizedBox(height: 16),
          Text(t.goal, style: AppTheme.f(13, weight: FontWeight.w600, color: gc.text)),
          const SizedBox(height: 8),
          SegToggle([
            for (final (goal, label) in [('lose', t.paceLose), ('hold', t.paceHold), ('gain', t.paceGain)])
              SegOption(label, _goal == goal, () async {
                if (_goal == goal || !await _canReplace() || !mounted) return;
                setState(() { _goal = goal; _refreshSuggestion(); });
              }),
          ], hPad: 8),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Text(t.weeklyGoal, style: AppTheme.f(13, weight: FontWeight.w600, color: gc.text))),
            StepperControl(value: '$_frequency', minWidth: 24, gap: 8,
              onDec: () => _changeFrequency(-1),
              onInc: () => _changeFrequency(1)),
          ]),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('template-${_template.id}'),
            initialValue: _template.id,
            decoration: InputDecoration(labelText: t.templates),
            items: [for (final template in kProgramTemplates) DropdownMenuItem(value: template.id, child: Text(template.name))],
            onChanged: (id) async {
              if (id == null || id == _template.id || !await _canReplace() || !mounted) return;
              setState(() {
                _template = kProgramTemplates.firstWhere((template) => template.id == id);
                _day = 0;
                _loadDay();
              });
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            key: ValueKey('${_template.id}-$_day'),
            initialValue: _day,
            decoration: InputDecoration(labelText: t.trainingDay),
            items: [for (var index = 0; index < _template.days.length; index++)
              DropdownMenuItem(value: index, child: Text(_template.days[index].name))],
            onChanged: (day) async {
              if (day == null || day == _day || !await _canReplace() || !mounted) return;
              setState(() { _day = day; _loadDay(); });
            },
          ),
          const SizedBox(height: 12),
          TextField(controller: _name, onChanged: (_) => setState(() => _edited = true), decoration: InputDecoration(labelText: t.nameLabel)),
          const SizedBox(height: 16),
          for (var index = 0; index < _exercises.length; index++)
            _exerciseRow(index),
          const SizedBox(height: 8),
          GhostButton(label: t.addExercise, icon: PhosphorIconsRegular.plus, onTap: _addExercise),
          const SizedBox(height: 16),
          if (issues.contains(RoutineDraftIssue.emptyName))
            Text('Enter a routine name.', style: AppTheme.f(12, color: gc.danger)),
          if (issues.contains(RoutineDraftIssue.emptyExercises))
            Text(t.noExercisesFound, style: AppTheme.f(12, color: gc.danger)),
          if (issues.contains(RoutineDraftIssue.unknownExercise) || issues.contains(RoutineDraftIssue.unavailableEquipment))
            Text('Remove or replace unavailable exercises.', style: AppTheme.f(12, color: gc.danger)),
          const SizedBox(height: 8),
          PrimaryButton(
            label: t.save,
            onTap: issues.isNotEmpty ? null : () {
              final id = fit.saveRoutineDraft(_draft);
              if (id == null) return;
              Navigator.pop(context);
              fit.openRoutine(id);
            },
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        ]),
      ),
    );
  }

  Future<void> _changeFrequency(int delta) async {
    final next = (_frequency + delta).clamp(1, 7);
    if (next == _frequency || !await _canReplace() || !mounted) return;
    setState(() { _frequency = next; _refreshSuggestion(); });
  }

  Widget _exerciseRow(int index) {
    final gc = context.gc;
    final item = _exercises[index];
    final exercise = fit.exerciseById(item.id);
    final invalid = exercise == null || fit.isArchived(item.id) || !fit.fitsHere(exercise);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(exercise == null ? item.id.replaceFirst('missing:', '') : exerciseName(exercise),
              style: AppTheme.f(13, weight: FontWeight.w600, color: gc.text)),
            if (invalid) Text(exercise == null || fit.isArchived(item.id) ? t.noExercisesFound : t.notHereWhy,
              style: AppTheme.f(11, color: gc.danger)),
        ])),
        StepperControl(value: '${item.sets}', minWidth: 24, gap: 6, btnSize: 28,
          onDec: () => setState(() { _exercises[index] = RoutineDraftExercise(id: item.id, sets: (item.sets - 1).clamp(1, 12)); _edited = true; }),
          onInc: () => setState(() { _exercises[index] = RoutineDraftExercise(id: item.id, sets: (item.sets + 1).clamp(1, 12)); _edited = true; })),
        IconButton(tooltip: t.removeFromRoutine, icon: const Icon(PhosphorIconsRegular.x),
          onPressed: () => setState(() { _exercises.removeAt(index); _edited = true; })),
      ]),
    );
  }
}

class _ExercisePicker extends StatefulWidget {
  const _ExercisePicker();
  @override
  State<_ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends State<_ExercisePicker> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final exercises = fit.allExercises.where((exercise) =>
        !fit.isArchived(exercise.id) && fit.fitsHere(exercise) &&
        exerciseName(exercise).toLowerCase().contains(_query.toLowerCase())).take(100).toList();
    return AlertDialog(
      title: Text(t.addExercise),
      content: SizedBox(width: 400, height: 400, child: Column(children: [
        TextField(decoration: InputDecoration(hintText: t.searchExercises), onChanged: (value) => setState(() => _query = value)),
        Expanded(child: ListView.builder(itemCount: exercises.length, itemBuilder: (_, index) {
          final exercise = exercises[index];
          return ListTile(title: Text(exerciseName(exercise)), onTap: () => Navigator.pop(context, exercise));
        })),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel))],
    );
  }
}