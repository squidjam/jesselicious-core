import 'package:flutter/material.dart';

import '../catalog/detailed_muscles.dart';
import '../l10n/l10n.dart';
import '../services/food_library.dart' show foldText;
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'glass.dart';
import 'ui_kit.dart';

class DetailedMuscleTargets extends StatelessWidget {
  const DetailedMuscleTargets({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    return DetailedMuscleSelectionField(
      targets: fit.detailedMuscles.targetsFor(exerciseId),
      labels: fit.detailedLabels,
      onTap: () => showAppSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _DetailedMuscleSheet(exerciseId: exerciseId),
      ),
    );
  }
}

class DetailedMuscleSelectionField extends StatelessWidget {
  const DetailedMuscleSelectionField({
    super.key,
    required this.targets,
    required this.labels,
    required this.onTap,
  });

  final List<String> targets;
  final Map<String, String> labels;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final selected = targets.where((id) => !fit.isDetailedLabelDeleted(id)).toList();
    final names = detailedCustomLabelNames(labels);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.detailTargets,
                style: AppTheme.f(12, weight: FontWeight.w700, color: gc.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: selected.isEmpty
                    ? [Text(t.detailEmptySelection, style: AppTheme.f(12, color: gc.textTertiary))]
                    : [
                        for (final id in selected)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: gc.bgRaised2,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              detailedTargetLabel(id, names),
                              style: AppTheme.f(11, color: gc.textSecondary),
                            ),
                          ),
                      ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<DetailedMuscleSelection?> showDetailedMuscleSelection(
  BuildContext context, {
  required List<String> targets,
  Map<String, String> stagedLabels = const {},
}) => showAppSheet<DetailedMuscleSelection>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => _DetailedMuscleSheet(targets: targets, stagedLabels: stagedLabels),
);

class _DetailedMuscleSheet extends StatefulWidget {
  const _DetailedMuscleSheet({this.exerciseId, this.targets = const [], this.stagedLabels = const {}});

  final String? exerciseId;
  final List<String> targets;
  final Map<String, String> stagedLabels;

  @override
  State<_DetailedMuscleSheet> createState() => _DetailedMuscleSheetState();
}

class _DetailedMuscleSheetState extends State<_DetailedMuscleSheet> {
  bool _changed = false;
  late final _selected =
      (widget.exerciseId == null ? widget.targets : fit.detailedMuscles.targetsFor(widget.exerciseId!))
          .where((id) => !fit.isDetailedLabelDeleted(id))
          .toSet();
  late final _query = TextEditingController();
  late final _stagedLabels = {
    for (final entry in widget.stagedLabels.entries)
      if (!fit.isDetailedLabelDeleted(entry.key)) entry.key: entry.value,
  };

  Map<String, String> get _labels => {...fit.detailedLabels, ..._stagedLabels};

  bool _matches(DetailedMuscleTarget target, String query) {
    final aliases = _targetAliases[target.id] ?? const <String>[];
    final foldedQuery = foldText(query);
    final searchable =
        '${target.name} ${target.localizedName} ${target.id.replaceAll(RegExp(r'[:_-]'), ' ')}';
    if (foldText(searchable).contains(foldedQuery)) return true;
    return aliases.any((alias) {
      final foldedAlias = foldText(alias);
      return foldedAlias.length <= 3 ? foldedAlias == foldedQuery : foldedAlias.contains(foldedQuery);
    });
  }

  bool _nameTaken(String name, {String? except}) {
    final normalized = foldText(normalizeDetailedMuscleLabel(name));
    if (detailedMuscleTargets.any(
      (target) => foldText(target.name) == normalized || foldText(target.localizedName) == normalized,
    )) {
      return true;
    }
    return _labels.entries.any((entry) => entry.key != except && foldText(entry.value) == normalized);
  }

  void _createLabel() {
    final name = normalizeDetailedMuscleLabel(_query.text);
    if (name.isEmpty || _nameTaken(name)) return;
    final id = fit.newDetailedLabelId();
    setState(() {
      _changed = true;
      _stagedLabels[id] = name;
      _selected.add(id);
      _query.clear();
    });
  }

