import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/home_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/progress_reminder.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/widgets/award_celebration.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    ProgressReminder.instance.enabled = false;
    setAppLanguage('es');
    fit.onboarded = true;
    fit.session = null;
    fit.sessions.clear();
    fit.awards.clear();
    fit.awardsSeen.clear();
    fit.pendingAwards.clear();
    fit.resetRoute('home');
  });

  double homeOpacity(WidgetTester tester) {
    final fade = tester.widget<Opacity>(
      find.ancestor(of: find.byType(HomeScreen), matching: find.byType(Opacity)).first,
    );
    return fade.opacity;
  }

  testWidgets('the screen being left is gone before the new one shows up', (tester) async {
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump();

    fit.goProgress();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(homeOpacity(tester), 0, reason: 'la pantalla anterior se quedaba de fondo');

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('a medal waits before taking over the screen', (tester) async {
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump();

    fit.refreshAwards();
    await tester.pump();
    expect(find.byType(AwardCelebration), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    expect(
      find.byType(AwardCelebration),
      findsNothing,
      reason: 'no da tiempo a ver la app antes de la medalla',
    );

    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(AwardCelebration), findsNothing);

    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.byType(AwardCelebration), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    fit.persistNow();
  });

  testWidgets('medals queue up one after another with a pause in between', (tester) async {
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump();

    fit.sessions.add(
      LoggedSession(DateTime.now(), 1200, [
        LoggedExercise('EIeI8Vf', 'Barbell Bench Press', 'chest', [LoggedSet(10, 60)]),
      ]),
    );
    fit.refreshAwards();
    expect(fit.pendingAwards.length, greaterThan(1));

    await tester.pump(const Duration(milliseconds: 4500));
    expect(find.byType(AwardCelebration), findsOneWidget);

    await tester.tap(find.text(t.awardNice));
    await tester.pump();
    expect(find.byType(AwardCelebration), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    expect(
      find.byType(AwardCelebration),
      findsNothing,
      reason: 'la segunda medalla salía pegada a la primera',
    );

    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.byType(AwardCelebration), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    fit.persistNow();
  });

  testWidgets('holding a tab lets the pill slide to another one', (tester) async {
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump();

    final home = tester.getCenter(find.bySemanticsLabel(t.home));
    final profile = tester.getCenter(find.bySemanticsLabel(t.profile.toUpperCase()));
    final gesture = await tester.startGesture(home);
    await tester.pump(const Duration(milliseconds: 700));
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(home, profile, i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(fit.route, 'home');
    await gesture.up();
    await tester.pump();
    expect(fit.route, 'settings');
    await tester.pump(const Duration(milliseconds: 1300));
  });

  testWidgets('resuming the app resynchronizes the configured train reminder', (tester) async {
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final calls = <MethodCall>[];
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'canScheduleExactNotifications') return true;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    fit.trainReminderMin = 19 * 60;

    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    calls.clear();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    for (var i = 0; i < 20 && !calls.any((call) => call.method == 'zonedSchedule'); i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(calls.any((call) => call.method == 'zonedSchedule'), isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
