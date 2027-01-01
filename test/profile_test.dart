import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart';
import 'package:jesselicious/models/nutrition.dart';
import 'package:jesselicious/models/profile.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/awards_screen.dart';
import 'package:jesselicious/screens/profile_screen.dart';
import 'package:jesselicious/screens/recap_screen.dart';
import 'package:jesselicious/screens/settings_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.sessions.clear();
    fit.awards.clear();
    fit.awardsSeen.clear();
    fit.profile.badge = '';
    fit.profile.handle = '';
    fit.profile.since = null;
  });

  test('legacy age migrates to a birth year and round-trips', () {
    final year = DateTime.now().year;
    final legacy = Profile.fromJson({'age': 30});
    expect(legacy.age, 30);
    expect(legacy.toJson()['born'], year - 30);
    final saved = Profile.fromJson({'age': 30, 'born': year - 31});
    expect(saved.age, 31);
    saved.age = 25;
    expect(Profile.fromJson(saved.toJson()).age, 25);
  });

  test('a fresh profile is self-addressed and defaults to the female form', () {
    setAppLanguage('en');
    final profile = Profile();

    expect(profile.name, isEmpty);
    expect(profile.gender, 'female');
    expect(profile.bodyVariant, 'a');
  });

  testWidgets('the full profile header uses the localized fallback name', (tester) async {
    setAppLanguage('en');
    fit.profile.name = '';
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: ProfileScreen()),
      ),
    );

    expect(find.text('You'), findsWidgets);
    expect(find.text('@you'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 1300));
  });

  test('birthday determines exact age and survives changing the age', () {
    final now = DateTime.now();
    final p = Profile()..setBirthday(DateTime(now.year - 30, 12, 31));
    expect(p.age, now.month == 12 && now.day == 31 ? 30 : 29);
    final saved = Profile.fromJson(p.toJson());
    expect(saved.birthday, p.birthday);
    expect(saved.age, p.age);
    final leap = Profile()..setBirthday(DateTime(2000, 2, 29));
    leap.age = leap.age + 1;
    expect(leap.birthday, DateTime(1999, 2, 28));
  });

  test('profile sex stays compatible with GymMane without losing local gender choices', () {
    final female = Profile(gender: 'female', bodyVariant: 'a');
    expect(female.toJson()['sex'], 'female');
    expect(Profile.fromJson({'sex': 'female', 'born': 2000}).gender, 'female');

    final localChoice = Profile(gender: 'none', bodyVariant: 'b');
    expect(localChoice.toJson()['sex'], isNull);
    final restored = Profile.fromJson(localChoice.toJson());
    expect(restored.gender, 'none');
    expect(restored.bodyVariant, 'b');
  });

  testWidgets('profile can set a birthday without removing age controls', (tester) async {
    fit.resetAllData();
    setAppLanguage('en');
    final oldAge = fit.profile.age;
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    showProfileSheet(context);
    await tester.pumpAndSettle();
    expect(find.text(t.birthDate), findsOneWidget);
    final label = find.text(t.birthDate);
    await tester.ensureVisible(label);
    await tester.tap(find.widgetWithText(TextButton, t.editEntry));
    await tester.pumpAndSettle();
    await tester.tap(find.text('${fit.profile.born}').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(fit.profile.birthday, isNotNull);
    expect(fit.profile.age, oldAge);
    expect(find.text('Age'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('the handle falls back to the name until you set your own', () {
    fit.profile.name = 'Inlitx Lifts';
    expect(fit.profileHandle, 'inlitxlifts');

    fit.setProfileHandle(' my.handle! ');
    expect(fit.profileHandle, 'my.handle');
  });

  test('the badge is a toggle, not a one-way door', () {
    fit.setProfileBadge('blue');
    expect(fit.profile.badge, 'blue');

    fit.setProfileBadge('green');
    expect(fit.profile.badge, 'green');

    fit.setProfileBadge('green');
    expect(fit.profile.badge, '', reason: 'tocar la que tienes la quita');
  });

  test('the join date comes from the first workout, not from today', () {
    final old = DateTime.now().subtract(const Duration(days: 400));
    fit.sessions.add(LoggedSession(old, 1800, const []));
    fit.persistNow();
    fit.profile.since = null;
    fit.loadFromStore();

    expect(fit.memberSince.year, old.year);
    expect(fit.memberSince.month, old.month);
  });

  test('a medal is won once and keeps the day it was won', () {
    fit.sessions.addAll([
      for (var i = 0; i < 100; i++) LoggedSession(DateTime.now().subtract(Duration(days: i)), 1800, const []),
    ]);
    fit.refreshAwards();

    expect(fit.hasAward(AwardId.workouts100), true);
    expect(fit.unseenAwards, contains(AwardId.workouts100));
    final won = fit.awardWonAt(AwardId.workouts100);

    fit.sessions.add(LoggedSession(DateTime.now(), 1800, const []));
    fit.refreshAwards();
    expect(fit.awardWonAt(AwardId.workouts100), won, reason: 'no se vuelve a ganar');

    fit.markAwardsSeen();
    expect(fit.unseenAwards, isEmpty);
  });

  test('a medal won while opening the app still gets its celebration', () {
    fit.sessions.add(LoggedSession(DateTime.now(), 1800, const []));
    fit.persistNow();
    fit.pendingAwards.clear();
    fit.loadFromStore();

    expect(fit.hasAward(AwardId.firstWorkout), true);
    expect(
      fit.pendingAwards,
      contains(AwardId.firstWorkout),
      reason: 'se ganaba en silencio y aparecía en el perfil sin animación',
    );
  });

  test('a medal already celebrated does not come back on the next launch', () {
    fit.sessions.add(LoggedSession(DateTime.now(), 1800, const []));
    fit.refreshAwards();
    while (fit.nextCelebration != null) {
      fit.celebrationShown();
    }
    fit.persistNow();
    fit.loadFromStore();

    expect(fit.pendingAwards, isEmpty);
  });

  test('a medal you have not earned reports how far along you are', () {
    expect(fit.hasAward(AwardId.sets1000), false);
    expect(fit.awardProgress(AwardId.sets1000), 0);
    expect(fit.awardGoal(AwardId.sets1000), 1000);
  });

  test('you pick which won medals show on the profile, and the pick survives a restart', () {
    fit.profile.medals.clear();
    fit.sessions.addAll([
      for (var i = 0; i < 12; i++) LoggedSession(DateTime.now().subtract(Duration(days: i)), 1800, const []),
    ]);
    fit.refreshAwards(silent: true);
    expect(
      fit.profileMedals.first,
      AwardId.values.firstWhere(fit.hasAward),
      reason: 'sin elegir, salen todas',
    );

    fit.toggleProfileMedal(AwardId.workouts10);
    fit.toggleProfileMedal(AwardId.workouts100);
    expect(fit.profileMedals, [AwardId.workouts10], reason: 'una que no tienes no se puede elegir');

    fit.persistNow();
    fit.profile.medals.clear();
    fit.loadFromStore();
    expect(fit.profileMedals, [AwardId.workouts10]);

    fit.toggleProfileMedal(AwardId.workouts10);
    expect(
      fit.profileMedals.length,
      AwardId.values.where(fit.awardShown).length,
      reason: 'sin ninguna elegida vuelven a salir todas las medallas de la temporada',
    );
  });

  LoggedSession lift(DateTime at, List<(String, double)> work) => LoggedSession(at, 1800, [
    for (final (id, kg) in work) LoggedExercise(id, id, 'chest', [LoggedSet(8, kg), LoggedSet(8, kg)]),
  ]);

  test('the month recap finds new exercises, the longest streak and the toughest session', () {
    fit.sessions.addAll([
      lift(DateTime(2026, 8, 10, 19), [('EIeI8Vf', 60)]),
      lift(DateTime(2026, 9, 3, 19), [('EIeI8Vf', 60), ('qXTaZnJ', 80)]),
      lift(DateTime(2026, 9, 4, 19), [('EIeI8Vf', 60)]),
      lift(DateTime(2026, 9, 5, 19), [('EIeI8Vf', 60)]),
      lift(DateTime(2026, 9, 20, 19), [('EIeI8Vf', 100), ('qXTaZnJ', 140)]),
    ]);
    final extras = recapExtras(fit.recapFor(DateTime(2026, 9)));

    expect(extras.fresh, ['qXTaZnJ'], reason: 'la sentadilla es nueva; el press ya se hizo en agosto');
    expect(extras.streak, 3);
    expect(extras.peak?.date, DateTime(2026, 9, 20, 19));
    expect(extras.yearAgo, 0);
  });

  test('the year recap covers the whole year and compares with the one before', () {
    fit.sessions.addAll([
      lift(DateTime(2025, 6, 10, 19), [('EIeI8Vf', 50)]),
      lift(DateTime(2026, 1, 5, 19), [('EIeI8Vf', 60)]),
      lift(DateTime(2026, 3, 31, 19), [('EIeI8Vf', 70)]),
      lift(DateTime(2026, 4, 1, 19), [('EIeI8Vf', 70), ('qXTaZnJ', 80)]),
      lift(DateTime(2026, 11, 2, 19), [('EIeI8Vf', 90)]),
      lift(DateTime(2026, 11, 20, 19), [('EIeI8Vf', 100)]),
      lift(DateTime(2027, 1, 2, 19), [('EIeI8Vf', 120)]),
    ]);
    final year = fit.recapForYear(2026);
    final extras = recapExtras(year);

    expect(year.year, isTrue);
    expect(year.end, DateTime(2027));
    expect(year.workouts, 5, reason: 'ni junio de 2025 ni enero de 2027');
    expect(year.months, [1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 2, 0]);
    expect(year.sessionMinutes.length, 12, reason: 'las barras del tiempo van por meses');
    expect(year.records.map((record) => record.id), [
      'EIeI8Vf',
    ], reason: 'récord frente a lo de antes de enero');
    expect(extras.streak, 2, reason: '31 de marzo y 1 de abril van seguidos aunque cambie el mes');
    expect(extras.fresh, ['qXTaZnJ']);
    expect(extras.yearAgo, 0);
    expect(fit.recapForYear(2025).workouts, 1);
    expect(recapTitle(year), '2026');
  });

  testWidgets('the profile chart highlights the configured logical month', (tester) async {
    dayCutoffHour = 6;
    addTearDown(() => dayCutoffHour = 0);
    final now = DateTime(2026, 3, 1, 2);
    final logicalMonth = dayOf(now).month;
    final colors = AppTheme.dark.extension<GymColors>()!;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: ProfileScreen(now: () => now)),
      ),
    );

    final logicalMonthLabel = find.byKey(ValueKey('profile-year-month-$logicalMonth'));
    await tester.ensureVisible(logicalMonthLabel);
    expect(tester.widget<Text>(logicalMonthLabel).style?.color, colors.text);

    final calendarMonthLabel = find.byKey(const ValueKey('profile-year-month-3'));
    expect(tester.widget<Text>(calendarMonthLabel).style?.color, colors.textTertiary);
    await tester.pump(const Duration(milliseconds: 1300));
  });

  test('the retired winter medal remains stored but is not shown or newly awarded', () {
    expect(fit.awardShown(AwardId.winter), isFalse);
    expect(fit.profileMedals, isNot(contains(AwardId.winter)));

    expect(fit.awardShown(AwardId.winter), isFalse);
    expect(fit.profileMedals, isNot(contains(AwardId.winter)));
    for (var day = 20; day < 25; day++) {
      fit.sessions.add(LoggedSession(DateTime(2026, 12, day, 19), 1800, const []));
    }
    fit.refreshAwards(silent: true);
    expect(fit.awardValue(AwardId.winter), 5);
    expect(fit.hasAward(AwardId.winter), isFalse);
    final otherAwardCount = fit.awardCount;
    fit.awards[AwardId.winter.name] = DateTime(2026, 12, 24);
    expect(fit.hasAward(AwardId.winter), isTrue);
    expect(fit.awardCount, otherAwardCount);
    expect(fit.profileMedals, isNot(contains(AwardId.winter)));
    expect(fit.awardShown(AwardId.winter), isFalse);
    final backup = fit.toJson();
    fit.resetAllData();
    fit.applyBackup(backup);
    expect(fit.hasAward(AwardId.winter), isTrue);
    expect(fit.awardShown(AwardId.winter), isFalse);
  });

  testWidgets('awards summary hides the unearned winter medal outside season', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: AwardsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('/ ${AwardId.values.length - 1}'), findsOneWidget);
  });

  test('one logged food day is enough for the food page of the recap', () {
    final now = DateTime.now();
    fit.sessions.add(lift(DateTime(now.year, now.month, 1, 19), [('EIeI8Vf', 60)]));
    fit.nutritionBeta = true;
    fit.foodLog.clear();
    fit.nutritionDay = DateTime(now.year, now.month, 1);
    fit.logQuick('Pollo', const Macros(kcal: 600, protein: 400, carbs: 50, fat: 10));
    fit.logQuick('Pollo', const Macros(kcal: 100, protein: 10, carbs: 5, fat: 1));
    final food = recapExtras(fit.recapFor(DateTime(now.year, now.month))).food;

    expect(food?.days, 1);
    expect(food?.hit, 1);
    expect(food?.starTimes, 1, reason: 'dos veces el mismo día cuenta como un día');
    expect(food?.star, isNull, reason: 'una comida estrella pide repetirla otro día');
    fit.foodLog.clear();
    fit.nutritionDay = DateTime(now.year, now.month, now.day);
  });

  test('the exercise wall never repeats a drawing, even with a single exercise', () {
    fit.sessions.add(lift(DateTime(2026, 9, 3, 19), [('EIeI8Vf', 60)]));
    final alone = recapWallIds(fit.recapFor(DateTime(2026, 9)));
    expect(alone.first, 'EIeI8Vf');
    expect(alone.length, 10, reason: 'con uno solo se completa con otros del mismo músculo');
    expect(alone.toSet().length, alone.length, reason: 'sin repetir dibujos');

    fit.sessions.insert(
      0,
      lift(DateTime(2026, 8, 3, 19), [('qXTaZnJ', 80), ('eZyBC3j', 50), ('kTbSH9h', 40)]),
    );
    expect(recapWallIds(fit.recapFor(DateTime(2026, 9))).take(4), [
      'EIeI8Vf',
      'qXTaZnJ',
      'eZyBC3j',
      'kTbSH9h',
    ]);
  });
}
