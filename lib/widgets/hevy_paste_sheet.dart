import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../services/workout_import.dart';
import '../theme/app_colors.dart';
import 'glass.dart';
import 'ui_kit.dart';

Future<ImportResult?> showHevyPasteSheet(BuildContext context) => showAppSheet<ImportResult>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => const _HevyPasteSheet(),
);

class _HevyPasteSheet extends StatefulWidget {
  const _HevyPasteSheet();

  @override
  State<_HevyPasteSheet> createState() => _HevyPasteSheetState();
}

class _HevyPasteSheetState extends State<_HevyPasteSheet> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedText;
  String? _clipboardError;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    try {
      final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
      if (!mounted) return;
      if (text == null || text.trim().isEmpty) {
        setState(() => _clipboardError = t.nothingToImport);
        return;
      }
      _text.text = text;
      setState(() => _clipboardError = null);
    } on PlatformException {
      if (mounted) setState(() => _clipboardError = t.healthReadFailed);
    } on MissingPluginException {
      if (mounted) setState(() => _clipboardError = t.healthReadFailed);
    }
  }

  Future<void> _pickDate(DateTime initial, String text) async {
    final now = DateTime.now();
    final first = DateTime(1900);
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now)
          ? now
          : initial.isBefore(first)
          ? first
          : initial,
      firstDate: first,
      lastDate: now,
    );
    if (!mounted || date == null) return;
    setState(() {
      _selectedDate = date;
      _selectedText = text;
    });
  }

  void _submit(ParsedSession parsed, DateTime date) {
    if (!(_form.currentState?.validate() ?? false)) return;
    final session = ParsedSession(
      date,
      parsed.durationSec,
      name: parsed.name,
      hrAvg: parsed.hrAvg,
      hrMax: parsed.hrMax,
      route: parsed.route,
      atEnd: parsed.atEnd,
    )..exercises.addAll(parsed.exercises);
    Navigator.of(context).pop(ImportResult(ImportFormat.hevy, [session]));
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: sheetPad(context),
    decoration: sheetDecoration(context.gc),
    child: Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: SingleChildScrollView(
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _text,
          builder: (context, value, _) {
            final parsed = parseHevyText(value.text);
            final selected = _selectedText == value.text ? _selectedDate : null;
            final date = parsed == null
                ? null
                : selected == null
                ? parsed.date
                : DateTime(selected.year, selected.month, selected.day, parsed.date.hour, parsed.date.minute);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SheetHandle(),
                const Text('Hevy'),
                TextFormField(
                  controller: _text,
                  minLines: 4,
                  maxLines: 8,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(labelText: t.pasteAction, errorText: _clipboardError),
                  onChanged: (_) {
                    if (_clipboardError != null) setState(() => _clipboardError = null);
                  },
                  validator: (value) => parseHevyText(value ?? '', fallbackDate: DateTime(2000)) == null
                      ? t.nothingToImport
                      : null,
                ),
                TextButton(onPressed: () => unawaited(_paste()), child: Text(t.pasteAction)),
                if (parsed != null && date != null) ...[
                  Text((parsed.name?.isNotEmpty ?? false) ? parsed.name! : 'Hevy'),
                  Text(
                    '${t.exerciseCount(parsed.exercises.length)} · '
                    '${t.setCount(parsed.exercises.fold<int>(0, (n, e) => n + e.sets.length))}',
                  ),
                  Text(parsed.exercises.map((exercise) => exercise.name).join(' · ')),
                  TextButton(
                    onPressed: () => unawaited(_pickDate(date, value.text)),
                    child: Text(t.fullDate(date)),
                  ),
                  FilledButton(onPressed: () => _submit(parsed, date), child: Text(t.import)),
                ],
              ],
            );
          },
        ),
      ),
    ),
  );
}
