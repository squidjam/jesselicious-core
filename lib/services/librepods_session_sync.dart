import '../state/fit_state.dart';
import 'librepods_monitor.dart';

void syncLibrePodsSession(LibrePodsMonitor? monitor) {
  final session = fit.session;
  monitor?.sync(
    fit.librePodsHrm && session != null && !session.complete && !session.manual && !fit.sessionPaused,
  );
}