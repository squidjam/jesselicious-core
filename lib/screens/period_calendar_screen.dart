import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../models/period.dart';
import '../services/period_insights.dart';
import '../services/period_product_timer.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/check_in.dart';
import '../widgets/period_insights_card.dart';
import '../widgets/period_product_fullness.dart';
import '../widgets/period_product_timer_card.dart';
import '../widgets/ui_kit.dart';

class PeriodScreen extends StatefulWidget {
  const PeriodScreen({super.key});

  @override
  State<PeriodScreen> createState() => _PeriodScreenState();
}

class _PeriodScreenState extends State<PeriodScreen> {
  DateTime _selectedDate = _dateOnly(DateTime.now());
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);
  PeriodFlow? _flow;
  int? _estimatedBleedingMl;
  PeriodClotLevel? _clotLevel;
  int? _painLevel;
  int? _energy;
  int? _sleep;
  int? _trainingReadiness;
  final Set<String> _symptoms = {};
  PeriodCervicalMucus? _cervicalMucus;
  PeriodProduct? _product;
  String? _selectedProductProfileId;
  List<PeriodProductEvent> _productEvents = [];
  List<PeriodMethodObservation> _productObservations = [];
  bool _recordProductFullness = false;
  double _productFullnessPercent = 0;
  final _notesController = TextEditingController();

  static const _symptomOptions = [
    'cramps',
    'bloating',
    'headache',
    'fatigue',
    'lowMood',
    'nausea',
    'backPain',
    'breastTenderness',
    'diarrhea',
    'cravings',
    'insomnia',
    'dizziness',
  ];

  @override
  void initState() {
    super.initState();
    _loadDay(_selectedDate);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _loadDay(DateTime date) {
    final log = fit.localPeriodDayLog(date);
    _flow = log?.flow;
    _estimatedBleedingMl = log?.estimatedBleedingMl;
    _clotLevel = log?.clotLevel;
    _painLevel = log?.painLevel;
    _energy = log?.energy;
    _sleep = log?.sleep;
    _trainingReadiness = log?.trainingReadiness;
    _symptoms
      ..clear()
      ..addAll(log?.symptoms ?? const []);
    _cervicalMucus = log?.cervicalMucus;
    _product = log?.product;
    _productEvents = [...?log?.productEvents];
    _productObservations = [...?log?.productObservations];
    String? profileId;
    for (final event in _productEvents.reversed) {
      if (event.profileId != null) {
        profileId = event.profileId;
        break;
      }
    }
    _selectedProductProfileId =
        fit.periodProductProfiles.any((profile) => profile.id == profileId && profile.product == _product)
        ? profileId
        : null;
    _recordProductFullness = false;
    _productFullnessPercent = 0;
    _notesController.text = log?.notes ?? '';
  }

  void _selectDay(DateTime date) {
    final day = _dateOnly(date);
    setState(() {
      _selectedDate = day;
      if (day.year != _visibleMonth.year || day.month != _visibleMonth.month) {
        _visibleMonth = DateTime(day.year, day.month);
      }
      _loadDay(day);
    });
  }

  void _changeMonth(int delta) {
    final month = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    setState(() {
      _visibleMonth = month;
      if (_selectedDate.year != month.year || _selectedDate.month != month.month) {
        _selectedDate = DateTime(month.year, month.month, 1);
        _loadDay(_selectedDate);
      }
    });
  }

  void _saveDay() {
    fit.savePeriodDayLog(
      PeriodDayLog(
        id: 'local-period-day-${_dayKey(_selectedDate)}',
        date: _selectedDate,
        flow: _flow,
        estimatedBleedingMl: _estimatedBleedingMl,
        clotLevel: _clotLevel,
        painLevel: _painLevel,
        energy: _energy,
        sleep: _sleep,
        trainingReadiness: _trainingReadiness,
        symptoms: _symptoms.toList()..sort(),
        cervicalMucus: _cervicalMucus,
        product: _product,
        productEvents: [..._productEvents]..sort((a, b) => a.at.compareTo(b.at)),
        productObservations: [..._productObservations],
        notes: _notesController.text.trim(),
      ),
    );
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.periodDaySaved)));
  }

  void _deleteDayLog() {
    final log = fit.localPeriodDayLog(_selectedDate);
    if (log == null) return;
    fit.removePeriodDayLog(log.id);
    setState(() => _loadDay(_selectedDate));
  }

  Future<void> _addProductEvent(PeriodProductAction action) async {
    final product = _product;
    if (product == null) return;
    PeriodProductProfile? profile;
    for (final candidate in fit.periodProductProfiles) {
      if (candidate.id == _selectedProductProfileId && candidate.product == product) {
        profile = candidate;
        break;
      }
    }
    final now = DateTime.now();
    var at = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, now.hour, now.minute);
    if (_selectedDate.isBefore(_dateOnly(now))) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(now),
        initialEntryMode: TimePickerEntryMode.input,
        helpText: t.periodProductEventTime,
      );
      if (time == null || !mounted) return;
      at = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, time.hour, time.minute);
    }
    setState(() {
      _productEvents = [
        ..._productEvents,
        PeriodProductEvent(
          id: '${at.microsecondsSinceEpoch}-${_productEvents.length}',
          at: at,
          product: product,
          action: action,
          profileId: profile?.id,
          profileName: profile?.name,
          capacityMl: profile?.capacityMl,
          absorbency: profile?.absorbency,
          fullnessPercent: _recordProductFullness ? _productFullnessPercent.round() : null,
        ),
      ];
      if (action == PeriodProductAction.stopped) {
        _product = null;
        _selectedProductProfileId = null;
      }
      _recordProductFullness = false;
      _productFullnessPercent = 0;
    });
  }

  Future<void> _editProductEvent(PeriodProductEvent event) async {
    final edited = await showDialog<PeriodProductEvent>(
      context: context,
      builder: (_) => _PeriodProductEventDialog(event: event),
    );
    if (!mounted || edited == null) return;
    setState(() {
      _productEvents = [
        for (final item in _productEvents)
          if (item.id == edited.id) edited else item,
      ];
    });
  }

  PeriodProductProfile? get _selectedProductProfile {
    for (final profile in fit.periodProductProfiles) {
      if (profile.id == _selectedProductProfileId && profile.product == _product) return profile;
    }
    return null;
  }

  Future<void> _showProductProfileDialog({PeriodProductProfile? existing}) async {
    final result = await showDialog<PeriodProductProfile>(
      context: context,
      builder: (_) => _PeriodProductProfileDialog(existing: existing, initialProduct: _product),
    );
    if (!mounted || result == null) return;
    fit.savePeriodProductProfile(result);
    setState(() {
      _product = result.product;
      _selectedProductProfileId = result.id;
    });
  }

  Future<void> _removeSelectedProductProfile() async {
    final profile = _selectedProductProfile;
    if (profile == null) return;
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.periodProductDeleteProfile),
        content: Text(t.periodProductDeleteProfileBody(profile.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.periodProductCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.deleteEntry)),
        ],
      ),
    );
    if (remove != true || !mounted) return;
    fit.removePeriodProductProfile(profile.id);
    setState(() => _selectedProductProfileId = null);
  }

  PeriodEntry? get _entryForSelectedDate {
    for (final entry in fit.periodEntries.reversed) {
      final start = _dateOnly(entry.startDate);
      final end = _dateOnly(entry.endDate ?? DateTime.now());
      if (!_selectedDate.isBefore(start) && !_selectedDate.isAfter(end)) return entry;
    }
    return null;
  }

  PeriodEntry? get _ongoingEntry {
    for (final entry in fit.periodEntries.reversed) {
      if (entry.endDate == null && !_dateOnly(entry.startDate).isAfter(_selectedDate)) return entry;
    }
    return null;
  }

  void _markPeriodStart() {
    final date = _selectedDate;
    final today = _dateOnly(DateTime.now());
    final hasOngoingEntry = fit.periodEntries.any((entry) => entry.endDate == null);
    if (!date.isAfter(today) && !fit.isPeriodDay(date) && !hasOngoingEntry) {
      fit.addPeriodEntry(startDate: date, cycleLength: fit.avgCycleLength ?? 28);
    }
    setState(() {});
  }

  void _markPeriodEnd() {
    final entry = _ongoingEntry;
    if (entry == null || _selectedDate.isBefore(_dateOnly(entry.startDate))) return;
    fit.updatePeriodEntry(
      PeriodEntry(
        id: entry.id,
        startDate: entry.startDate,
        endDate: _selectedDate,
        cycleLength: entry.cycleLength,
        notes: entry.notes,
        symptoms: entry.symptoms,
      ),
    );
    setState(() {});
  }

  Future<void> _editCycleDetails(PeriodEntry entry) async {
    final notes = TextEditingController(text: entry.notes);
    final symptoms = {...entry.symptoms};
    var cycleLength = entry.cycleLength ?? fit.avgCycleLength ?? 28;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.gc.bgRaised,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  t.periodCycleDetails,
                  style: AppTheme.f(19, weight: FontWeight.w700, color: context.gc.text),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notes,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: t.periodCycleNotes, filled: true),
                ),
                const SizedBox(height: 12),
                Text(
                  t.periodCycleLength,
                  style: AppTheme.f(13, weight: FontWeight.w600, color: context.gc.textSecondary),
                ),
                StepperControl(
                  value: t.periodDays(cycleLength),
                  minWidth: 92,
                  onDec: () => setSheetState(() => cycleLength = (cycleLength - 1).clamp(15, 60)),
                  onInc: () => setSheetState(() => cycleLength = (cycleLength + 1).clamp(15, 60)),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final id in _symptomOptions)
                      FilterChip(
                        label: Text(_symptomLabel(id)),
                        selected: symptoms.contains(id),
                        onSelected: (selected) => setSheetState(() {
                          if (selected) {
                            symptoms.add(id);
                          } else {
                            symptoms.remove(id);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                PrimaryButton(label: t.save, onTap: () => Navigator.pop(sheetContext, true)),
              ],
            ),
          ),
        ),
      ),
    );
    final editedNotes = notes.text.trim();
    notes.dispose();
    if (saved != true) return;
    fit.updatePeriodEntry(
      PeriodEntry(
        id: entry.id,
        startDate: entry.startDate,
        endDate: entry.endDate,
        cycleLength: cycleLength,
        notes: editedNotes,
        symptoms: symptoms.toList()..sort(),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _showPhaseGuide() => showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.gc.bgRaised,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.periodPhasesTitle,
              style: AppTheme.f(20, weight: FontWeight.w700, color: context.gc.text),
            ),
            const SizedBox(height: 8),
            Text(t.periodPhasesIntro, style: AppTheme.f(13, color: context.gc.textSecondary, height: 1.4)),
            const SizedBox(height: 16),
            for (final phase in PeriodPhase.values) ...[
              Text(
                _phaseLabel(phase),
                style: AppTheme.f(14, weight: FontWeight.w700, color: context.gc.text),
              ),
              const SizedBox(height: 4),
              Text(
                _phaseDescription(phase),
                style: AppTheme.f(12.5, color: context.gc.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 12),
            ],
            Text(t.periodPhaseCaveat, style: AppTheme.f(12, color: context.gc.textTertiary, height: 1.4)),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final estimatedPeriod = fit.projectedPeriod;
    final cycleTimeline = _cycleTimeline(gc, estimatedPeriod);
    final fertileWindow = fit.estimatedFertileWindow;
    final phase = fit.phaseOn(_selectedDate);
    final selectedLog = fit.localPeriodDayLog(_selectedDate);
    final importedLogs = fit
        .periodDayLogsFor(_selectedDate)
        .where((entry) => entry.source == PeriodDayLogSource.healthConnect)
        .toList();
    final today = _dateOnly(DateTime.now());
    final productTimer = PeriodProductTimer.estimate(
      logs: fit.periodDayLogs,
      now: DateTime.now(),
      fallbackIntervalMinutes: fit.periodProductFallbackIntervalMinutes,
    );
    final insights = PeriodInsights.calculate(
      logs: fit.periodDayLogs,
      sessions: fit.sessions,
      phaseOn: fit.phaseOn,
    );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
        children: [
          ScreenHeader(title: t.periodLogTitle, onBack: () => fit.handleBack(), titleSize: 22),
          const SizedBox(height: 6),
          Text(t.periodCalendarIntro, style: AppTheme.f(12.5, color: gc.textSecondary, height: 1.4)),
          const SizedBox(height: 12),
          Semantics(
            button: true,
            label: t.periodInsightsTitle,
            child: Pressable(
              key: const ValueKey('period-open-health-insights'),
              onTap: () => fit.pushRoute('health'),
              child: ExcludeSemantics(
                child: SoftCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Icon(PhosphorIconsRegular.chartLineUp, color: gc.teal, size: 20),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.periodInsightsTitle,
                              style: AppTheme.f(13.5, weight: FontWeight.w700, color: gc.text),
                            ),
                            const SizedBox(height: 2),
                            Text(t.healthDashboardHint, style: AppTheme.f(11.5, color: gc.textSecondary)),
                          ],
                        ),
                      ),
                      Icon(PhosphorIconsBold.caretRight, color: gc.textTertiary, size: 13),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _calendar(gc, estimatedPeriod, fertileWindow),
          const SizedBox(height: 10),
          _calendarLegend(gc, estimatedPeriod, fertileWindow),
          if (cycleTimeline != null) ...[const SizedBox(height: 14), cycleTimeline],
          const SizedBox(height: 18),
          _dayEditor(gc, selectedLog, importedLogs),
          const SizedBox(height: 18),
          _cycleActions(gc, today),
          const SizedBox(height: 18),
          if (fit.periodForecastEnabled) ...[
            _forecastTile(
              gc,
              title: t.periodShowPeriodForecast,
              enabled: true,
              onChanged: fit.setPeriodForecastEnabled,
              content: estimatedPeriod == null
                  ? t.periodForecastNeedsHistory
                  : '${t.periodNextExpected}: ${MaterialLocalizations.of(context).formatMediumDate(estimatedPeriod.start)}–${MaterialLocalizations.of(context).formatMediumDate(estimatedPeriod.end)} · ${t.periodDays(_calendarDaysBetween(estimatedPeriod.start, estimatedPeriod.end) + 1)}',
            ),
            const SizedBox(height: 8),
          ] else
            _forecastTile(
              gc,
              title: t.periodShowPeriodForecast,
              enabled: false,
              onChanged: fit.setPeriodForecastEnabled,
            ),
          if (fit.fertilityForecastEnabled) ...[
            _forecastTile(
              gc,
              title: t.periodShowFertilityForecast,
              enabled: true,
              onChanged: fit.setFertilityForecastEnabled,
              content: fertileWindow == null
                  ? t.periodForecastNeedsHistory
                  : '${MaterialLocalizations.of(context).formatMediumDate(fertileWindow.start)}–${MaterialLocalizations.of(context).formatMediumDate(fertileWindow.end)}',
            ),
            const SizedBox(height: 8),
          ] else
            _forecastTile(
              gc,
              title: t.periodShowFertilityForecast,
              enabled: false,
              onChanged: fit.setFertilityForecastEnabled,
            ),
          if (fit.periodForecastEnabled || fit.fertilityForecastEnabled) ...[
            Text(t.periodEstimateDisclaimer, style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.35)),
            const SizedBox(height: 14),
          ],
          if (phase != null) ...[
            SoftCard(
              radius: 18,
              child: Row(
                children: [
                  Icon(PhosphorIconsFill.drop, color: gc.lavender, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.periodEstimatedPhase, style: AppTheme.f(11.5, color: gc.textSecondary)),
                        Text(
                          _phaseLabel(phase),
                          style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text),
                        ),
                      ],
                    ),
                  ),
                  TextButton(onPressed: _showPhaseGuide, child: Text(t.periodLearnPhases)),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          PeriodProductTimerCard(
            estimate: productTimer,
            remindersEnabled: fit.periodProductRemindersEnabled,
            leadMinutes: fit.periodProductReminderLeadMinutes,
            fallbackIntervalMinutes: fit.periodProductFallbackIntervalMinutes,
            onRemindersChanged: (enabled) => setState(() => fit.setPeriodProductRemindersEnabled(enabled)),
            onLeadMinutesChanged: (minutes) =>
                setState(() => fit.setPeriodProductReminderLeadMinutes(minutes)),
            onFallbackIntervalChanged: (minutes) =>
                setState(() => fit.setPeriodProductFallbackIntervalMinutes(minutes)),
          ),
          const SizedBox(height: 18),
          PeriodInsightsCard(insights: insights),
          if (_entryForSelectedDate case final entry?) ...[
            const SizedBox(height: 14),
            _cycleEntryCard(gc, entry),
          ],
        ],
      ),
    );
  }

  Widget? _cycleTimeline(GymColors gc, ({DateTime start, DateTime end})? projection) {
    final entries = [...fit.periodEntries]..sort((a, b) => a.startDate.compareTo(b.startDate));
    var cycleIndex = -1;
    for (var index = 0; index < entries.length; index++) {
      if (!_dateOnly(entries[index].startDate).isAfter(_selectedDate)) cycleIndex = index;
    }
    if (cycleIndex < 0) return null;

    final cycle = entries[cycleIndex];
    final cycleStart = _dateOnly(cycle.startDate);
    final nextCycleStart = cycleIndex + 1 < entries.length
        ? _dateOnly(entries[cycleIndex + 1].startDate)
        : null;
    final projectedCycle = fit.periodForecastEnabled && cycleIndex == entries.length - 1 ? projection : null;
    final localLogs = fit.periodDayLogs.where((log) {
      final date = _dateOnly(log.date);
      return log.source == PeriodDayLogSource.local &&
          !date.isBefore(cycleStart) &&
          (nextCycleStart == null || date.isBefore(nextCycleStart));
    });
    final logsByDate = <DateTime, List<PeriodDayLog>>{};
    final eventsByDate = <DateTime, List<PeriodProductEvent>>{};
    for (final log in localLogs) {
      logsByDate.putIfAbsent(_dateOnly(log.date), () => []).add(log);
      for (final event in log.productEvents) {
        final date = _dateOnly(event.at);
        if (date.isBefore(cycleStart) || (nextCycleStart != null && !date.isBefore(nextCycleStart))) continue;
        eventsByDate.putIfAbsent(date, () => []).add(event);
      }
    }
    for (final events in eventsByDate.values) {
      events.sort((a, b) => a.at.compareTo(b.at));
    }

    var cycleEnd = nextCycleStart == null ? _dateOnly(DateTime.now()) : _addCalendarDays(nextCycleStart, -1);
    if (nextCycleStart == null) {
      if (_selectedDate.isAfter(cycleEnd)) cycleEnd = _selectedDate;
      for (final date in [...logsByDate.keys, ...eventsByDate.keys]) {
        if (date.isAfter(cycleEnd)) cycleEnd = date;
      }
      if (projectedCycle != null && projectedCycle.end.isAfter(cycleEnd)) {
        cycleEnd = _dateOnly(projectedCycle.end);
      }
    }
    if (cycleEnd.isBefore(cycleStart)) cycleEnd = cycleStart;

    const visibleDaysLimit = 60;
    var visibleStart = cycleStart;
    if (_calendarDaysBetween(cycleStart, cycleEnd) >= visibleDaysLimit) {
      visibleStart = _addCalendarDays(_selectedDate, -29);
      if (visibleStart.isBefore(cycleStart)) visibleStart = cycleStart;
      final latestStart = _addCalendarDays(cycleEnd, -(visibleDaysLimit - 1));
      if (visibleStart.isAfter(latestStart)) visibleStart = latestStart;
    }
    final visibleEndLimit = _addCalendarDays(visibleStart, visibleDaysLimit - 1);
    final visibleEnd = cycleEnd.isBefore(visibleEndLimit) ? cycleEnd : visibleEndLimit;
    final visibleDates = [
      for (var date = visibleStart; !date.isAfter(visibleEnd); date = _addCalendarDays(date, 1)) date,
    ];
    final timelineDates = <DateTime>{};
    void addTimelineDate(DateTime value) {
      final date = _dateOnly(value);
      if (!date.isBefore(visibleStart) && !date.isAfter(visibleEnd)) timelineDates.add(date);
    }

    addTimelineDate(_selectedDate);
    for (final date in logsByDate.keys) {
      addTimelineDate(date);
    }
    for (final date in eventsByDate.keys) {
      addTimelineDate(date);
    }
    final actualPeriodEnd = _dateOnly(cycle.endDate ?? DateTime.now());
    for (var date = visibleStart; !date.isAfter(visibleEnd); date = _addCalendarDays(date, 1)) {
      if (fit.isPeriodDay(date) && !date.isBefore(cycleStart) && !date.isAfter(actualPeriodEnd)) {
        addTimelineDate(date);
      }
    }
    if (projectedCycle != null) {
      for (var date = visibleStart; !date.isAfter(visibleEnd); date = _addCalendarDays(date, 1)) {
        if (_inRange(date, projectedCycle)) addTimelineDate(date);
      }
    }

    final orderedTimelineDates = timelineDates.toList()..sort();
    final projectedLabel = projectedCycle == null
        ? null
        : '${MaterialLocalizations.of(context).formatMediumDate(projectedCycle.start)}–${MaterialLocalizations.of(context).formatMediumDate(projectedCycle.end)}';

    return SoftCard(
      key: const ValueKey('period-cycle-timeline'),
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline, size: 18, color: gc.lavender),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t.periodLogTitle,
                  style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${MaterialLocalizations.of(context).formatMediumDate(cycleStart)}–${MaterialLocalizations.of(context).formatMediumDate(cycleEnd)}',
            style: AppTheme.f(11.5, color: gc.textSecondary),
          ),
          if (projectedLabel != null) ...[
            const SizedBox(height: 3),
            Text(
              '${t.periodLegendProjected}: $projectedLabel',
              style: AppTheme.f(11, color: gc.textTertiary),
            ),
          ],
          const SizedBox(height: 12),
          SingleChildScrollView(
            key: const ValueKey('period-cycle-day-strip'),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final date in visibleDates)
                  _cycleDayChip(
                    gc,
                    date,
                    cycleStart,
                    projectedCycle,
                    hasLog: logsByDate.containsKey(date) || eventsByDate.containsKey(date),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 7,
            children: [
              _cycleLegend(gc, gc.lavender, t.periodLegendLogged),
              if (projectedCycle != null) _cycleLegend(gc, gc.teal, t.periodLegendProjected, hollow: true),
              _cycleLegend(gc, gc.textSecondary, t.periodLegendDetails),
            ],
          ),
          if (orderedTimelineDates.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            for (var index = 0; index < orderedTimelineDates.length; index++)
              _cycleTimelineDay(
                gc,
                orderedTimelineDates[index],
                cycleStart,
                projectedCycle,
                logsByDate[orderedTimelineDates[index]] ?? const [],
                eventsByDate[orderedTimelineDates[index]] ?? const [],
                isLast: index == orderedTimelineDates.length - 1,
              ),
          ],
        ],
      ),
    );
  }

  Widget _cycleDayChip(
    GymColors gc,
    DateTime date,
    DateTime cycleStart,
    ({DateTime start, DateTime end})? projected, {
    required bool hasLog,
  }) {
    final loggedPeriod = fit.isPeriodDay(date);
    final projectedPeriod = _inRange(date, projected);
    final selected = _sameDay(date, _selectedDate);
    final dayNumber = _calendarDaysBetween(cycleStart, date) + 1;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        key: ValueKey('period-cycle-day-${_dayKey(date)}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _selectDay(date),
        child: Container(
          width: 64,
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          decoration: BoxDecoration(
            color: loggedPeriod
                ? gc.lavender.withValues(alpha: .16)
                : projectedPeriod
                ? gc.teal.withValues(alpha: .12)
                : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? gc.lavender : gc.border),
          ),
          child: Column(
            children: [
              Text(
                '$dayNumber',
                style: AppTheme.f(12, weight: FontWeight.w700, color: gc.text),
              ),
              Text(
                MaterialLocalizations.of(context).formatShortDate(date),
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: AppTheme.f(9.5, color: gc.textSecondary),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loggedPeriod) _cycleDot(gc.lavender),
                  if (projectedPeriod) _cycleDot(gc.teal, hollow: true),
                  if (hasLog) _cycleDot(gc.lavender),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cycleTimelineDay(
    GymColors gc,
    DateTime date,
    DateTime cycleStart,
    ({DateTime start, DateTime end})? projected,
    List<PeriodDayLog> logs,
    List<PeriodProductEvent> events, {
    required bool isLast,
  }) {
    final loggedPeriod = fit.isPeriodDay(date);
    final projectedPeriod = _inRange(date, projected);
    final dayNumber = _calendarDaysBetween(cycleStart, date) + 1;
    final dateText = '${MaterialLocalizations.of(context).formatMediumDate(date)} · $dayNumber';
    final eventsOnDate = [...events]..sort((a, b) => a.at.compareTo(b.at));
    final markerColor = loggedPeriod
        ? gc.lavender
        : projectedPeriod
        ? gc.teal
        : gc.textSecondary;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 18,
            child: Column(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 5),
                  decoration: BoxDecoration(color: markerColor, shape: BoxShape.circle),
                ),
                if (!isLast) Container(width: 1, height: 22, color: gc.border),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  key: ValueKey('period-cycle-timeline-day-${_dayKey(date)}'),
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _selectDay(date),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      dateText,
                      style: AppTheme.f(12, weight: FontWeight.w700, color: gc.text),
                    ),
                  ),
                ),
                if (loggedPeriod || projectedPeriod || logs.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 10,
                    runSpacing: 5,
                    children: [
                      if (loggedPeriod) _cycleLegend(gc, gc.lavender, t.periodLegendLogged),
                      if (projectedPeriod) _cycleLegend(gc, gc.teal, t.periodLegendProjected, hollow: true),
                      if (logs.isNotEmpty) _cycleLegend(gc, gc.textSecondary, t.periodLegendDetails),
                    ],
                  ),
                ],
                for (final log in logs) _cycleDailyDetails(gc, log),
                if (eventsOnDate.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(PhosphorIconsRegular.clock, size: 14, color: gc.lavender),
                      const SizedBox(width: 6),
                      Text(
                        t.periodProduct,
                        style: AppTheme.f(11, weight: FontWeight.w700, color: gc.lavender),
                      ),
                    ],
                  ),
                  for (final event in eventsOnDate)
                    Padding(
                      key: ValueKey('period-cycle-event-${event.id}'),
                      padding: const EdgeInsets.only(left: 20, top: 5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(event.at))} · ${_productActionLabel(event.action)} · ${event.profileName?.trim().isNotEmpty == true ? event.profileName!.trim() : _productLabel(event.product)}',
                            style: AppTheme.f(11, weight: FontWeight.w600, color: gc.text),
                          ),
                          if (event.fullnessPercent != null ||
                              event.capacityMl != null ||
                              event.absorbency != null)
                            Text(
                              [
                                if (event.fullnessPercent != null)
                                  t.periodProductFullness(event.fullnessPercent!),
                                if (event.capacityMl != null) '${event.capacityMl} mL',
                                if (event.absorbency != null) _absorbencyLabel(event.absorbency!),
                              ].join(' · '),
                              style: AppTheme.f(10.5, color: gc.textSecondary),
                            ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cycleDailyDetails(GymColors gc, PeriodDayLog log) {
    final details = [
      if (log.flow != null) '${t.periodFlow}: ${_flowLabel(log.flow!)}',
      if (log.painLevel != null) '${t.periodPainLevel}: ${log.painLevel}',
      if (log.energy != null) '${t.checkInEnergy}: ${log.energy}/5',
      if (log.sleep != null) '${t.checkInSleep}: ${log.sleep}/5',
      if (log.trainingReadiness != null) '${t.periodTrainingReadiness}: ${log.trainingReadiness}/5',
      if (log.symptoms.isNotEmpty) log.symptoms.map(_symptomLabel).join(', '),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.notes_outlined, size: 15, color: gc.teal),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.periodDailyDetailsTitle,
                  style: AppTheme.f(11, weight: FontWeight.w600, color: gc.teal),
                ),
                Text(
                  details.isEmpty ? t.periodLegendDetails : details.join(' · '),
                  style: AppTheme.f(11, color: gc.textSecondary, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cycleLegend(GymColors gc, Color color, String label, {bool hollow = false}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _cycleDot(color, hollow: hollow),
      const SizedBox(width: 5),
      Text(label, style: AppTheme.f(10.5, color: gc.textSecondary)),
    ],
  );

  Widget _cycleDot(Color color, {bool hollow = false}) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      color: hollow ? null : color,
      shape: BoxShape.circle,
      border: Border.all(color: color),
    ),
  );

  Widget _calendar(
    GymColors gc,
    ({DateTime start, DateTime end})? projected,
    ({DateTime start, DateTime end})? fertile,
  ) {
    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month);
    final firstDayIndex = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final leadingDays = (firstOfMonth.weekday % 7 - firstDayIndex + 7) % 7;
    final firstCell = _addCalendarDays(firstOfMonth, -leadingDays);
    return SoftCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('period-month-previous'),
                onPressed: () => _changeMonth(-1),
                icon: const Icon(PhosphorIconsRegular.caretLeft),
                tooltip: MaterialLocalizations.of(context).previousMonthTooltip,
              ),
              Expanded(
                child: Center(
                  child: Text(
                    MaterialLocalizations.of(context).formatMonthYear(_visibleMonth),
                    style: AppTheme.f(16, weight: FontWeight.w700, color: gc.text),
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('period-month-next'),
                onPressed: () => _changeMonth(1),
                icon: const Icon(PhosphorIconsRegular.caretRight),
                tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
              ),
            ],
          ),
          Row(
            children: [
              for (var index = 0; index < 7; index++)
                Expanded(
                  child: Center(
                    child: Text(
                      MaterialLocalizations.of(context).narrowWeekdays[(firstDayIndex + index) % 7],
                      style: AppTheme.f(10, weight: FontWeight.w600, color: gc.textTertiary),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 42,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 48,
            ),
            itemBuilder: (context, index) {
              final date = _addCalendarDays(firstCell, index);
              final inMonth = date.month == _visibleMonth.month;
              final actual = fit.isPeriodDay(date);
              final predicted = fit.periodForecastEnabled && _inRange(date, projected);
              final fertileDay = fit.fertilityForecastEnabled && _inRange(date, fertile);
              final selected = _sameDay(date, _selectedDate);
              final hasLog = fit.periodDayLogsFor(date).isNotEmpty;
              final dayDescription = MaterialLocalizations.of(context).formatFullDate(date);
              final markerDescription = hasLog
                  ? '$dayDescription · ${t.periodLegendDetails}'
                  : dayDescription;
              final color = actual
                  ? gc.lavender
                  : predicted
                  ? gc.teal
                  : fertileDay
                  ? gc.warn
                  : gc.text;
              return Tooltip(
                message: markerDescription,
                child: InkWell(
                  key: ValueKey('period-day-${_dayKey(date)}'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _selectDay(date),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: actual
                          ? gc.lavender.withOpacity(.18)
                          : predicted
                          ? gc.teal.withOpacity(.12)
                          : null,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? gc.teal
                            : actual
                            ? gc.lavender
                            : gc.border,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${date.day}',
                          style: AppTheme.f(
                            12,
                            weight: selected ? FontWeight.w700 : FontWeight.w500,
                            color: inMonth ? color : gc.textTertiary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (actual) _dot(gc.lavender, filled: true),
                            if (predicted) _dot(gc.teal, filled: false),
                            if (fertileDay) _dot(gc.warn, filled: true),
                            if (hasLog) _dot(gc.textSecondary, filled: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _calendarLegend(
    GymColors gc,
    ({DateTime start, DateTime end})? projected,
    ({DateTime start, DateTime end})? fertile,
  ) => Wrap(
    spacing: 14,
    runSpacing: 8,
    children: [
      _legend(gc, gc.lavender, t.periodLegendLogged),
      if (fit.periodForecastEnabled && projected != null) _legend(gc, gc.teal, t.periodLegendProjected),
      if (fit.fertilityForecastEnabled && fertile != null) _legend(gc, gc.warn, t.periodLegendFertile),
      _legend(gc, gc.textSecondary, t.periodLegendDetails),
    ],
  );

  Widget _legend(GymColors gc, Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _dot(color, filled: true),
      const SizedBox(width: 5),
      Text(label, style: AppTheme.f(10.5, color: gc.textSecondary)),
    ],
  );

  Widget _dot(Color color, {required bool filled}) => Container(
    width: 5,
    height: 5,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: filled ? color : Colors.transparent,
      border: Border.all(color: color, width: 1),
    ),
  );

  Widget _forecastTile(
    GymColors gc, {
    required String title,
    required bool enabled,
    required ValueChanged<bool> onChanged,
    String? content,
  }) => SoftCard(
    radius: 16,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    child: Column(
      children: [
        Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              title,
              style: AppTheme.f(13, weight: FontWeight.w600, color: gc.text),
            ),
            value: enabled,
            onChanged: (value) => setState(() => onChanged(value)),
          ),
        ),
        if (content != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(content, style: AppTheme.f(12, color: gc.textSecondary, height: 1.35)),
            ),
          ),
      ],
    ),
  );

  Widget _cycleActions(GymColors gc, DateTime today) {
    final ongoing = _ongoingEntry;
    final hasPeriod = fit.isPeriodDay(_selectedDate);
    final canLogSelectedDate = !_selectedDate.isAfter(today);
    return SoftCard(
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.periodSelectedDay, style: AppTheme.f(11.5, color: gc.textSecondary)),
          const SizedBox(height: 3),
          Text(
            MaterialLocalizations.of(context).formatFullDate(_selectedDate),
            style: AppTheme.f(16, weight: FontWeight.w700, color: gc.text),
          ),
          const SizedBox(height: 12),
          if (ongoing != null)
            PrimaryButton(
              key: const ValueKey('period-end'),
              label: t.periodEndOnSelectedDay,
              onTap: canLogSelectedDate ? _markPeriodEnd : null,
            )
          else if (!hasPeriod)
            PrimaryButton(
              key: const ValueKey('period-start'),
              label: t.periodStartOnSelectedDay,
              onTap: canLogSelectedDate ? _markPeriodStart : null,
            )
          else
            Text(t.periodAlreadyRecorded, style: AppTheme.f(12, color: gc.textSecondary)),
        ],
      ),
    );
  }

  Widget _periodChoices<T extends Enum>(
    GymColors gc, {
    required String keyPrefix,
    required String label,
    required T? value,
    required List<(T, String)> options,
    required ValueChanged<T?> onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 7,
        runSpacing: 4,
        children: [
          for (final (option, optionLabel) in options)
            ChoiceChip(
              key: ValueKey('period-$keyPrefix-${option.name}'),
              label: Text(optionLabel),
              selected: value == option,
              onSelected: (selected) => onChanged(selected ? option : null),
            ),
          ChoiceChip(
            key: ValueKey('period-$keyPrefix-not-recorded'),
            label: Text(t.periodNotRecorded),
            selected: value == null,
            onSelected: (_) => onChanged(null),
          ),
        ],
      ),
    ],
  );

  Widget _dayEditor(GymColors gc, PeriodDayLog? local, List<PeriodDayLog> imported) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        t.periodDailyDetailsTitle,
        style: AppTheme.f(17, weight: FontWeight.w700, color: gc.text),
      ),
      Text(
        MaterialLocalizations.of(context).formatFullDate(_selectedDate),
        style: AppTheme.f(12, color: gc.textSecondary),
      ),
      const SizedBox(height: 8),
      if (imported.isNotEmpty) ...[
        SoftCard(
          radius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(PhosphorIconsRegular.heartbeat, size: 17, color: gc.teal),
                  const SizedBox(width: 8),
                  Text(
                    t.periodFromHealthConnect,
                    style: AppTheme.f(12.5, weight: FontWeight.w700, color: gc.text),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final entry in imported) ...[
                if (entry.flow != null)
                  Text(
                    '${t.periodFlow}: ${_flowLabel(entry.flow!)}',
                    style: AppTheme.f(12, color: gc.textSecondary),
                  ),
                if (entry.cervicalMucus != null)
                  Text(
                    '${t.periodCervicalMucus}: ${_mucusLabel(entry.cervicalMucus!)}',
                    style: AppTheme.f(12, color: gc.textSecondary),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
      SoftCard(
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _periodChoices<PeriodFlow>(
              gc,
              keyPrefix: 'flow',
              label: t.periodFlowIntensity,
              value: _flow,
              options: [
                (PeriodFlow.spotting, t.periodFlowSpotting),
                (PeriodFlow.light, t.periodFlowLight),
                (PeriodFlow.medium, t.periodFlowMedium),
                (PeriodFlow.heavy, t.periodFlowHeavy),
              ],
              onChanged: (value) => setState(() => _flow = value),
            ),
            const SizedBox(height: 12),
            _periodChoices<PeriodClotLevel>(
              gc,
              keyPrefix: 'clots',
              label: t.periodClots,
              value: _clotLevel,
              options: [
                (PeriodClotLevel.none, t.periodClotsNone),
                (PeriodClotLevel.small, t.periodClotsSmall),
                (PeriodClotLevel.medium, t.periodClotsMedium),
                (PeriodClotLevel.large, t.periodClotsLarge),
              ],
              onChanged: (value) => setState(() => _clotLevel = value),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.periodPainLevel,
                    style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
                  ),
                ),
                Text(
                  _painLevel == null ? t.periodNotRecorded : t.periodPainScaleValue(_painLevel!),
                  style: AppTheme.f(12, weight: FontWeight.w600, color: gc.textSecondary),
                ),
              ],
            ),
            MergeSemantics(
              child: Semantics(
                label: t.periodPainLevel,
                value: _painLevel == null ? t.periodNotRecorded : t.periodPainScaleValue(_painLevel!),
                child: Slider(
                  key: const ValueKey('period-pain-slider'),
                  value: (_painLevel ?? 0).toDouble(),
                  min: 0,
                  max: 10,
                  divisions: 10,
                  label: _painLevel?.toString(),
                  semanticFormatterCallback: (value) =>
                      _painLevel == null ? t.periodNotRecorded : t.periodPainScaleValue(value.round()),
                  onChanged: (value) => setState(() => _painLevel = value.round()),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t.periodPainNone, style: AppTheme.f(11, color: gc.textSecondary)),
                Text(t.periodPainSevere, style: AppTheme.f(11, color: gc.textSecondary)),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const ValueKey('period-pain-not-recorded'),
                onPressed: _painLevel == null ? null : () => setState(() => _painLevel = null),
                child: Text(t.periodNotRecorded),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              t.periodSymptoms,
              style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final symptom in _symptomOptions)
                  FilterChip(
                    key: ValueKey('period-symptom-$symptom'),
                    label: Text(_symptomLabel(symptom)),
                    selected: _symptoms.contains(symptom),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _symptoms.add(symptom);
                      } else {
                        _symptoms.remove(symptom);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              t.periodDailyWellbeing,
              style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
            ),
            const SizedBox(height: 8),
            CheckInRow(
              key: const ValueKey('period-sleep-rating'),
              icon: PhosphorIconsRegular.moon,
              label: t.checkInSleep,
              value: _sleep,
              color: gc.lavender,
              onPick: (value) => setState(() => _sleep = value),
            ),
            const SizedBox(height: 12),
            CheckInRow(
              key: const ValueKey('period-energy-rating'),
              icon: PhosphorIconsRegular.lightning,
              label: t.checkInEnergy,
              value: _energy,
              color: gc.warn,
              onPick: (value) => setState(() => _energy = value),
            ),
            const SizedBox(height: 12),
            CheckInRow(
              key: const ValueKey('period-training-readiness-rating'),
              optionKeyPrefix: 'period-training-readiness-option',
              icon: Icons.fitness_center,
              label: t.periodTrainingReadiness,
              value: _trainingReadiness,
              color: gc.teal,
              onPick: (value) => setState(() => _trainingReadiness = value),
            ),
            const SizedBox(height: 16),
            Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                key: const ValueKey('period-additional-details'),
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text(t.periodAdditionalDetails),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _dropdown<PeriodCervicalMucus>(
                        label: t.periodCervicalMucus,
                        value: _cervicalMucus,
                        options: [
                          (PeriodCervicalMucus.dry, t.periodMucusDry),
                          (PeriodCervicalMucus.sticky, t.periodMucusSticky),
                          (PeriodCervicalMucus.creamy, t.periodMucusCreamy),
                          (PeriodCervicalMucus.watery, t.periodMucusWatery),
                          (PeriodCervicalMucus.eggWhite, t.periodMucusEggWhite),
                        ],
                        onChanged: (value) => setState(() => _cervicalMucus = value),
                      ),
                      const SizedBox(height: 12),
                      _dropdown<PeriodProduct>(
                        key: const ValueKey('period-product-picker'),
                        label: t.periodProduct,
                        value: _product,
                        options: [
                          (PeriodProduct.pad, t.periodProductPad),
                          (PeriodProduct.tampon, t.periodProductTampon),
                          (PeriodProduct.cup, t.periodProductCup),
                          (PeriodProduct.disc, t.periodProductDisc),
                          (PeriodProduct.other, t.periodProductOther),
                        ],
                        onChanged: (value) => setState(() {
                          _product = value;
                          _selectedProductProfileId = null;
                        }),
                      ),
                      if (_product != null) ...[
                        const SizedBox(height: 8),
                        _dropdown<String>(
                          key: const ValueKey('period-product-profile-picker'),
                          label: t.periodProductProfile,
                          value: _selectedProductProfile?.id,
                          options: [
                            for (final profile in fit.periodProductProfiles.where(
                              (profile) => profile.product == _product,
                            ))
                              (profile.id, _productProfileLabel(profile)),
                          ],
                          onChanged: (value) => setState(() => _selectedProductProfileId = value),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            OutlinedButton.icon(
                              key: const ValueKey('period-product-add-profile'),
                              onPressed: () => _showProductProfileDialog(),
                              icon: const Icon(Icons.add),
                              label: Text(t.periodProductAddProfile),
                            ),
                            if (_selectedProductProfile != null) ...[
                              IconButton(
                                key: const ValueKey('period-product-edit-profile'),
                                tooltip: t.periodProductEditProfile,
                                onPressed: () => _showProductProfileDialog(existing: _selectedProductProfile),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                key: const ValueKey('period-product-delete-profile'),
                                tooltip: t.periodProductDeleteProfile,
                                onPressed: _removeSelectedProductProfile,
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        PeriodProductFullnessIllustration(
                          key: const ValueKey('period-product-fullness-illustration'),
                          product: _product!,
                          fullnessPercent: _recordProductFullness ? _productFullnessPercent.round() : null,
                        ),
                        const SizedBox(height: 6),
                        PeriodProductFullnessScale(
                          key: const ValueKey('period-product-fullness-scale'),
                          product: _product!,
                          value: _recordProductFullness ? _productFullnessPercent.round() : null,
                          onChanged: (percent) => setState(() {
                            _recordProductFullness = true;
                            _productFullnessPercent = percent.toDouble();
                          }),
                        ),
                        const SizedBox(height: 4),
                        Material(
                          color: Colors.transparent,
                          child: CheckboxListTile(
                            key: const ValueKey('period-product-record-fullness'),
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: _recordProductFullness,
                            title: Text(t.periodProductRecordFullness),
                            subtitle: Text(t.periodProductMeasurementHint),
                            onChanged: (value) => setState(() => _recordProductFullness = value ?? false),
                          ),
                        ),
                        if (_recordProductFullness) ...[
                          Text(
                            t.periodProductFullness(_productFullnessPercent.round()),
                            style: AppTheme.f(12, color: gc.textSecondary),
                          ),
                          Slider(
                            key: const ValueKey('period-product-fullness-slider'),
                            value: _productFullnessPercent,
                            min: 0,
                            max: 100,
                            divisions: 20,
                            label: '${_productFullnessPercent.round()}%',
                            semanticFormatterCallback: (value) => '${value.round()}%',
                            onChanged: (value) => setState(() => _productFullnessPercent = value),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            OutlinedButton.icon(
                              key: const ValueKey('period-product-check'),
                              onPressed: () => _addProductEvent(PeriodProductAction.checked),
                              icon: const Icon(PhosphorIconsRegular.eye),
                              label: Text(t.periodCheckProduct),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('period-product-change'),
                              onPressed: () => _addProductEvent(PeriodProductAction.changed),
                              icon: const Icon(PhosphorIconsRegular.arrowsClockwise),
                              label: Text(t.periodChangeProduct),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('period-product-stop'),
                              onPressed: () => _addProductEvent(PeriodProductAction.stopped),
                              icon: const Icon(Icons.stop_circle_outlined),
                              label: Text(t.periodStopProduct),
                            ),
                          ],
                        ),
                      ],
                      if (_productEvents.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        for (final event in _productEvents)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              '${_productActionLabel(event.action)} · ${event.profileName ?? _productLabel(event.product)}',
                              style: AppTheme.f(12, color: gc.text),
                            ),
                            subtitle: Text(
                              [
                                MaterialLocalizations.of(
                                  context,
                                ).formatTimeOfDay(TimeOfDay.fromDateTime(event.at)),
                                if (event.fullnessPercent != null)
                                  t.periodProductFullness(event.fullnessPercent!),
                                if (event.capacityMl != null) '${event.capacityMl} mL',
                                if (event.absorbency != null) _absorbencyLabel(event.absorbency!),
                              ].join(' · '),
                              style: AppTheme.f(11, color: gc.textSecondary),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  key: ValueKey('period-product-event-edit-${event.id}'),
                                  tooltip: t.periodProductEventTime,
                                  onPressed: () => _editProductEvent(event),
                                  icon: Icon(
                                    PhosphorIconsRegular.pencilSimple,
                                    size: 16,
                                    color: gc.textSecondary,
                                  ),
                                ),
                                IconButton(
                                  key: ValueKey('period-product-event-delete-${event.id}'),
                                  tooltip: t.deleteEntry,
                                  onPressed: () => setState(() {
                                    _productEvents.removeWhere((item) => item.id == event.id);
                                    _productObservations.removeWhere(
                                      (observation) => observation.eventId == event.id,
                                    );
                                  }),
                                  icon: Icon(PhosphorIconsRegular.x, size: 16, color: gc.textSecondary),
                                ),
                              ],
                            ),
                          ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: _notesController,
                        minLines: 2,
                        maxLines: 5,
                        decoration: InputDecoration(
                          labelText: t.periodPrivateNotes,
                          hintText: t.periodOptional,
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.periodHealthConnectHint,
                        style: AppTheme.f(11, color: gc.textTertiary, height: 1.4),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            PrimaryButton(key: const ValueKey('period-save-day'), label: t.save, onTap: _saveDay),
            if (local != null) ...[
              const SizedBox(height: 6),
              TextButton.icon(
                key: const ValueKey('period-delete-day'),
                onPressed: _deleteDayLog,
                icon: const Icon(PhosphorIconsRegular.trash),
                label: Text(t.deleteEntry),
              ),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _cycleEntryCard(GymColors gc, PeriodEntry entry) => SoftCard(
    radius: 18,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t.periodCycleRecord,
                style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
              ),
            ),
            if (entry.id.startsWith('hc-period-'))
              Text(t.periodFromHealthConnect, style: AppTheme.f(10.5, color: gc.teal))
            else ...[
              IconButton(
                key: const ValueKey('period-edit-cycle'),
                tooltip: t.periodEditCycle,
                onPressed: () => _editCycleDetails(entry),
                icon: const Icon(PhosphorIconsRegular.pencilSimple, size: 18),
              ),
              IconButton(
                key: const ValueKey('period-delete-cycle'),
                tooltip: t.deleteEntry,
                onPressed: () => setState(() => fit.removePeriodEntry(entry.id)),
                icon: const Icon(PhosphorIconsRegular.trash, size: 18),
              ),
            ],
          ],
        ),
        Text(
          '${t.periodStarted}: ${MaterialLocalizations.of(context).formatMediumDate(entry.startDate)}',
          style: AppTheme.f(12, color: gc.textSecondary),
        ),
        if (entry.endDate != null)
          Text(
            '${t.periodEnded}: ${MaterialLocalizations.of(context).formatMediumDate(entry.endDate!)}',
            style: AppTheme.f(12, color: gc.textSecondary),
          ),
        if (entry.cycleLength != null)
          Text(t.periodDays(entry.cycleLength!), style: AppTheme.f(12, color: gc.textSecondary)),
        if (entry.symptoms.isNotEmpty)
          Text(
            '${t.periodSymptoms}: ${entry.symptoms.map(_symptomLabel).join(', ')}',
            style: AppTheme.f(12, color: gc.textSecondary),
          ),
        if (entry.notes.isNotEmpty) Text(entry.notes, style: AppTheme.f(12, color: gc.textSecondary)),
      ],
    ),
  );

  String _flowLabel(PeriodFlow flow) => switch (flow) {
    PeriodFlow.spotting => t.periodFlowSpotting,
    PeriodFlow.light => t.periodFlowLight,
    PeriodFlow.medium => t.periodFlowMedium,
    PeriodFlow.heavy => t.periodFlowHeavy,
  };

  String _mucusLabel(PeriodCervicalMucus mucus) => switch (mucus) {
    PeriodCervicalMucus.dry => t.periodMucusDry,
    PeriodCervicalMucus.sticky => t.periodMucusSticky,
    PeriodCervicalMucus.creamy => t.periodMucusCreamy,
    PeriodCervicalMucus.watery => t.periodMucusWatery,
    PeriodCervicalMucus.eggWhite => t.periodMucusEggWhite,
  };

  String _productLabel(PeriodProduct product) => switch (product) {
    PeriodProduct.pad => t.periodProductPad,
    PeriodProduct.tampon => t.periodProductTampon,
    PeriodProduct.cup => t.periodProductCup,
    PeriodProduct.disc => t.periodProductDisc,
    PeriodProduct.other => t.periodProductOther,
  };

  String _productActionLabel(PeriodProductAction action) => switch (action) {
    PeriodProductAction.checked => t.periodProductChecked,
    PeriodProductAction.changed => t.periodProductChanged,
    PeriodProductAction.stopped => t.periodProductStopped,
  };

  String _absorbencyLabel(PeriodProductAbsorbency absorbency) => switch (absorbency) {
    PeriodProductAbsorbency.light => t.periodProductAbsorbencyLight,
    PeriodProductAbsorbency.regular => t.periodProductAbsorbencyRegular,
    PeriodProductAbsorbency.maxi => t.periodProductAbsorbencyMaxi,
    PeriodProductAbsorbency.superPlus => t.periodProductAbsorbencySuperPlus,
  };

  String _productProfileLabel(PeriodProductProfile profile) {
    final detail = profile.capacityMl != null
        ? '${profile.capacityMl} mL'
        : profile.absorbency == null
        ? ''
        : _absorbencyLabel(profile.absorbency!);
    return detail.isEmpty ? profile.name : '${profile.name} · $detail';
  }

  String _symptomLabel(String id) => switch (id) {
    'cramps' => t.periodSymptomCramps,
    'bloating' => t.periodSymptomBloating,
    'headache' => t.periodSymptomHeadache,
    'fatigue' => t.periodSymptomFatigue,
    'lowMood' => t.periodSymptomLowMood,
    'nausea' => t.periodSymptomNausea,
    'backPain' => t.periodSymptomBackPain,
    'breastTenderness' => t.periodSymptomBreastTenderness,
    'diarrhea' => t.periodSymptomDiarrhea,
    'cravings' => t.periodSymptomCravings,
    'insomnia' => t.periodSymptomInsomnia,
    'dizziness' => t.periodSymptomDizziness,
    _ => id,
  };

  String _phaseLabel(PeriodPhase phase) => switch (phase) {
    PeriodPhase.menstrual => t.periodPhaseMenstrual,
    PeriodPhase.follicular => t.periodPhaseFollicular,
    PeriodPhase.ovulatory => t.periodPhaseOvulatory,
    PeriodPhase.luteal => t.periodPhaseLuteal,
  };

  String _phaseDescription(PeriodPhase phase) => switch (phase) {
    PeriodPhase.menstrual => t.periodPhaseMenstrualInfo,
    PeriodPhase.follicular => t.periodPhaseFollicularInfo,
    PeriodPhase.ovulatory => t.periodPhaseOvulatoryInfo,
    PeriodPhase.luteal => t.periodPhaseLutealInfo,
  };

  bool _inRange(DateTime day, ({DateTime start, DateTime end})? range) =>
      range != null &&
      !_dateOnly(day).isBefore(_dateOnly(range.start)) &&
      !_dateOnly(day).isAfter(_dateOnly(range.end));

  static DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  static DateTime _addCalendarDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static int _calendarDaysBetween(DateTime start, DateTime end) => DateTime.utc(
    end.year,
    end.month,
    end.day,
  ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

  static bool _sameDay(DateTime a, DateTime b) => _dateOnly(a) == _dateOnly(b);

  static String _dayKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String _asciiDigits(String value) {
  final normalized = StringBuffer();
  for (final rune in value.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      normalized.writeCharCode(0x30 + rune - 0x0660);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      normalized.writeCharCode(0x30 + rune - 0x06F0);
    } else {
      normalized.writeCharCode(rune);
    }
  }
  return normalized.toString();
}

