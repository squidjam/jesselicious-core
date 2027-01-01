import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/recovery.dart';
import 'package:jesselicious/screens/recovery_screen.dart';
import 'package:jesselicious/services/live_channel.dart';
import 'package:jesselicious/services/live_recovery.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/progress_reminder.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final t0 = DateTime(2026, 3, 1, 10);
  DateTime at(int seconds) => t0.add(Duration(seconds: seconds));
  final sauna = recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2);
  RecoverySession session(String kind, List<(String, int)> plan, {DateTime? from}) =>
      RecoverySession.start(kind, plan, from ?? t0);
  List<String> ids(Object? actions) => [
    for (final action in actions as List) (action as Map)['id'] as String,
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    setAppLanguage('en');
    ProgressReminder.instance.enabled = false;
    fit.resetAllData();
    fit.onboarded = true;
  });

  tearDown(() => ProgressReminder.instance.enabled = true);

  group('live notification content', () {
    test('shows the current phase and recovery actions', () {
      final content = LiveRecovery.content(session('sauna', sauna), at(650));

      expect(content['title'], t.recoveryKindSauna);
      expect(content['detail'], '${t.recoveryRest} · ${t.liveUpNext(t.recoveryHeat)}');
      expect(content['resting'], true);
      expect(content['restEnd'], at(720).millisecondsSinceEpoch);
      expect(content['startedAt'], t0.millisecondsSinceEpoch);
      expect(content['index'], 1);
      expect(content['total'], 3);
      expect(content['segments'], [600, 120, 600]);
      expect(content['done'], [true, false, false]);
      expect(content['progress'], 650);
      expect(ids(content['actions']), ['skip', 'pause', 'done']);
      expect(ids(content['afterRest']), ['pause', 'done']);
      expect(content['session'], '${t0.millisecondsSinceEpoch}');
      expect(content['channel'], t.notifRestChannel);
    });

    test('does not offer skip in the last phase', () {
      final content = LiveRecovery.content(session('sauna', sauna), at(800));

      expect(content['detail'], t.recoveryHeat);
      expect(ids(content['actions']), ['pause', 'done']);
    });

    test('a paused recovery offers resume and freezes elapsed time', () {
      final live = session('sauna', sauna);
      final content = LiveRecovery.content(live.withClock(live.clock.pause(at(100))), at(400));

      expect(content['paused'], true);
      expect(content['resting'], false);
      expect(content['elapsed'], 100);
      expect(content['chip'], '❚❚');
      expect(ids(content['actions']), ['resume', 'done']);
    });

    test('an open-ended cold phase reports overtime', () {
      final content = LiveRecovery.content(session('cold', recoveryPlan('cold', heat: 120)), at(300));

      expect(content['detail'], t.recoveryOvertime);
      expect(content['resting'], false);
      expect(content['startedAt'], t0.millisecondsSinceEpoch);
      expect(content['total'], 0);
      expect(ids(content['actions']), ['pause', 'done']);
    });

    test('a completed plan shows the Jesselicious recovery summary', () {
      final content = LiveRecovery.content(session('sauna', sauna), at(5000));

      expect(content['detail'], '${t.recoveryHeat} 20:00 · ${t.recoveryRest} 2:00');
      expect(content['resting'], false);
      expect(content['startedAt'], 0);
      expect(content['elapsed'], 1320);
      expect(ids(content['actions']), ['done']);
    });
  });

  group('queued recovery actions', () {
    test('replays actions at their tap times in order', () {
      final start = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch - 600000);
      fit.recoveryLive = session('cold', recoveryPlan('cold', heat: 120), from: start);
      DateTime after(int seconds) => start.add(Duration(seconds: seconds));

      LiveRecovery.replayPending({
        'session': '${start.millisecondsSinceEpoch}',
        'ids': ['pause', 'resume', 'done'],
        'at': [
          for (final seconds in [60, 120, 300]) after(seconds).millisecondsSinceEpoch,
        ],
      });

      expect(fit.recoveryLive, isNull);
      expect(fit.recovery.single.sec, 240);
      expect(fit.recovery.single.date, after(300));
    });

    test('skip advances the phase from the tap time', () {
      final start = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch - 30000);
      fit.recoveryLive = session('sauna', sauna, from: start);

      LiveRecovery.replayPending({
        'session': '${start.millisecondsSinceEpoch}',
        'ids': ['skip'],
        'at': [start.add(const Duration(seconds: 20)).millisecondsSinceEpoch],
      });

      expect(fit.recoveryLive!.clock.phase(start.add(const Duration(seconds: 20))), (
        index: 1,
        left: 120,
        into: 0,
      ));
    });

    test('ignores actions for missing or different recovery sessions', () {
      LiveRecovery.replayPending({
        'session': '${t0.millisecondsSinceEpoch}',
        'ids': ['done'],
        'at': [1],
      });
      expect(fit.recovery, isEmpty);

      fit.recoveryLive = session('cold', recoveryPlan('cold', heat: 120), from: DateTime.now());
      LiveRecovery.replayPending({
        'session': 'stale-session',
        'ids': ['done'],
        'at': [1],
      });
      expect(fit.recoveryLive, isNotNull);
    });

    test('an action without its tap time uses the current time', () {
      expect(
        LiveChannel.taps({
          'ids': ['pause', 'done'],
          'at': [5],
        }),
        [(id: 'pause', at: DateTime.fromMillisecondsSinceEpoch(5)), (id: 'done', at: null)],
      );
      expect(LiveChannel.taps({}), isEmpty);
    });
  });

  testWidgets('lock-screen actions update the visible recovery sheet', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    final start = DateTime.now().subtract(const Duration(seconds: 90));
    fit.recoveryLive = session('cold', recoveryPlan('cold', heat: 120), from: start);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => showRecoverySheet(context, 'cold'),
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(t.recoveryFinish), findsOneWidget);

    LiveRecovery.replayPending({
      'session': '${start.millisecondsSinceEpoch}',
      'ids': ['pause'],
      'at': [DateTime.now().millisecondsSinceEpoch],
    });
    expect(fit.recoveryLive!.clock.paused, isTrue);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(t.recoveryResume), findsOneWidget);

    LiveRecovery.replayPending({
      'session': '${start.millisecondsSinceEpoch}',
      'ids': ['done'],
      'at': [DateTime.now().millisecondsSinceEpoch],
    });
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(t.recoveryFinish), findsNothing);
    expect(find.text('open'), findsOneWidget);
    expect(fit.recovery.single.kind, 'cold');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
