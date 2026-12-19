import 'package:flutter/widgets.dart';

import '../services/librepods_monitor.dart';

class LibrePodsScope extends StatefulWidget {
  const LibrePodsScope({super.key, required this.monitor, required this.child});

  final LibrePodsMonitor? monitor;
  final Widget child;

  static LibrePodsMonitor? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LibrePodsInherited>()?.notifier;

  static LibrePodsMonitor? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_LibrePodsInherited>()?.notifier;

  @override
  State<LibrePodsScope> createState() => _LibrePodsScopeState();
}

class _LibrePodsScopeState extends State<LibrePodsScope> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.monitor?.setForeground(true);
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      widget.monitor?.setForeground(false);
    }
  }

  @override
  void didUpdateWidget(LibrePodsScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.monitor, widget.monitor)) oldWidget.monitor?.dispose();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.monitor?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _LibrePodsInherited(notifier: widget.monitor, child: widget.child);
}

class _LibrePodsInherited extends InheritedNotifier<LibrePodsMonitor> {
  const _LibrePodsInherited({required super.notifier, required super.child});
}