  Future<void> _renameLabel(String id) async {
    final current = _labels[id];
    if (current == null) return;
    final controller = TextEditingController(text: current);
    final next = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.detailRenameLabel),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dialog, controller.text), child: Text(t.save)),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || next == null) return;
    final normalized = normalizeDetailedMuscleLabel(next);
    if (normalized.isEmpty || normalized == current || _nameTaken(normalized, except: id)) return;
    setState(() {
      if (_stagedLabels.containsKey(id)) {
        _changed = true;
        _stagedLabels[id] = normalized;
      } else {
        fit.renameDetailedLabel(id, normalized);
      }
    });
  }

  Future<void> _deleteLabel(String id) async {
    final name = _labels[id];
    if (name == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.detailDeleteLabel),
        content: Text(t.detailDeleteLabelBody(name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(t.deleteCaps)),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      if (_stagedLabels.remove(id) == null) {
        fit.deleteDetailedLabel(id);
      } else {
        _changed = true;
      }
      if (_selected.remove(id)) _changed = true;
    });
  }

  void _save() {
    final exerciseId = widget.exerciseId;
    if (exerciseId != null) {
      fit.setDetailedMuscleTargets(exerciseId, _selected.toList(), labels: _stagedLabels);
      Navigator.of(context).pop();
    } else if (!_changed) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pop((targets: _selected.toList(), labels: _stagedLabels, inherit: false));
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final query = _query.text.trim().toLowerCase();
    final groups = <String, List<DetailedMuscleTarget>>{};
    for (final target in detailedMuscleTargets) {
      if (query.isNotEmpty && !_matches(target, query)) continue;
      (groups[target.region] ??= []).add(target);
    }
    final customNames = detailedCustomLabelNames(_labels);
    final custom =
        customNames.entries
            .where((entry) => query.isEmpty || foldText(entry.value).contains(foldText(query)))
            .toList()
          ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));
    final hasMatches = groups.isNotEmpty || custom.isNotEmpty;
    return AppSheet(
      children: [
        SheetTitle(t.detailTargets),
        const SizedBox(height: 12),
        SearchField(
          controller: _query,
          hint: t.detailSearchTargets,
          color: gc.bgRaised2,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (query.isNotEmpty && !hasMatches) ...[
          Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(t.detailNoMatches)),
          if (!_nameTaken(_query.text))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                key: const ValueKey('create-detailed-target-label'),
                onPressed: _createLabel,
                icon: const Icon(Icons.add),
                label: Text(t.detailCreateNamed(normalizeDetailedMuscleLabel(_query.text))),
              ),
            ),
        ],
        for (final entry in groups.entries) ...[
          SectionLabel(entry.key),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final target in entry.value)
                Wrap(
                  children: [
                    FilterChip(
                      key: ValueKey(target.id),
                      label: Text(target.localizedName),
                      selected: _selected.contains(target.id),
                      onSelected: (value) => setState(() {
                        _changed = true;
                        if (value) {
                          _selected.add(target.id);
                        } else {
                          _selected.remove(target.id);
                        }
                      }),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: fit.detailedMuscleFilters.isPinned(target.id)
                          ? t.detailUnpinTarget
                          : t.detailPinTarget,
                      onPressed: () => setState(() => fit.toggleDetailedMuscleFilterPin(target.id)),
                      icon: Icon(
                        fit.detailedMuscleFilters.isPinned(target.id)
                            ? Icons.push_pin
                            : Icons.push_pin_outlined,
                        size: 18,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        if (custom.isNotEmpty) ...[
          SectionLabel(t.detailCustom),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final entry in custom)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: FilterChip(
                        label: Text(entry.value, maxLines: 1, overflow: TextOverflow.ellipsis),
                        selected: _selected.contains(entry.key),
                        onSelected: (value) => setState(() {
                          _changed = true;
                          if (value) {
                            _selected.add(entry.key);
                          } else {
                            _selected.remove(entry.key);
                          }
                        }),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: t.detailManageLabel,
                      onSelected: (action) =>
                          action == 'rename' ? _renameLabel(entry.key) : _deleteLabel(entry.key),
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'rename', child: Text(t.detailRenameLabel)),
                        PopupMenuItem(value: 'delete', child: Text(t.detailDeleteAction)),
                      ],
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        if (widget.exerciseId != null && !fit.detailedMuscles.inherits(widget.exerciseId!))
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () {
                fit.resetDetailedMuscleTargets(widget.exerciseId!);
                Navigator.of(context).pop();
              },
              child: Text(t.detailReset),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            key: const ValueKey('save-detailed-targets'),
            onPressed: _save,
            child: Text(t.detailSaveTargets),
          ),
        ),
      ],
    );
  }
}