Widget _dropdown<T extends Object>({
  Key? key,
  required String label,
  required T? value,
  required List<(T, String)> options,
  required ValueChanged<T?> onChanged,
}) => InputDecorator(
  key: key,
  decoration: InputDecoration(labelText: label, filled: true),
  child: DropdownButtonHideUnderline(
    child: DropdownButton<T?>(
      value: value,
      isExpanded: true,
      items: [
        DropdownMenuItem<T?>(value: null, child: Text(t.periodNotRecorded)),
        for (final (item, label) in options) DropdownMenuItem<T?>(value: item, child: Text(label)),
      ],
      onChanged: onChanged,
    ),
  ),
);

class _PeriodProductProfileDialog extends StatefulWidget {
  const _PeriodProductProfileDialog({this.existing, this.initialProduct});

  final PeriodProductProfile? existing;
  final PeriodProduct? initialProduct;

  @override
  State<_PeriodProductProfileDialog> createState() => _PeriodProductProfileDialogState();
}

class _PeriodProductProfileDialogState extends State<_PeriodProductProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _capacityController;
  late PeriodProduct _product;
  late PeriodProductAbsorbency _absorbency;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _capacityController = TextEditingController(text: widget.existing?.capacityMl?.toString() ?? '');
    _product = widget.existing?.product ?? widget.initialProduct ?? PeriodProduct.pad;
    _absorbency = widget.existing?.absorbency ?? PeriodProductAbsorbency.regular;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final usesCapacity = _product == PeriodProduct.cup || _product == PeriodProduct.disc;
    final usesAbsorbency = _product == PeriodProduct.pad || _product == PeriodProduct.tampon;
    final capacity = int.tryParse(_asciiDigits(_capacityController.text.trim()));
    final canSave =
        _nameController.text.trim().isNotEmpty && (!usesCapacity || (capacity != null && capacity > 0));
    return AlertDialog(
      title: Text(existing == null ? t.periodProductAddProfile : t.periodProductEditProfile),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dropdown<PeriodProduct>(
              label: t.periodProduct,
              value: _product,
              options: [
                (PeriodProduct.pad, t.periodProductPad),
                (PeriodProduct.tampon, t.periodProductTampon),
                (PeriodProduct.cup, t.periodProductCup),
                (PeriodProduct.disc, t.periodProductDisc),
                (PeriodProduct.other, t.periodProductOther),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _product = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('period-product-profile-name'),
              controller: _nameController,
              maxLength: 50,
              decoration: InputDecoration(
                labelText: t.periodProductProfileName,
                hintText: t.periodProductProfileNameHint,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (usesCapacity) ...[
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('period-product-profile-capacity'),
                controller: _capacityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: t.periodProductCapacity,
                  hintText: t.periodProductCapacityHint,
                  errorText: _capacityController.text.isEmpty || (capacity != null && capacity > 0)
                      ? null
                      : t.periodProductCapacityInvalid,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
            if (usesAbsorbency) ...[
              const SizedBox(height: 8),
              _dropdown<PeriodProductAbsorbency>(
                label: t.periodProductAbsorbency,
                value: _absorbency,
                options: [
                  (PeriodProductAbsorbency.light, t.periodProductAbsorbencyLight),
                  (PeriodProductAbsorbency.regular, t.periodProductAbsorbencyRegular),
                  (PeriodProductAbsorbency.superPlus, t.periodProductAbsorbencySuperPlus),
                  (PeriodProductAbsorbency.maxi, t.periodProductAbsorbencyMaxi),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _absorbency = value);
                },
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.periodProductCancel)),
        FilledButton(
          onPressed: canSave
              ? () => Navigator.pop(
                  context,
                  PeriodProductProfile(
                    id: existing?.id ?? 'period-product-${DateTime.now().microsecondsSinceEpoch}',
                    product: _product,
                    name: _nameController.text.trim(),
                    capacityMl: usesCapacity ? capacity : null,
                    absorbency: usesAbsorbency ? _absorbency : null,
                  ),
                )
              : null,
          child: Text(t.save),
        ),
      ],
    );
  }
}

