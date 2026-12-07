import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../models/mood.dart';
import '../models/note.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  DateTime _date = DateTime.now();
  int _mood = 3;
  int? _energy;
  int? _stress;
  int? _sleep;
  int? _pain;
  final _notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    final entry = fit.todayMood;
    if (entry != null) _load(entry);
  }

  void _load(MoodEntry entry) {
    _date = entry.date;
    _mood = entry.mood;
    _energy = entry.energy;
    _stress = entry.stress;
    _sleep = entry.sleep;
    _pain = entry.pain;
    _notes.text = entry.notes;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      final entry = fit.moodOn(picked);
      if (entry == null) {
        _mood = 3;
        _energy = _stress = _sleep = _pain = null;
        _notes.clear();
      } else {
        _load(entry);
      }
    });
  }

  void _save() async {
    fit.addMoodEntry(date: _date, mood: _mood, notes: _notes.text,
        energy: _energy, stress: _stress, sleep: _sleep, pain: _pain);
    final hasNotes = _notes.text.trim().isNotEmpty;
    final write = hasNotes && mounted && (await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Write about it?'),
        content: const Text('Your mood is saved. Would you like to continue in your private journal?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(t.cancel)),
          TextButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Open journal')),
        ],
      ),
    ) ?? false);
    if (!mounted) return;
    if (write == true) {
      fit.openNoteEditor(date: _date, kind: NoteKind.note);
    } else {
      Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
        children: [
          ScreenHeader(title: 'Mood check-in', onBack: () => fit.handleBack(), titleSize: 22),
          const SizedBox(height: 22),
          _dateCard(gc),
          const SizedBox(height: 14),
          SoftCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('How do you feel?', style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text)),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              for (var score = 1; score <= 5; score++)
                GestureDetector(
                  key: ValueKey('mood-$score'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _mood = score),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 54, height: 54, alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _mood == score ? gc.teal.withValues(alpha: 0.18) : gc.bgRaised2,
                      shape: BoxShape.circle,
                      border: Border.all(color: _mood == score ? gc.teal : gc.border, width: 1.5),
                    ),
                    child: Text(moodEmoji(score), style: const TextStyle(fontSize: 28)),
                  ),
                ),
            ]),
          ])),
          const SizedBox(height: 14),
          _score(gc, 'Energy', _energy, (value) => setState(() => _energy = value)),
          const SizedBox(height: 10),
          _score(gc, 'Stress', _stress, (value) => setState(() => _stress = value)),
          const SizedBox(height: 10),
          _score(gc, 'Sleep', _sleep, (value) => setState(() => _sleep = value)),
          const SizedBox(height: 10),
          _score(gc, 'Pain', _pain, (value) => setState(() => _pain = value)),
          const SizedBox(height: 14),
          TextField(
            controller: _notes,
            minLines: 3,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: 'Notes',
              hintText: 'Anything useful to remember?',
              filled: true,
              fillColor: gc.bgRaised,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(label: t.save, onTap: _save),
          if (fit.moodOn(_date) case final existing?) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              key: const ValueKey('mood-delete'),
              onPressed: () {
                fit.removeMoodEntry(existing.id);
                Navigator.maybePop(context);
              },
              icon: const Icon(PhosphorIconsRegular.trash),
              label: const Text('Delete entry'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dateCard(GymColors gc) => GestureDetector(
    key: const ValueKey('mood-date'),
    behavior: HitTestBehavior.opaque,
    onTap: _pickDate,
    child: SoftCard(radius: 18, padding: const EdgeInsets.all(16), child: Row(children: [
      Icon(PhosphorIconsRegular.calendarBlank, color: gc.teal, size: 18),
      const SizedBox(width: 12),
      Expanded(child: Text(t.shortDate(_date), style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text))),
      Icon(PhosphorIconsBold.caretRight, color: gc.textTertiary, size: 13),
    ])),
  );

  Widget _score(GymColors gc, String label, int? value, ValueChanged<int?> apply) => SoftCard(
    radius: 18,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(children: [
      SizedBox(width: 64, child: Text(label, style: AppTheme.f(13, weight: FontWeight.w600, color: gc.text))),
      Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        for (var i = 1; i <= 5; i++) ...[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => apply(value == i ? null : i),
            child: Container(
              width: 32, height: 32, alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value == i ? gc.lavender : gc.bgRaised2,
              ),
              child: Text('$i', style: AppTheme.f(12, weight: FontWeight.w700,
                  color: value == i ? gc.onLavender : gc.textSecondary)),
            ),
          ),
          if (i < 5) const SizedBox(width: 6),
        ],
      ])),
    ]),
  );
}
