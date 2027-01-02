import 'package:flutter/widgets.dart';

import '../services/byok_ai_service.dart';

class ByokAiScope extends InheritedWidget {
  const ByokAiScope({super.key, required this.service, required super.child});

  final ByokAiService service;

  static ByokAiService? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ByokAiScope>()?.service;

  static ByokAiService of(BuildContext context) {
    final service = maybeOf(context);
    if (service == null) {
      throw FlutterError('ByokAiScope is unavailable on this platform.');
    }
    return service;
  }

  @override
  bool updateShouldNotify(ByokAiScope oldWidget) => oldWidget.service != service;
}