class _PeriodProductEventDialog extends StatefulWidget {
  const _PeriodProductEventDialog({required this.event});

  final PeriodProductEvent event;

  @override
  State<_PeriodProductEventDialog> createState() => _PeriodProductEventDialogState();
}

class _PeriodProductEventDialogState extends State<_PeriodProductEventDialog> {
  late PeriodProductAction _action;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    _action = widget.event.action;
    _time = TimeOfDay.fromDateTime(widget.event.at);
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time,
      initialEntryMode: TimePickerEntryMode.input,
      helpText: t.periodProductEventTime,
    );
    if (time != null && mounted) setState(() => _time = time);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final event = widget.event;
    return AlertDialog(
      title: Text(t.periodProductEventTime),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButton<PeriodProductAction>(
            value: _action,
            isExpanded: true,
            items: [
              for (final action in PeriodProductAction.values)
                DropdownMenuItem(value: action, child: Text(_actionLabel(action))),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _action = value);
            },
          ),
          TextButton.icon(
            key: const ValueKey('period-product-event-time'),
            onPressed: _selectTime,
            icon: const Icon(Icons.access_time),
            label: Text('${t.periodProductEventTime} · ${localizations.formatTimeOfDay(_time)}'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.periodProductCancel)),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            PeriodProductEvent(
              id: event.id,
              at: DateTime(event.at.year, event.at.month, event.at.day, _time.hour, _time.minute),
              product: event.product,
              action: _action,
              profileId: event.profileId,
              profileName: event.profileName,
              capacityMl: event.capacityMl,
              absorbency: event.absorbency,
              fullnessPercent: event.fullnessPercent,
            ),
          ),
          child: Text(t.save),
        ),
      ],
    );
  }

  String _actionLabel(PeriodProductAction action) => switch (action) {
    PeriodProductAction.checked => t.periodProductChecked,
    PeriodProductAction.changed => t.periodProductChanged,
    PeriodProductAction.stopped => t.periodProductStopped,
  };
}
