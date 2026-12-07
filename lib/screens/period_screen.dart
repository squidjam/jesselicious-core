import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../models/period.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';

class PeriodScreen extends StatefulWidget {
  const PeriodScreen({super.key});

  @override
  State<PeriodScreen> createState() => _PeriodScreenState();
}

class _PeriodScreenState extends State<PeriodScreen> {
  PeriodEntry? _editing;
  DateTime _start = DateTime.now();
  DateTime? _end;
  int _cycleLength = 28;
  final Set<String> _symptoms = {};
  final _notes = TextEditingController();

  static const _symptomOptions = ['Cramps', 'Bloating', 'Headache', 'Fatigue', 'Low mood'];

  @override
  void initState() {
    super.initState();
    final last = fit.lastPeriod;
    if (last != null) _load(last);
  }

  void _load(PeriodEntry entry) {
    _editing = entry;
    _start = entry.startDate;
    _end = entry.endDate;
    _cycleLength = entry.cycleLength ?? fit.avgCycleLength ?? 28;
    _symptoms
      ..clear()
      ..addAll(entry.symptoms);
    _notes.text = entry.notes;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime initial, DateTime first, DateTime last) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: first,
        lastDate: last,
      );

  Future<void> _pickStart() async {
    final picked = await _pick(_start, DateTime.now().subtract(const Duration(days: 365 * 5)), DateTime.now());
    if (picked == null) return;
    setState(() {
      _start = picked;
      if (_end != null && _end!.isBefore(_start)) _end = _start;
    });
  }

  Future<void> _pickEnd() async {
    final picked = await _pick(_end ?? _start, _start, DateTime.now().add(const Duration(days: 31)));
    if (picked != null) setState(() => _end = picked);
  }

  void _save() {
    final symptoms = _symptoms.toList()..sort();
    if (_editing == null) {
      fit.addPeriodEntry(startDate: _start, endDate: _end, cycleLength: _cycleLength,
          notes: _notes.text, symptoms: symptoms);
    } else {
      fit.updatePeriodEntry(PeriodEntry(id: _editing!.id, startDate: _start, endDate: _end,
          cycleLength: _cycleLength, notes: _notes.text, symptoms: symptoms));
    }
    Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final phase = fit.currentPhase;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
        children: [
          ScreenHeader(title: 'Period log', onBack: () => fit.handleBack(), titleSize: 22),
          const SizedBox(height: 22),
          if (phase != null) ...[
            SoftCard(radius: 18, child: Row(children: [
              Icon(PhosphorIconsFill.drop, color: gc.lavender, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Cycle day ${fit.currentCycleDay}', style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text)),
                Text(phase.name, style: AppTheme.f(12, color: gc.textSecondary)),
              ])),
            ])),
            const SizedBox(height: 14),
          ],
          if (fit.nextExpectedPeriod case final expected?) ...[
            SoftCard(radius: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(PhosphorIconsRegular.calendar, color: gc.teal, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text('Next period estimate: ${t.shortDate(expected)}',
                  style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text))),
              ]),
              if (fit.fertileWindow case final window?) ...[
                const SizedBox(height: 6),
                Text('Estimated fertile window: ${t.shortDate(window.start)}–${t.shortDate(window.end)}',
                  style: AppTheme.f(12.5, color: gc.textSecondary)),
              ],
              const SizedBox(height: 8),
              Text('Calendar estimates only. They are not contraception or medical advice.',
                style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.35)),
            ])),
            const SizedBox(height: 14),
          ],
          _dateRow(gc, 'Started', _start, _pickStart),
          const SizedBox(height: 10),
          _dateRow(gc, 'Ended', _end, _pickEnd, empty: 'Still ongoing'),
          if (_end != null) ...[
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => setState(() => _end = null), child: const Text('Mark ongoing'))),
          ],
          const SizedBox(height: 12),
          ToolRow(label: 'Average cycle', control: StepperControl(
            value: '$_cycleLength days', minWidth: 70,
            onDec: () => setState(() => _cycleLength = (_cycleLength - 1).clamp(15, 60)),
            onInc: () => setState(() => _cycleLength = (_cycleLength + 1).clamp(15, 60)),
          )),
          const SizedBox(height: 14),
          SoftCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Symptoms', style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final symptom in _symptomOptions)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _symptoms.contains(symptom) ? _symptoms.remove(symptom) : _symptoms.add(symptom)),
                  child: Pill(label: symptom, bg: _symptoms.contains(symptom) ? gc.lavender : gc.bgRaised2,
                    fg: _symptoms.contains(symptom) ? gc.onLavender : gc.textSecondary,
                    onTap: () => setState(() => _symptoms.contains(symptom) ? _symptoms.remove(symptom) : _symptoms.add(symptom)),
                    hPad: 12, vPad: 8, fontSize: 12),
                ),
            ]),
          ])),
          const SizedBox(height: 14),
          TextField(
            controller: _notes,
            minLines: 3,
            maxLines: 5,
            decoration: InputDecoration(labelText: 'Notes', hintText: 'Optional details', filled: true,
              fillColor: gc.bgRaised,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none)),
          ),
          const SizedBox(height: 18),
          PrimaryButton(label: t.save, onTap: _save),
          if (_editing != null) ...[
            const SizedBox(height: 10),
            TextButton.icon(key: const ValueKey('period-delete'),
              onPressed: () { fit.removePeriodEntry(_editing!.id); Navigator.maybePop(context); },
              icon: const Icon(PhosphorIconsRegular.trash), label: const Text('Delete entry')),
            const SizedBox(height: 4),
            TextButton(onPressed: () { setState(() { _editing = null; _start = DateTime.now(); _end = null; _cycleLength = fit.avgCycleLength ?? 28; _symptoms.clear(); _notes.clear(); }); },
              child: const Text('Add a new entry')),
          ],
        ],
      ),
    );
  }

  Widget _dateRow(GymColors gc, String label, DateTime? value, Future<void> Function() pick, {String? empty}) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: pick,
        child: SoftCard(radius: 18, padding: const EdgeInsets.all(16), child: Row(children: [
          SizedBox(width: 64, child: Text(label, style: AppTheme.f(13, weight: FontWeight.w600, color: gc.textSecondary))),
          Expanded(child: Text(value == null ? (empty ?? '') : t.shortDate(value),
              style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text))),
          Icon(PhosphorIconsRegular.calendarBlank, color: gc.teal, size: 18),
        ])),
      );
}
