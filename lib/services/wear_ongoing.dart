import 'dart:async';

abstract interface class WearOngoingGateway {
  Future<void> setTitle(String? title);
}

class WearOngoing {
  WearOngoing(this._gateway);

  final WearOngoingGateway _gateway;
  String? _desired;
  String? _applied;
  bool _hasApplied = false;
  Future<void>? _pending;

  Future<void> sync(String? title) {
    _desired = title;
    final pending = _pending;
    if (pending != null) return pending;
    final completer = Completer<void>();
    _pending = completer.future;
    unawaited(_flush(completer));
    return completer.future;
  }

  Future<void> _flush(Completer<void> completer) async {
    try {
      while (!_hasApplied || _applied != _desired) {
        final title = _desired;
        await _gateway.setTitle(title);
        _applied = title;
        _hasApplied = true;
      }
      completer.complete();
    } catch (error, stack) {
      completer.completeError(error, stack);
    } finally {
      _pending = null;
    }
  }
}
