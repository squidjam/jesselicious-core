import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../services/byok_ai_service.dart';
import '../services/byok_ai_transport.dart';
import '../services/byok_ai_types.dart';
import '../services/byok_routine_request.dart';
import '../services/plan_share.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_notch.dart';
import '../widgets/ui_kit.dart';
import '../widgets/byok_ai_scope.dart';
import '../widgets/byok_request_preview_sheet.dart';
import 'plan_import_sheet.dart';
import '../services/file_share.dart';

class AiPlanScreen extends StatefulWidget {
  const AiPlanScreen({super.key});

  @override
  State<AiPlanScreen> createState() => _AiPlanScreenState();
}

class _AiPlanScreenState extends State<AiPlanScreen> {
  final TextEditingController _answer = TextEditingController();
  final TextEditingController _goal = TextEditingController();
  final TextEditingController _sessionLength = TextEditingController();
  final TextEditingController _constraints = TextEditingController();
  List<String> _missed = const [];
  int _added = 0;
  int _routines = 0;
  int _notesAdded = 0;
  bool _unreadable = false;
  bool _format = false;
  bool _useCopyPaste = false;
  bool _directHasResponse = false;
  bool _directBusy = false;
  String? _directFailure;
  ByokCancellationToken? _activeCancellation;

  @override
  void dispose() {
    _activeCancellation?.cancel();
    _answer.dispose();
    _goal.dispose();
    _sessionLength.dispose();
    _constraints.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = ByokAiScope.maybeOf(context);
    if (fit.byokAiState.enabled && service != null && !_useCopyPaste) {
      return _buildDirect(context, service);
    }
    final gc = context.gc;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        clipBehavior: Clip.none,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (fit.byokAiState.enabled && service != null && _useCopyPaste) ...[
              TextButton(
                key: const ValueKey('byok-routine-use-gemini'),
                onPressed: () => setState(() => _useCopyPaste = false),
                child: Text(
                  byokProviderText(
                    t.byokRoutineUseGemini,
                    fit.byokAiState.config?.providerId.displayName ?? AiProviderId.gemini.displayName,
                  ),
                ),
              ),
            ],
            ScreenHeader(title: t.aiRoutine, onBack: fit.backFromAiPlan, titleSize: 22),
            const SizedBox(height: 20),
            SoftCard(
              radius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(PhosphorIconsRegular.shieldCheck, size: 18, color: gc.lavender),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t.fullyOffline.toUpperCase(),
                          style: AppTheme.f(
                            12,
                            weight: FontWeight.w700,
                            color: gc.lavender,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    t.aiIntro,
                    style: AppTheme.f(13, weight: FontWeight.w500, color: gc.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 18),
                  for (var i = 0; i < _steps.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _step(gc, i + 1, _steps[i]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: t.copyForAi, onTap: _copy),
            const SizedBox(height: 10),
            GhostButton(label: t.shareAsFile, icon: PhosphorIconsRegular.shareNetwork, onTap: _export),
            const SizedBox(height: 24),
            TextField(
              controller: _answer,
              minLines: 8,
              maxLines: 16,
              keyboardType: TextInputType.multiline,
              onChanged: (_) => setState(() {}),
              style: AppTheme.f(12.5, weight: FontWeight.w500, color: gc.text, height: 1.35),
              cursorColor: gc.teal,
              decoration: InputDecoration(
                hintText: t.aiPasteHint,
                hintStyle: AppTheme.f(14, weight: FontWeight.w500, color: gc.textTertiary),
                filled: true,
                fillColor: gc.bgRaised,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _chip(gc, PhosphorIconsRegular.clipboardText, t.pasteAction, _paste),
                const SizedBox(width: 8),
                _chip(gc, PhosphorIconsRegular.fileArrowUp, t.chooseFile, _file),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _format = !_format),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: Text(
                        t.showFormat,
                        textAlign: TextAlign.end,
                        style: AppTheme.f(12.5, weight: FontWeight.w600, color: gc.teal),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_format) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: gc.bgRaised, borderRadius: BorderRadius.circular(16)),
                child: SelectableText(
                  FitState.planTemplate,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    color: gc.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            PrimaryButton(
              label: t.importAction,
              bg: _answer.text.trim().isEmpty ? gc.bgRaised2 : gc.magenta,
              fg: _answer.text.trim().isEmpty ? gc.textTertiary : gc.onMagenta,
              onTap: _import,
            ),
            if (_unreadable || _added > 0 || _notesAdded > 0 || _missed.isNotEmpty) ...[
              const SizedBox(height: 18),
              _result(gc),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDirect(BuildContext context, ByokAiService service) {
    final gc = context.gc;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        clipBehavior: Clip.none,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(title: t.aiRoutine, onBack: fit.backFromAiPlan, titleSize: 22),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('byok-routine-goal'),
              controller: _goal,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: t.byokRoutineGoal),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('byok-routine-session-length'),
              controller: _sessionLength,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: t.byokRoutineSessionLength),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('byok-routine-constraints'),
              controller: _constraints,
              minLines: 2,
              maxLines: 4,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: t.byokRoutineConstraints),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const ValueKey('byok-routine-generate'),
              onPressed: _directBusy ? null : () => _reviewAndSend(service),
              child: Text(t.byokRoutineReviewRequest),
            ),
            if (_directBusy) ...[
              const SizedBox(height: 8),
              Text(
                byokProviderText(
                  t.byokRoutineSending,
                  fit.byokAiState.config?.providerId.displayName ?? AiProviderId.gemini.displayName,
                ),
                textAlign: TextAlign.center,
              ),
              TextButton(onPressed: _activeCancellation?.cancel, child: Text(t.cancel)),
            ],
            if (_directFailure case final failure?) ...[
              const SizedBox(height: 12),
              Text(
                failure,
                key: const ValueKey('byok-routine-failure'),
                style: AppTheme.f(13, weight: FontWeight.w600, color: gc.danger),
              ),
            ],
            if (_directHasResponse) ...[
              const SizedBox(height: 16),
              Text(
                t.byokRoutineResponse,
                style: AppTheme.f(13, weight: FontWeight.w700, color: gc.textSecondary),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('byok-routine-answer'),
                controller: _answer,
                minLines: 8,
                maxLines: 16,
                keyboardType: TextInputType.multiline,
                onChanged: (_) => setState(() {}),
                style: AppTheme.f(12.5, weight: FontWeight.w500, color: gc.text, height: 1.35),
                decoration: InputDecoration(
                  hintText: t.aiPasteHint,
                  filled: true,
                  fillColor: gc.bgRaised,
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: t.importAction,
                bg: _answer.text.trim().isEmpty ? gc.bgRaised2 : gc.magenta,
                fg: _answer.text.trim().isEmpty ? gc.textTertiary : gc.onMagenta,
                onTap: _import,
              ),
              if (_unreadable || _added > 0 || _notesAdded > 0 || _missed.isNotEmpty) ...[
                const SizedBox(height: 18),
                _result(gc),
              ],
            ],
            const SizedBox(height: 12),
            TextButton(
              key: const ValueKey('byok-routine-copy-paste-fallback'),
              onPressed: _directBusy ? null : () => setState(() => _useCopyPaste = true),
              child: Text(t.byokRoutineUseCopyPaste),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reviewAndSend(ByokAiService service) async {
    final goal = _goal.text.trim();
    final sessionLength = int.tryParse(_sessionLength.text.trim());
    if (goal.isEmpty || sessionLength == null || sessionLength < 1 || sessionLength > 240) {
      setState(() => _directFailure = t.byokRoutineNeedInputs);
      return;
    }
    final config = fit.byokAiState.config;
    if (config == null) {
      setState(() => _directFailure = t.byokRoutineSendFailed);
      return;
    }

    final request = const ByokRoutineRequestBuilder().build(
      requestId: 'routine-${DateTime.now().microsecondsSinceEpoch}',
      legacyPrompt: fit.planRequestText(),
      askFirstInstruction: t.planAskFirst,
      goal: goal,
      sessionLengthMinutes: sessionLength,
      constraints: _constraints.text,
      dataCategorySummary: t.byokRoutineDataCategories,
    );
    final ByokPreview preview;
    try {
      preview = service.createPreview(config: config, request: request);
    } on ByokPreviewException catch (error) {
      setState(
        () => _directFailure = error.kind == ByokFailureKind.requestTooLarge
            ? t.byokRoutineRequestTooLarge
            : t.byokRoutineSendFailed,
      );
      return;
    } catch (_) {
      setState(() => _directFailure = t.byokRoutineSendFailed);
      return;
    }

    final sendConfirmed = await showByokRequestPreviewSheet(context, preview: preview);
    if (!sendConfirmed || !mounted) return;

    final cancellation = ByokCancellationToken();
    setState(() {
      _directBusy = true;
      _directFailure = null;
      _activeCancellation = cancellation;
    });
    final result = await service.sendPreview(
      preview,
      enabled: fit.byokAiState.enabled,
      activeConfig: fit.byokAiState.config,
      cancellationToken: cancellation,
    );
    if (!mounted) return;
    setState(() {
      _directBusy = false;
      _activeCancellation = null;
      switch (result) {
        case ByokSuccess(:final text):
          _answer.text = text;
          _directHasResponse = true;
          _directFailure = null;
        case ByokCancelled():
          _directFailure = null;
        case ByokFailure(:final kind):
          _directFailure = kind == ByokFailureKind.requestTooLarge
              ? t.byokRoutineRequestTooLarge
              : t.byokRoutineSendFailed;
      }
    });
  }

  List<String> get _steps => [t.aiStepCopy, t.aiStepAsk, t.aiStepPaste];

  Widget _chip(GymColors gc, IconData icon, String label, VoidCallback onTap) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(color: gc.bgRaised, borderRadius: BorderRadius.circular(100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: gc.text),
          const SizedBox(width: 7),
          Text(
            label,
            style: AppTheme.f(12.5, weight: FontWeight.w600, color: gc.text),
          ),
        ],
      ),
    ),
  );

  Widget _step(GymColors gc, int n, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: gc.marigoldSoft, shape: BoxShape.circle),
          child: Text(
            '$n',
            style: AppTheme.f(12, weight: FontWeight.w700, color: gc.marigold),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppTheme.f(13, weight: FontWeight.w500, color: gc.text, height: 1.45),
          ),
        ),
      ],
    );
  }

  Widget _result(GymColors gc) {
    final good = _added > 0 || _notesAdded > 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gc.bgRaised,
        border: Border.all(color: good ? gc.lavender : gc.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _unreadable
                ? t.planFailed
                : _added > 0
                ? '${t.routinesAdded(_routines)} · ${t.exerciseCount(_added)}'
                : _notesAdded > 0
                ? '${t.routineNotesAdded} · ${t.noteCount(_notesAdded)}'
                : t.planNothing,
            style: AppTheme.f(13.5, weight: FontWeight.w600, color: good ? gc.lavender : gc.text),
          ),
          if (_missed.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              t.aiMissing(_missed.length),
              style: AppTheme.f(12, weight: FontWeight.w600, color: gc.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              _missed.join(' · '),
              style: AppTheme.f(12, weight: FontWeight.w500, color: gc.textTertiary, height: 1.4),
            ),
          ],
          if (good) ...[
            const SizedBox(height: 10),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: fit.backFromAiPlan,
              child: Text(
                t.routines,
                style: AppTheme.f(13, weight: FontWeight.w700, color: gc.teal),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: fit.planRequestText()));
    if (!mounted) return;
    showNotchToast(
      context,
      t.copiedDone,
      subtitle: t.aiStepAsk,
      icon: PhosphorIconsFill.copy,
      accent: context.gc.lavender,
    );
  }

  Future<void> _export() async {
    try {
      await shareFile(
        'jesselicious-exercises.txt',
        utf8Bytes(fit.planRequestText()),
        mime: 'text/plain',
        subject: 'Jesselicious exercises',
      );
    } catch (_) {}
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.trim().isEmpty || !mounted) return;
    setState(() => _answer.text = text);
  }

  Future<void> _file() async {
    final text = await pickTextFile();
    if (text == null || !mounted) return;
    setState(() => _answer.text = text);
  }

  void _import() {
    final raw = _answer.text;
    if (raw.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    final plans = parsePlan(raw);
    if (plans.isEmpty) {
      setState(() {
        _unreadable = true;
        _added = 0;
        _routines = 0;
        _notesAdded = 0;
        _missed = const [];
      });
      return;
    }
    final outcome = fit.applyPlan(plans, schedule: fit.weeklyPlan.isEmpty);
    setState(() {
      _unreadable = false;
      _added = outcome.added;
      _routines = outcome.routines;
      _notesAdded = outcome.notesAdded;
      _missed = outcome.missed;
    });
  }
}
