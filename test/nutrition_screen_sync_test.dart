import 'dart:io';

import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/models/nutrition.dart';
import 'package:jesselicious/screens/nutrition_screen.dart';
import 'package:jesselicious/services/food_library.dart';
import 'package:jesselicious/services/health_steps.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _choosePastSupplementDate(WidgetTester tester, BuildContext context, DateTime target) async {
  final dateButton = find.text(t.suppPickDate).first;
  await tester.ensureVisible(dateButton);
  await tester.tap(dateButton);
  await tester.pumpAndSettle();
  final picker = find.byType(DatePickerDialog);
  expect(picker, findsOneWidget);

  final today = day_clock.todayDate();
  final monthsBack = (today.year - target.year) * 12 + today.month - target.month;
  final previousMonth = find.byTooltip(MaterialLocalizations.of(context).previousMonthTooltip);
  for (var month = 0; month < monthsBack; month++) {
    await tester.tap(previousMonth);
    await tester.pumpAndSettle();
  }
  final day = find.descendant(of: picker, matching: find.text('${target.day}'));
  expect(day, findsOneWidget);
  await tester.tap(day);
  await tester.pumpAndSettle();
  final actions = find.descendant(of: picker, matching: find.byType(TextButton));
  expect(actions, findsNWidgets(2));
  await tester.tap(actions.last);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    FoodLibrary.parse(File('assets/data/foods.tsv').readAsStringSync());
    FoodLibrary.parseDishes(File('assets/data/dishes.tsv').readAsStringSync());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.setUnits('kg');
  });

  testWidgets('nutrition header and week strip use the configured logical day', (tester) async {
    setAppLanguage('en');
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    fit.setNutritionDay(DateTime(2026, 2, 28));
    final now = DateTime(2026, 3, 1, 2);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: NutritionScreen(now: () => now)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(t.nutritionToday), findsNWidgets(2));
  });

  testWidgets('nutrition tracker sheet uses the shared scroll fade', (tester) async {
    setAppLanguage('en');
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final sheet = showTrackersSheet(context);
    await tester.pumpAndSettle();
    expect(find.byType(SheetScroll), findsOneWidget);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await sheet;
  });

  testWidgets('nutrition tracker sheet exposes Health Connect food sharing on Android', (tester) async {
    setAppLanguage('en');
    foundation.debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => foundation.debugDefaultTargetPlatformOverride = null);
    fit.stepsAccess = HealthAccess.granted;
    expect(fit.stepsAvailable, isTrue);
    expect(foundation.defaultTargetPlatform, TargetPlatform.android);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final sheet = showTrackersSheet(context);
    await tester.pumpAndSettle();
    expect(find.text(t.hcFoodWrite), findsOneWidget);
    final toggle = find.byType(TinySwitch).last;
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text(t.healthLinkDenied), findsOneWidget);
    expect(find.text(t.healthOpenSettings), findsOneWidget);
    expect(fit.hcFood, isFalse);

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await sheet;
    foundation.debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('supplement progress uses the configured logical month and day', (tester) async {
    setAppLanguage('en');
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final now = DateTime(2026, 3, 1, 2);
    final sheet = showSuppProgress(context, now: () => now);
    await tester.pumpAndSettle();

    expect(find.text(t.monthYear(DateTime(2026, 2))), findsOneWidget);
    final day = tester.widget<DecoratedBox>(find.byKey(const ValueKey('supp-progress-day-28')));
    expect((day.decoration as BoxDecoration).border, isNotNull);
    expect(((day.decoration as BoxDecoration).border! as Border).top.color, isNot(Colors.transparent));

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await sheet;
  });

  testWidgets('batch log day strip offers the configured logical today', (tester) async {
    setAppLanguage('en');
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    fit.setNutritionDay(DateTime(2026, 2, 28));
    final food = fit.saveFood(name: 'Rice', grams: 100, macros: const Macros(kcal: 100));
    final batch = fit.saveBatch(name: 'Prep', items: [fit.entryFor(food, servings: 10)], cookedGrams: 1000)!;
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final now = DateTime(2026, 3, 1, 2);
    final sheet = showBatchLogSheet(context, batch, Meal.lunch, now: () => now);
    await tester.pumpAndSettle();
    final logicalToday = find.byKey(const ValueKey('prep-day-2026-2-28'));
    expect(logicalToday, findsOneWidget);
    expect(find.descendant(of: logicalToday, matching: find.text(t.nutritionToday)), findsOneWidget);

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await sheet;
  });

  testWidgets('meal plan week highlights the configured logical today', (tester) async {
    setAppLanguage('en');
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    fit.setNutritionDay(DateTime(2026, 2, 28));
    fit.setTracker(Tracker.plans, true);
    fit.createMealPlan(name: 'Plan');
    final now = DateTime(2026, 3, 1, 2);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: NutritionScreen(now: () => now)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final day = find.byKey(const ValueKey('meal-plan-day-2026-2-28'));
    expect(day, findsOneWidget);
    final cell = tester.widget<AnimatedContainer>(day);
    expect(((cell.decoration! as BoxDecoration).border! as Border).top.width, 2);
  });

  testWidgets('meal repeat menu labels the configured logical yesterday', (tester) async {
    setAppLanguage('en');
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    fit.setNutritionDay(DateTime(2026, 2, 27));
    final food = fit.saveFood(name: 'Chicken', macros: const Macros(kcal: 500));
    final entry = fit.logFood(food, meal: Meal.lunch);
    fit.setNutritionDay(DateTime(2026, 2, 28));
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final now = DateTime(2026, 3, 1, 2);
    final sheet = showMealMenu(context, Meal.lunch, [entry], now: () => now);
    await tester.pumpAndSettle();
    expect(find.text(t.nutritionYesterday), findsNWidgets(2));

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await sheet;
  });

  testWidgets('supplement card exposes time-based ordering', (tester) async {
    setAppLanguage('en');
    final later = fit.addSupplement('Late dose', at: 18 * 60)!;
    final middle = fit.addSupplement('Middle dose', at: 12 * 60)!;
    final early = fit.addSupplement('Early dose', at: 9 * 60)!;
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final sheet = showSuppOrder(context);
    await tester.pumpAndSettle();
    expect(find.text(t.suppOrderTitle), findsOneWidget);

    final handles = find.byIcon(PhosphorIconsRegular.dotsSixVertical);
    expect(handles, findsNWidgets(3));
    await tester.timedDrag(handles.at(1), const Offset(0, -80), const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(fit.activeSupplements.map((supplement) => supplement.id), [middle.id, later.id, early.id]);

    final sort = find.text(t.suppOrderByTime);
    expect(sort, findsOneWidget);
    await tester.ensureVisible(sort);
    await tester.tap(sort);
    await tester.pumpAndSettle();
    expect(fit.activeSupplements.map((supplement) => supplement.id), [early.id, middle.id, later.id]);

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await sheet;
  });

  testWidgets('supplement editor confirms historical days and supports undo', (tester) async {
    setAppLanguage('en');
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    day_clock.dayCutoffHour = 0;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    final today = day_clock.todayDate();
    final target = DateTime(today.year, today.month, today.day - 3);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final editor = showSupplementEditor(context, name: 'Historical dose');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'editor should render before date selection');
    await _choosePastSupplementDate(tester, context, target);
    expect(tester.takeException(), isNull, reason: 'date selection should render');
    final save = find.byType(PrimaryButton).last;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'save confirmation should render');

    final supplement = fit.activeSupplements.single;
    final missed = fit.suppMissedSince(supplement.id);
    expect(missed, greaterThan(0));
    final title = t.suppHistoryTitle(t.shortDate(target).replaceAll(' ', '\u00A0'));
    expect(find.text(title), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    await editor;

    expect(fit.suppMissedSince(supplement.id), 0);
    await tester.tap(find.text(t.undo));
    await tester.pumpAndSettle();
    expect(fit.suppMissedSince(supplement.id), missed);
  });

  testWidgets('supplement editor leaves history empty when backfill is declined', (tester) async {
    setAppLanguage('en');
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    day_clock.dayCutoffHour = 0;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    final today = day_clock.todayDate();
    final target = DateTime(today.year, today.month, today.day - 3);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final editor = showSupplementEditor(context, name: 'No history dose');
    await tester.pumpAndSettle();
    await _choosePastSupplementDate(tester, context, target);
    final save = find.byType(PrimaryButton).last;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final supplement = fit.activeSupplements.single;
    final missed = fit.suppMissedSince(supplement.id);
    expect(missed, greaterThan(0));
    await tester.tap(find.byType(TextButton).first);
    await tester.pumpAndSettle();
    await editor;
    expect(fit.suppMissedSince(supplement.id), missed);
    expect(find.text(t.suppHistoryDone(missed)), findsNothing);
  });
}
