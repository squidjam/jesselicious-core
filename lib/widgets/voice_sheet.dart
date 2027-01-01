import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../services/voice_coach.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'glass.dart';
import 'ui_kit.dart';

String _voiceSample() => '${vt.voiceRest(fit.voiceDuration(90))} ${vt.voiceNext(
      voiceCatalogName('EIeI8Vf', 'Barbell Bench Press'),
      vt.voiceLoad(8, fit.weightLabel(60)),
    )}';

void showVoiceSheet(BuildContext context) {
  final gc = context.gc;
  var status = VoiceCoach.check(fit.voiceLocale);
  final points = [
    (PhosphorIconsRegular.play, t.voicePointStart),
    (PhosphorIconsRegular.timer, t.voicePointRest),
    (PhosphorIconsRegular.hourglassMedium, t.voicePointCount),
    (PhosphorIconsRegular.speakerHigh, t.voicePointPhone),
  ];
  showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, refreshSheet) => Container(
        padding: sheetPad(sheet),
        decoration: sheetDecoration(gc),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: 20),
          Text(t.voiceSheetTitle, textAlign: TextAlign.center, style: AppTheme.f(19, color: gc.text)),
          const SizedBox(height: 22),
          const _VoiceEnabledControl(),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(fit.voiceLang),
            initialValue: fit.voiceLang ?? '',
            decoration: InputDecoration(labelText: t.languageLabel),
            items: [
              DropdownMenuItem(value: '', child: Text('${t.languageLabel}: ${languageNameOf(fit.language)}')),
              for (final code in appLanguages)
                DropdownMenuItem(value: code, child: Text(languageNameOf(code))),
            ],
            onChanged: (code) {
              fit.setVoiceLang(code);
              refreshSheet(() => status = VoiceCoach.check(fit.voiceLocale));
            },
          ),
          const SizedBox(height: 12),
          for (final (icon, text) in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 16, color: gc.teal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(text,
                        style: AppTheme.f(12.5, weight: FontWeight.w500, color: gc.textSecondary, height: 1.4)),
                  ),
                ],
              ),
            ),
          FutureBuilder<String>(
            future: status,
            builder: (_, snap) {
              final s = snap.data;
              if (s == null || s == 'ok') return const SizedBox(height: 12);
              return Padding(
                padding: const EdgeInsets.fromLTRB(0, 6, 0, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(PhosphorIconsRegular.warningCircle, size: 16, color: gc.warn),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(s == 'noLang' ? t.voiceNoLang : t.voiceNoEngine,
                          style: AppTheme.f(12.5, weight: FontWeight.w600, color: gc.text, height: 1.4)),
                    ),
                  ],
                ),
              );
            },
          ),
          const _VoiceVolumeControl(),
          const SizedBox(height: 12),
          Center(
            child: Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
              const _TryButton(),
              GhostButton(
                label: t.voiceOpenSettings,
                icon: PhosphorIconsRegular.gear,
                onTap: VoiceCoach.openSettings,
              ),
            ]),
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: t.done, onTap: () => Navigator.of(sheet).pop()),
        ],
        ),
      ),
    ),
  );
}

class _VoiceEnabledControl extends StatefulWidget {
  const _VoiceEnabledControl();

  @override
  State<_VoiceEnabledControl> createState() => _VoiceEnabledControlState();
}

class _VoiceEnabledControlState extends State<_VoiceEnabledControl> {
  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        fit.toggleVoiceCoach();
        setState(() {});
      },
      child: Row(
        children: [
          Icon(PhosphorIconsRegular.waveform, size: 17, color: gc.teal),
          const SizedBox(width: 10),
          Expanded(
            child: Text(t.voiceSetting,
                style: AppTheme.f(13, weight: FontWeight.w600, color: gc.text)),
          ),
          TinySwitch(on: fit.voiceCoach),
        ],
      ),
    );
  }
}

class _VoiceVolumeControl extends StatefulWidget {
  const _VoiceVolumeControl();

  @override
  State<_VoiceVolumeControl> createState() => _VoiceVolumeControlState();
}

class _VoiceVolumeControlState extends State<_VoiceVolumeControl> {
  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final percent = (fit.voiceVolume * 100).round();
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: gc.bgRaised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: gc.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(PhosphorIconsRegular.speakerHigh, size: 16, color: gc.teal),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t.volume,
                    style: AppTheme.f(11, weight: FontWeight.w700, color: gc.textSecondary)),
              ),
              Text('$percent%',
                  style: AppTheme.f(12, weight: FontWeight.w700, color: gc.text)),
            ],
          ),
          Row(
            children: [
              Icon(PhosphorIconsRegular.speakerLow,
                  size: 15, color: gc.textTertiary),
              Expanded(
                child: Semantics(
                  label: t.voiceSheetTitle,
                  value: '$percent%',
                  slider: true,
                  child: Slider.adaptive(
                    value: fit.voiceVolume,
                    min: 0.1,
                    max: 1,
                    divisions: 9,
                    activeColor: gc.teal,
                    onChanged: (value) {
                      fit.setVoiceVolume(value);
                      setState(() {});
                    },
                  ),
                ),
              ),
              Icon(PhosphorIconsRegular.speakerHigh,
                  size: 15, color: gc.textTertiary),
            ],
          ),
        ],
      ),
    );
  }
}

class _TryButton extends StatefulWidget {
  const _TryButton();

  @override
  State<_TryButton> createState() => _TryButtonState();
}

class _TryButtonState extends State<_TryButton> {
  bool _playing = false;

  Future<void> _tap() async {
    if (_playing) {
      setState(() => _playing = false);
      await VoiceCoach.stop();
      return;
    }
    setState(() => _playing = true);
    await VoiceCoach.sayAndWait(_voiceSample(), fit.voiceLocale);
    if (mounted) setState(() => _playing = false);
  }

  @override
  void dispose() {
    if (_playing) VoiceCoach.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GhostButton(
        label: t.voiceTry,
        icon: _playing ? PhosphorIconsRegular.pause : PhosphorIconsRegular.play,
        onTap: _tap,
      );
}
