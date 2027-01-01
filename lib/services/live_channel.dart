import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

typedef LiveAction = void Function(String id);
typedef PendingActionReplay = void Function(Map<String, dynamic> pending);

class LiveChannel {
  LiveChannel(String name) : _channel = MethodChannel(name);

  final MethodChannel _channel;
  bool _listening = false;
  bool _busy = false;
  bool _dirty = false;
  bool _cleared = false;
  String _lastKey = '';

  Future<void> listen(LiveAction action, PendingActionReplay replayPending) async {
    if (_listening) return;
    _listening = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'action') action(call.arguments as String? ?? '');
    });
    try {
      final pending = await _channel.invokeMapMethod<String, dynamic>('takePending');
      if (pending != null) replayPending(pending);
    } catch (error) {
      debugPrint('LiveChannel pending actions unavailable: $error');
    }
  }

  Future<void> run(Future<void> Function() push) async {
    if (_busy) {
      _dirty = true;
      return;
    }
    _busy = true;
    try {
      do {
        _dirty = false;
        await push();
      } while (_dirty);
    } finally {
      _busy = false;
    }
  }

  bool changed(String key) {
    if (_lastKey == key) return false;
    _lastKey = key;
    _cleared = false;
    return true;
  }

  bool forget() {
    final wasShown = _lastKey.isNotEmpty;
    _lastKey = '';
    return wasShown;
  }

  Future<void> update(Map<String, Object?> content) async {
    try {
      await _channel.invokeMethod<void>('update', content);
    } catch (error) {
      forget();
      debugPrint('LiveChannel update failed: $error');
    }
  }

  Future<void> end([Future<void> Function()? clear]) async {
    final wasShown = forget();
    try {
      if (clear != null) {
        await clear();
      } else if (wasShown || !_cleared) {
        await _channel.invokeMethod<void>('end');
      }
      _cleared = true;
    } catch (error) {
      debugPrint('LiveChannel end failed: $error');
    }
  }

  static List<({String id, DateTime? at})> taps(Map<String, dynamic> pending) {
    final ids = (pending['ids'] as List?)?.whereType<String>().toList() ?? const <String>[];
    final times = (pending['at'] as List?)?.whereType<num>().toList() ?? const <num>[];
    return [
      for (var i = 0; i < ids.length; i++)
        (id: ids[i], at: i < times.length ? DateTime.fromMillisecondsSinceEpoch(times[i].toInt()) : null),
    ];
  }
}
