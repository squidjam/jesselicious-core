import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../models/recovery.dart';
import '../state/fit_state.dart';
import '../widgets/ui_kit.dart';
import 'host.dart';
import 'live_channel.dart';
import 'progress_reminder.dart';

class LiveRecovery {
  LiveRecovery._();

  static final _live = LiveChannel('jesselicious/live_recovery');

  static Future<void> sync() async {
    if (kIsWeb) return;
    if (onAndroid) await _live.listen(_act, replayPending);
    await _live.run(_push);
  }

  static Future<void> _push() async {
    final live = fit.recoveryLive;
    if (live == null) {
      await _live.end(onAndroid ? null : ProgressReminder.instance.cancelRecovery);
      return;
    }
    final content = LiveRecovery.content(live, DateTime.now());
    final key = [
      for (final name in ['title', 'detail', 'resting', 'paused', 'restEnd', 'startedAt', 'index'])
        content[name],
      (content['actions'] as List).length,
    ].join('|');
    if (!_live.changed(key)) return;
    if (onAndroid) {
      await _live.update(content);
    } else {
      await ProgressReminder.instance.showRecovery(live);
    }
  }

  @visibleForTesting
  static Map<String, Object?> content(RecoverySession live, DateTime now) {
    final clock = live.clock;
    final plan = clock.plan;
    final at = clock.phase(now);
    final ended = clock.endedAt(now);
    final running = at.index < plan.length;
    final phaseEnd = clock.endsAt(now).where((end) => end.index == at.index).firstOrNull?.at;
    final next = at.index + 1 < plan.length ? _phaseName(plan[at.index + 1].$1) : null;
    final detail = clock.paused
        ? titleCase(t.paused)
        : ended
        ? _summary(live, now)
        : !running
        ? t.recoveryOvertime
        : [_phaseName(plan[at.index].$1), if (next != null) t.liveUpNext(next)].join(' · ');
    List<Map<String, String>> actionsFor({required bool skip}) => [
      for (final (id, label) in [
        if (clock.paused)
          ('resume', '▶  ${t.recoveryResume}')
        else if (!ended) ...[
          if (skip && running && next != null) ('skip', '${t.recoveryNext}  ›'),
          ('pause', '❚❚  ${t.recoveryPause}'),
        ],
        ('done', '✓  ${t.recoveryFinish}'),
      ])
        {'id': id, 'label': label},
    ];
    final elapsed = clock.elapsedAt(now);
    return {
      'title': _kindName(live.kind),
      'detail': detail,
      'restLabel': '',
      'resting': phaseEnd != null,
      'paused': clock.paused,
      'restEnd': phaseEnd?.millisecondsSinceEpoch ?? 0,
      'startedAt': ended ? 0 : clock.startedAt.millisecondsSinceEpoch,
      'elapsed': elapsed,
      'index': math.min(at.index, plan.length - 1),
      'total': plan.length > 1 ? plan.length : 0,
      'segments': [for (final phase in plan) phase.$2],
      'done': [for (var i = 0; i < plan.length; i++) i < at.index],
      'progress': elapsed,
      'chip': clock.paused ? '❚❚' : null,
      'session': _session(live),
      'channel': t.notifRestChannel,
      'channelWhy': t.notifRestChannelWhy,
      'actions': actionsFor(skip: true),
      'afterRest': actionsFor(skip: false),
    };
  }

  static String _kindName(String kind) => switch (kind) {
    'sauna' => t.recoveryKindSauna,
    'cold' => t.recoveryKindCold,
    'contrast' => t.recoveryKindContrast,
    _ => t.recoveryKindBreath,
  };

  static String _phaseName(String kind) => switch (kind) {
    'heat' => t.recoveryHeat,
    'cold' => t.recoveryCold,
    _ => t.recoveryRest,
  };

  static String _summary(RecoverySession live, DateTime now) {
    final done = live.doneAt(now);
    String clock(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return [
      if (done.heat > 0) '${t.recoveryHeat} ${clock(done.heat)}',
      if (done.cold > 0) '${t.recoveryCold} ${clock(done.cold)}',
      if (done.rest > 0) '${t.recoveryRest} ${clock(done.rest)}',
    ].join(' · ');
  }

  @visibleForTesting
  static String sessionId(RecoverySession live) => _session(live);

  static String _session(RecoverySession live) => '${live.clock.startedAt.millisecondsSinceEpoch}';

  @visibleForTesting
  static void replayPending(Map<String, dynamic> pending) {
    final live = fit.recoveryLive;
    if (live == null || pending['session'] != _session(live)) return;
    for (final tap in LiveChannel.taps(pending)) {
      _act(tap.id, at: tap.at);
    }
  }

  static void _act(String id, {DateTime? at}) {
    if (fit.recoveryLive == null) return;
    switch (id) {
      case 'pause':
        fit.pauseRecoveryLive(at: at);
      case 'resume':
        fit.resumeRecoveryLive(at: at);
      case 'skip':
        fit.skipRecoveryPhase(at: at);
      case 'done':
        fit.finishRecoveryLive(at: at);
      case 'restEnd':
        sync();
    }
  }
}
