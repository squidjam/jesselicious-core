import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/models/phase_clock.dart';
import 'package:jesselicious/models/recovery.dart';
import 'package:jesselicious/screens/recovery_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/progress_reminder.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/rolling_text.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:jesselicious/wear/wear_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    setAppLanguage('es');
    fit.resetAllData();
    fit.onboarded = true;
  });

  test('recovery is on by default and its opt-out persists', () {
    expect(fit.recoveryOn, isTrue);
    fit.setRecoveryOn(false);
    expect(fit.recoveryOn, isFalse);
    expect((fit.toJson()['recovery'] as Map)['off'], isTrue);
    fit.persistNow();
    fit.loadFromStore();
    expect(fit.recoveryOn, isFalse);
  });

  test('active recovery survives restart and skips do not count as completed time', () {
    final start = DateTime.now();
    fit.startRecoveryLive('contrast', [('heat', 60), ('cold', 30)], at: start, note: 'test');
    fit.pauseRecoveryLive(at: start.add(const Duration(seconds: 20)));
    fit.persistNow();
    fit.loadFromStore();
    expect(fit.recoveryLive!.clock.paused, isTrue);
    fit.resumeRecoveryLive(at: start.add(const Duration(seconds: 30)));
    fit.skipRecoveryPhase(at: start.add(const Duration(seconds: 40)));
    fit.persistNow();
    fit.loadFromStore();
    final result = fit.finishRecoveryLive(at: start.add(const Duration(seconds: 50)))!;
    expect(result.done.heat, 30);
    expect(result.done.cold, 10);
    expect(result.entry!.sec, 30);
    expect(result.entry!.coldSec, 10);
    expect(result.entry!.note, 'test');
    expect(fit.recoveryLive, isNull);
    fit.persistNow();
    fit.loadFromStore();
    expect(fit.recoveryLive, isNull);
    expect(fit.recovery, hasLength(1));
  });

  test('the recovery keep-screen state includes an active paused timer', () {
    fit.keepScreenOn = false;
    expect(fit.screenStaysOn, isFalse);
    fit.startRecoveryLive('sauna', recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2));
    expect(fit.screenStaysOn, isTrue);
    fit.pauseRecoveryLive();
    expect(fit.screenStaysOn, isTrue);
    fit.finishRecoveryLive();
    expect(fit.screenStaysOn, isFalse);
    fit.keepScreenOn = true;
  });

  test('active recovery is excluded from backup restore and cannot overwrite a live timer', () {
    fit.startRecoveryLive('contrast', recoveryPlan('contrast', heat: 600, cold: 60, rounds: 3));
    final saved = fit.toJson();
    expect((saved['recovery'] as Map).containsKey('live'), isFalse);
    expect(saved['recoveryLive'], isNotNull);
    fit.resetAllData();
    fit.applyBackup(saved);
    expect(fit.recoveryLive, isNull);
    fit.startRecoveryLive('sauna', recoveryPlan('sauna', heat: 600));
    fit.applyBackup(saved);
    expect(fit.recoveryLive!.kind, 'sauna');
  });

  test('active cold timers resume before six hours and forgotten timers cap at the goal', () {
    final plan = recoveryPlan('cold', heat: 120);
    fit.startRecoveryLive('cold', plan, at: DateTime.now().subtract(const Duration(hours: 5)));
    fit.persistNow();
    fit.loadFromStore();
    expect(fit.recoveryLive, isNotNull);
    expect(fit.recovery, isEmpty);

    fit.recoveryLive = null;
    fit.recovery.clear();
    final started = DateTime.now().subtract(const Duration(hours: 7));
    fit.startRecoveryLive('cold', plan, at: started);
    fit.persistNow();
    fit.loadFromStore();
    fit.loadFromStore();
    expect(fit.recoveryLive, isNull);
    expect(fit.recovery, hasLength(1));
    expect(fit.recovery.single.sec, 120);
    expect(fit.recovery.single.date, started.add(const Duration(seconds: 120)));
  });

  test('phase alert times follow pauses and skips', () {
    final start = DateTime.now();
    fit.startRecoveryLive('contrast', [('heat', 60), ('cold', 30)], at: start);
    fit.pauseRecoveryLive(at: start.add(const Duration(seconds: 20)));
    expect(fit.recoveryLive!.clock.endsAt(start), isEmpty);
    fit.resumeRecoveryLive(at: start.add(const Duration(seconds: 30)));
    expect(fit.recoveryLive!.clock.endsAt(start).map((end) => end.at), [
      start.add(const Duration(seconds: 70)),
      start.add(const Duration(seconds: 100)),
    ]);
    fit.skipRecoveryPhase(at: start.add(const Duration(seconds: 40)));
    expect(
      fit.recoveryLive!.clock.endsAt(start.add(const Duration(seconds: 40))).single.at,
      start.add(const Duration(seconds: 70)),
    );
  });

  test('starting a second active recovery cannot discard the first', () {
    fit.startRecoveryLive('cold', [('cold', 120)]);
    expect(() => fit.startRecoveryLive('sauna', [('heat', 60)]), throwsStateError);
    expect(fit.recoveryLive!.kind, 'cold');
  });

  testWidgets('reopening recovery shows the persisted running timer', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    fit.startRecoveryLive('cold', [('cold', 120)]);
    fit.pauseRecoveryLive();
    fit.persistNow();
    fit.loadFromStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) =>
                TextButton(onPressed: () => showRecoverySheet(context, 'sauna'), child: const Text('open')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(t.recoveryResume), findsOneWidget);
    await tester.tap(find.text(t.recoveryResume));
    await tester.pump(const Duration(milliseconds: 300));
    expect(fit.recoveryLive!.clock.paused, isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 300));
  });

  test('la semana separa calor, frío y respiración, y el contraste cuenta en los dos', () {
    fit.addRecovery(kind: 'sauna', sec: 15 * 60, tempC: 80, rounds: 2);
    fit.addRecovery(kind: 'cold', sec: 3 * 60, tempC: 8);
    fit.addRecovery(kind: 'contrast', sec: 10 * 60, coldSec: 2 * 60, rounds: 3);
    fit.addRecovery(kind: 'breath', sec: 5 * 60, pattern: 'box');
    final week = fit.recoveryWeek;
    expect(week.heat, 25 * 60);
    expect(week.cold, 5 * 60);
    expect(week.breath, 5 * 60);
    expect(week.sessions, 4);
    expect(fit.recoveryWeekDays.fold(0, (a, b) => a + b), 35 * 60);
  });

  testWidgets('the weekly card updates after a recovery session is logged', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [GymColors.dark]),
        home: Scaffold(
          body: AnimatedBuilder(animation: fit, builder: (context, child) => RecoveryScreen()),
        ),
      ),
    );

    fit.addRecovery(kind: 'sauna', sec: 900);
    await tester.pump();
    expect(find.byWidgetPredicate((widget) => widget is RollingText && widget.text == '15'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
  });

  test('lo de semanas anteriores no entra en esta semana', () {
    fit.addRecovery(kind: 'sauna', sec: 600, date: fit.weekStartDate.subtract(const Duration(days: 2)));
    expect(fit.recoveryWeek.sessions, 0);
    expect(fit.recoveryStreakWeeks, 1);
    fit.addRecovery(kind: 'sauna', sec: 600);
    expect(fit.recoveryStreakWeeks, 2);
  });

  test('an entry edited into this week updates weekly totals', () {
    final past = fit.weekStartDate.subtract(const Duration(days: 3));
    final entry = fit.addRecovery(kind: 'sauna', sec: 900, date: past);
    expect(fit.recoveryWeek.sessions, 0);
    fit.addRecovery(kind: 'sauna', sec: 900, date: fit.weekStartDate, replacing: entry);
    expect(fit.recoveryWeek.sessions, 1);
    expect(fit.recoveryWeek.heat, 900);
    expect(fit.recovery.single.id, entry.id);
  });

  test('borrar y deshacer', () {
    final e = fit.addRecovery(kind: 'cold', sec: 120);
    fit.removeRecovery(e.id);
    expect(fit.recovery, isEmpty);
    fit.restoreRecovery(e);
    expect(fit.recovery.single.id, e.id);
  });

  test('editing a past entry keeps its id, reorders it and survives backup', () {
    final old = fit.addRecovery(kind: 'cold', sec: 133, date: DateTime(2026, 1, 2));
    fit.addRecovery(kind: 'sauna', sec: 600, date: DateTime(2026, 1, 4));
    fit.addRecovery(kind: 'cold', sec: 145, date: DateTime(2026, 1, 5), replacing: old, note: 'Lake');
    expect(fit.recovery.length, 2);
    expect(fit.recovery.last.id, old.id);
    final saved = fit.toJson();
    fit.resetAllData();
    fit.applyBackup(saved);
    expect(fit.recovery.last.id, old.id);
    expect(fit.recovery.last.date, DateTime(2026, 1, 5));
    expect(fit.recovery.last.note, 'Lake');
  });

  test('editing a deleted entry does not resurrect it', () {
    final old = fit.addRecovery(kind: 'cold', sec: 120);
    fit.removeRecovery(old.id);
    expect(() => fit.addRecovery(kind: 'cold', sec: 120, replacing: old), throwsStateError);
    expect(fit.recovery, isEmpty);
  });

  test('editing a legacy zero-duration entry preserves its duration', () {
    final old = RecoveryEntry.fromJson({'k': 'sauna', 'd': '2026-01-02T10:00:00.000', 's': 0})!;
    fit.restoreRecovery(old);
    final edited = fit.addRecovery(
      kind: old.kind,
      sec: old.sec,
      date: old.date,
      replacing: old,
      note: 'Note',
    );
    expect(edited.sec, 0);
    expect(fit.addRecovery(kind: 'sauna', sec: 0).sec, 1);
  });

  testWidgets('editing a recovery note preserves unmodified exact measurements', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final date = DateTime.now().subtract(const Duration(days: 3));
    final old = fit.addRecovery(
      kind: 'sauna',
      sec: 977,
      tempC: 85.5,
      rounds: 3,
      restSec: 123,
      date: date,
      note: 'old',
      feel: 4,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showRecoverySheet(context, 'sauna', entry: old),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('recovery-note')), 'changed');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final save = find.byWidgetPredicate((w) => w is PrimaryButton && w.label == t.save);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final edited = fit.recovery.single;
    expect(edited.id, old.id);
    expect(edited.date, date);
    expect(edited.sec, 977);
    expect(edited.tempC, 85.5);
    expect(edited.rounds, 3);
    expect(edited.restSec, 123);
    expect(edited.feel, 4);
    expect(edited.note, 'changed');
  });

  testWidgets('a future recovery date shows an error and cannot be saved', (tester) async {
    final old = fit.addRecovery(kind: 'cold', sec: 120, date: DateTime.now().add(const Duration(minutes: 5)));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showRecoverySheet(context, 'cold', entry: old),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(t.fastErrFuture), findsOneWidget);
    final save = tester.widget<PrimaryButton>(
      find.byWidgetPredicate((w) => w is PrimaryButton && w.label == t.save),
    );
    expect(save.onTap, isNull);
  });

  testWidgets('a new recovery session can be logged in an earlier month', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) =>
                TextButton(onPressed: () => showRecoverySheet(context, 'cold'), child: const Text('open')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(t.recoveryGoal.toUpperCase()), findsOneWidget);
    await tester.tap(find.text(t.recoveryJustLog));
    await tester.pumpAndSettle();
    expect(find.text(t.recoveryMinutes.toUpperCase()), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('recovery-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final save = find.byWidgetPredicate((w) => w is PrimaryButton && w.label == t.save);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final now = DateTime.now();
    final previous = DateTime(now.year, now.month - 1);
    expect(fit.recovery.single.date.year, previous.year);
    expect(fit.recovery.single.date.month, previous.month);
    expect(fit.recovery.single.date.day, 1);
  });

  testWidgets('recovery date and time controls preserve the logical day across the cutoff', (tester) async {
    fit.setDayCutoff(4);
    final today = day_clock.todayDate();
    final day = DateTime(today.year, today.month, today.day - 1);
    final old = fit.addRecovery(kind: 'cold', sec: 120, date: day_clock.atClock(day, 1, 30));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showRecoverySheet(context, 'cold', entry: old),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(t.nutritionYesterday), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('recovery-date')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).initialDate, day);
    await tester.tap(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('recovery-time')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final fields = find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField));
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.first, '22');
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final save = find.byWidgetPredicate((w) => w is PrimaryButton && w.label == t.save);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(fit.recovery.single.date, DateTime(day.year, day.month, day.day, 22, 30));
  });

  testWidgets('changing a recovery date preserves the clock time and fractional seconds', (tester) async {
    fit.setDayCutoff(4);
    final today = day_clock.todayDate();
    final day = DateTime(today.year, today.month, today.day - 1);
    final at = day_clock.atClock(day, 1, 30).add(const Duration(seconds: 12, milliseconds: 345));
    final old = fit.addRecovery(kind: 'cold', sec: 120, date: at);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showRecoverySheet(context, 'cold', entry: old),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('recovery-date')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).firstDate, DateTime(1900));
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final previous = DateTime(day.year, day.month - 1, 1);
    await tester.tap(find.descendant(of: find.byType(DatePickerDialog), matching: find.text('1')).last);
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final save = find.byWidgetPredicate((w) => w is PrimaryButton && w.label == t.save);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(fit.recovery.single.date, DateTime(previous.year, previous.month, 2, 1, 30, 12, 345));
  });

  test('va en la copia de seguridad y vuelve igual', () {
    fit.setRecoveryOn(false);
    fit.addRecovery(kind: 'sauna', sec: 900, tempC: 85.5, rounds: 3, note: 'Muy bien');
    fit.addRecovery(kind: 'contrast', sec: 600, coldSec: 180, coldTempC: 6);
    final saved = fit.toJson();
    fit.resetAllData();
    expect(fit.recovery, isEmpty);
    expect(fit.recoveryOn, isTrue);
    fit.applyBackup(saved);
    expect(fit.recoveryOn, isFalse);
    expect(fit.recovery.length, 2);
    final sauna = fit.recovery.firstWhere((e) => e.kind == 'sauna');
    expect(sauna.tempC, 85.5);
    expect(sauna.rounds, 3);
    expect(sauna.note, 'Muy bien');
    expect(fit.recovery.firstWhere((e) => e.kind == 'contrast').coldSec, 180);
  });

  test('un registro raro en el JSON no rompe la carga', () {
    expect(RecoveryEntry.fromJson({'k': 'lava', 'd': '2026-11-19T10:00:00.000'}), isNull);
    expect(RecoveryEntry.fromJson({'k': 'sauna'}), isNull);
    expect(RecoveryEntry.fromJson({'k': 'sauna', 'd': '2026-11-19T10:00:00.000', 's': 600})!.sec, 600);
  });

  test('las respiraciones tienen sus fases en orden', () {
    final box = kBreathPatterns.firstWhere((p) => p.id == 'box');
    expect(box.phases.map((p) => p.$1).toList(), ['in', 'hold', 'out', 'rest']);
    expect(box.cycle, 16);
    final even = kBreathPatterns.firstWhere((p) => p.id == 'even');
    expect(even.phases.map((p) => p.$1).toList(), ['in', 'out']);
  });

  test('el plan de sauna intercala descansos y no deja uno al final', () {
    final plan = recoveryPlan('sauna', heat: 900, rest: 300, rounds: 3);
    expect(plan.map((p) => p.$1).toList(), ['heat', 'rest', 'heat', 'rest', 'heat']);
    expect(recoveryPlan('contrast', heat: 600, cold: 120, rounds: 2).map((p) => p.$1).toList(), [
      'heat',
      'cold',
      'heat',
      'cold',
    ]);
    expect(recoveryPlan('cold', heat: 120), [('cold', 120)]);
  });

  test('la fase en curso y lo que falta', () {
    final plan = recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2);
    expect(recoveryPhaseAt(plan, 0), (index: 0, left: 600, into: 0));
    expect(recoveryPhaseAt(plan, 650), (index: 1, left: 70, into: 50));
    expect(recoveryPhaseAt(plan, 2000).index, plan.length);
  });

  test('parar a medias guarda solo lo hecho, y el frío de más también cuenta', () {
    final plan = recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2);
    final half = recoveryDone(plan, 900);
    expect(half.heat, 600 + 180);
    expect(half.rest, 120);
    expect(half.rounds, 2);
    final cold = recoveryDone(recoveryPlan('cold', heat: 120), 150);
    expect(cold.cold, 150);
    expect(cold.rounds, 1);
  });

  test('metas, valoración y marcas se guardan', () {
    fit.setRecoveryGoals(heat: 45, cold: 15);
    final e = fit.addRecovery(kind: 'cold', sec: 190);
    fit.addRecovery(kind: 'breath', sec: 600, pattern: 'retention', holds: [62, 95, 80]);
    fit.addRecovery(kind: 'sauna', sec: 1800, restSec: 600, rounds: 3);
    fit.setRecoveryFeel(e.id, 4);
    fit.seeRecoveryTip();
    expect(fit.bestColdSec, 190);
    expect(fit.bestHoldSec, 95);
    final saved = fit.toJson();
    fit.resetAllData();
    fit.applyBackup(saved);
    expect(fit.heatGoalMin, 45);
    expect(fit.coldGoalMin, 15);
    expect(fit.recoveryTipSeen, isTrue);
    expect(fit.recovery.firstWhere((x) => x.kind == 'cold').feel, 4);
    expect(fit.recovery.firstWhere((x) => x.kind == 'breath').holds, [62, 95, 80]);
    expect(fit.recovery.firstWhere((x) => x.kind == 'sauna').restSec, 600);
  });

  group('#565 active recovery reload and completion', () {
    setUp(() => ProgressReminder.instance.enabled = false);
    tearDown(() => ProgressReminder.instance.enabled = true);

    void killAndReopen() {
      fit.recoveryLive = null;
      fit.loadFromStore();
    }

    void startedAgo(String kind, List<(String, int)> plan, Duration ago, {double? tempC}) {
      fit.startRecoveryLive(kind, plan, tempC: tempC, note: 'nota', at: DateTime.now().subtract(ago));
      fit.persistNow();
    }

    test('a started recovery is saved immediately and restored with its plan', () {
      final plan = recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2);
      fit.startRecoveryLive('sauna', plan, tempC: 85, note: '  nota ');
      killAndReopen();
      final live = fit.recoveryLive!;
      expect(live.kind, 'sauna');
      expect(live.clock.plan, plan);
      expect(live.clock.openEnd, isFalse);
      expect(live.tempC, 85);
      expect(live.note, 'nota');
      expect(live.clock.elapsedAt(DateTime.now()), lessThan(3));
    });

    test('cold recovery has no end and keeps counting after reload', () {
      startedAgo('cold', recoveryPlan('cold', heat: 120), const Duration(seconds: 300));
      killAndReopen();
      expect(fit.recoveryLive!.clock.openEnd, isTrue);
      expect(fit.recoveryLive!.clock.elapsedAt(DateTime.now()), closeTo(300, 2));
    });

    test('runs shorter than ten seconds are not saved', () {
      fit.startRecoveryLive('cold', recoveryPlan('cold', heat: 120));
      final result = fit.finishRecoveryLive(at: DateTime.now().add(const Duration(seconds: 5)))!;
      expect(result.entry, isNull);
      expect(fit.recovery, isEmpty);
      expect(fit.recoveryLive, isNull);
    });

    test('a sauna forgotten for over six hours is saved at its planned end exactly once', () {
      final plan = recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2);
      final started = DateTime.now().subtract(const Duration(hours: 7));
      fit.startRecoveryLive('sauna', plan, at: started);
      fit.persistNow();
      killAndReopen();
      killAndReopen();
      expect(fit.recoveryLive, isNull);
      expect(fit.recovery, hasLength(1));
      final saved = fit.recovery.single;
      expect((saved.kind, saved.sec, saved.restSec, saved.rounds), ('sauna', 1200, 120, 2));
      expect(saved.date, started.add(const Duration(seconds: 1320)));
    });

    test('a paused contrast forgotten for over six hours stops at the pause', () {
      final plan = recoveryPlan('contrast', heat: 300, cold: 60, rounds: 2);
      final started = DateTime.now().subtract(const Duration(hours: 7));
      final pausedAt = started.add(const Duration(seconds: 330));
      fit.startRecoveryLive('contrast', plan, at: started);
      fit.pauseRecoveryLive(at: pausedAt);
      fit.persistNow();
      killAndReopen();
      expect(fit.recoveryLive, isNull);
      final saved = fit.recovery.single;
      expect((saved.sec, saved.coldSec, saved.rounds), (300, 30, 1));
      expect(saved.date, pausedAt);
    });

    test('Wear sync never receives the active recovery timer', () {
      fit.startRecoveryLive('contrast', recoveryPlan('contrast', heat: 600, cold: 60, rounds: 3));
      expect(fit.toJson()['recoveryLive'], isNotNull);
      expect(mirrorPhone({}, fit.toJson()).containsKey('recoveryLive'), isFalse);
    });
  });

  group('#565 recovery player restores its phase', () {
    setUp(() {
      ProgressReminder.instance.enabled = false;
      setAppLanguage('es');
    });
    tearDown(() => ProgressReminder.instance.enabled = true);

    void liveAgo(String kind, List<(String, int)> plan, int seconds) {
      final live = fit.recoveryLive;
      fit.recoveryLive = RecoverySession(
        kind: kind,
        clock: PhaseClock(
          plan: plan,
          startedAt: DateTime.now().subtract(Duration(seconds: seconds)),
          openEnd: kind == 'cold',
        ),
        tempC: live?.tempC,
        note: live?.note ?? '',
      );
      fit.persistNow();
    }

    Future<void> settle(WidgetTester tester, [int steps = 12]) async {
      for (var i = 0; i < steps; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> openSheet(WidgetTester tester, String kind) async {
      tester.view.physicalSize = const Size(1080, 2400);
      addTearDown(tester.view.resetPhysicalSize);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showRecoverySheet(context, kind),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settle(tester);
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('starting creates a recovery timer that can pause and resume', (tester) async {
      await openSheet(tester, 'cold');
      await tester.ensureVisible(find.text(t.recoveryStart));
      await tester.tap(find.text(t.recoveryStart));
      await settle(tester, 3);
      expect(fit.recoveryLive!.kind, 'cold');
      expect(find.text(t.recoveryFinish), findsOneWidget);
      await tester.tap(find.text(t.recoveryPause));
      await settle(tester, 2);
      expect(fit.recoveryLive!.clock.paused, isTrue);
      expect(find.text(t.recoveryResume), findsOneWidget);
      await close(tester);
    });

    testWidgets('resumes the saved phase even when another recovery type is requested', (tester) async {
      liveAgo('sauna', recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2), 650);
      await openSheet(tester, 'cold');
      expect(find.text(t.recoveryFinish), findsOneWidget);
      expect(find.text(t.recoveryRest.toUpperCase()), findsOneWidget);
      expect(find.textContaining(RegExp(r'^1:(0\d|10)$')), findsOneWidget);
      await tester.tap(find.text(t.recoveryNext));
      await settle(tester, 2);
      expect(fit.recoveryLive!.clock.phase(DateTime.now()).index, 2);
      await close(tester);
    });

    testWidgets('a plan completed while closed is saved and shows its summary', (tester) async {
      liveAgo('sauna', recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2), 3600);
      await openSheet(tester, 'sauna');
      expect(fit.recoveryLive, isNull);
      expect(fit.recovery.single.sec, 1200);
      expect(find.text(t.recoveryFinish), findsNothing);
      expect(find.text(t.breathDone), findsWidgets);
      await close(tester);
    });

    testWidgets('a plan completed in the background finishes when the app returns', (tester) async {
      liveAgo('sauna', recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2), 60);
      await openSheet(tester, 'sauna');
      for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      liveAgo('sauna', recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2), 3600);
      await settle(tester);
      expect(fit.recoveryLive, isNotNull);
      expect(fit.recovery, isEmpty);
      for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await settle(tester);
      expect(fit.recoveryLive, isNull);
      expect(fit.recovery.single.sec, 1200);
      expect(find.text(t.breathDone), findsWidgets);
      await close(tester);
    });
  });

  testWidgets('opening the app resumes an active recovery timer', (tester) async {
    ProgressReminder.instance.enabled = false;
    addTearDown(() => ProgressReminder.instance.enabled = true);
    fit.startRecoveryLive('cold', recoveryPlan('cold', heat: 120));
    fit.resetRoute('home');
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const JesseliciousApp());
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(fit.route, 'recovery');
    expect(find.text(t.recoveryFinish), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
