import 'package:flutter/widgets.dart';

import '../services/heart_monitor.dart';

class HeartMonitorScope extends StatefulWidget {
  const HeartMonitorScope({super.key, required this.monitor, required this.child});

  final HeartMonitorController? monitor;
  final Widget child;

  static HeartMonitorController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HeartMonitorInherited>()?.notifier;

  static HeartMonitorController? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_HeartMonitorInherited>()?.notifier;

  @override
  State<HeartMonitorScope> createState() => _HeartMonitorScopeState();
}

class _HeartMonitorScopeState extends State<HeartMonitorScope> {
  @override
  void didUpdateWidget(HeartMonitorScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.monitor, widget.monitor)) oldWidget.monitor?.dispose();
  }

  @override
  void dispose() {
    widget.monitor?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _HeartMonitorInherited(notifier: widget.monitor, child: widget.child);
}

class _HeartMonitorInherited extends InheritedNotifier<HeartMonitorController> {
  const _HeartMonitorInherited({required super.notifier, required super.child});
}