const _targetAliases = <String, List<String>>{
  'muscle:pectoralis-major': ['pec', 'pecs', 'chest muscle', 'lower chest', 'pecho', 'pectorales'],
  'muscle:pectoralis-major-clavicular': ['upper chest', 'clavicular head', 'upper pecs'],
  'muscle:pectoralis-major-sternocostal': ['lower chest', 'sternocostal head', 'sternal pecs'],
  'muscle:deltoid-anterior': ['front delt', 'front delts', 'clavicular deltoid'],
  'muscle:deltoid-lateral': ['side delt', 'side delts', 'middle delt', 'middle delts', 'acromial deltoid'],
  'muscle:deltoid-posterior': ['rear delt', 'rear delts', 'spinal deltoid', 'scapular spinal deltoid'],
  'muscle:trapezius-upper': ['traps', 'upper traps', 'descending trapezius', 'trapecios'],
  'muscle:trapezius-middle': ['traps', 'mid traps', 'middle traps', 'transverse trapezius'],
  'muscle:trapezius-lower': ['traps', 'lower traps', 'ascending trapezius'],
  'muscle:latissimus-dorsi': ['lats', 'dorsales'],
  'group:quadriceps': ['quads', 'cuadriceps'],
  'group:knee-flexing-hamstrings': ['hams', 'isquios', 'femoral'],
  'group:hip-extending-hamstrings': ['hams', 'isquios', 'femoral'],
  'group:triceps-surae': ['calves', 'gemelos', 'pantorrilla'],
  'muscle:gastrocnemius': ['calves', 'gastroc', 'gemelos'],
  'muscle:gastrocnemius-lateral': ['calves', 'outer calf'],
  'muscle:gastrocnemius-medial': ['calves', 'inner calf'],
  'muscle:soleus': ['calves'],
  'muscle:supraspinatus': ['rotator cuff', 'manguito rotador'],
  'muscle:infraspinatus': ['rotator cuff', 'manguito rotador'],
  'muscle:teres-minor': ['rotator cuff', 'manguito rotador'],
  'muscle:subscapularis': ['rotator cuff', 'manguito rotador'],
  'muscle:rectus-abdominis': ['abs', 'abdominales'],
  'group:abdominal-obliques': ['obliques', 'abs'],
  'muscle:transversus-abdominis': ['tra'],
  'muscle:sternocleidomastoid': ['scm'],
  'muscle:tensor-fasciae-latae': ['tfl'],
  'muscle:fibularis-longus': ['peroneus longus', 'peroneals'],
  'muscle:fibularis-brevis': ['peroneus brevis', 'peroneals'],
  'muscle:fibularis-tertius': ['peroneus tertius', 'peroneals'],
  'group:lateral-fibularis': ['lateral peroneals'],
  'muscle:tibialis-anterior': ['tib ant', 'anterior tibialis'],
  'muscle:tibialis-posterior': ['tib post', 'posterior tibialis'],
  'muscle:semispinalis-cervicis': ['semispinalis colli'],
  'muscle:cervical-multifidus': ['multifidus colli', 'multifidus cervicis'],
  'muscle:lumbar-multifidus': ['multifidus lumborum'],
  'muscle:adductor-magnus-ischiocondylar': ['hamstring part of adductor magnus'],
  'muscle:vastus-lateralis': ['vl'],
  'muscle:vastus-medialis': ['vm'],
  'muscle:vastus-intermedius': ['vi'],
  'muscle:gluteus-maximus': ['glutes'],
  'muscle:biceps-brachii': ['biceps'],
  'muscle:triceps-brachii': ['triceps'],
  'muscle:flexor-carpi-radialis': ['fcr'],
  'muscle:flexor-carpi-ulnaris': ['fcu'],
  'muscle:extensor-carpi-radialis-longus': ['ecrl'],
  'muscle:extensor-carpi-radialis-brevis': ['ecrb'],
  'muscle:extensor-carpi-ulnaris': ['ecu'],
  'muscle:flexor-digitorum-superficialis': ['fds'],
  'muscle:flexor-digitorum-profundus': ['fdp'],
  'muscle:flexor-pollicis-longus': ['fpl'],
  'muscle:extensor-digitorum': ['edc', 'extensor digitorum communis'],
  'muscle:extensor-indicis': ['eip'],
  'muscle:extensor-digiti-minimi': ['edm'],
  'muscle:extensor-pollicis-longus': ['epl'],
  'muscle:extensor-pollicis-brevis': ['epb'],
  'muscle:flexor-hallucis-longus': ['fhl'],
  'muscle:flexor-digitorum-longus': ['fdl'],
  'muscle:extensor-hallucis-longus': ['ehl'],
  'muscle:extensor-digitorum-longus': ['edl'],
};
