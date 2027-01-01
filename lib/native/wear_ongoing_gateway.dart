import 'package:flutter/services.dart';

import '../services/wear_ongoing.dart';

class NativeWearOngoingGateway implements WearOngoingGateway {
  const NativeWearOngoingGateway();

  static const _channel = MethodChannel('jesselicious/wear_ongoing');

  @override
  Future<void> setTitle(String? title) => _channel.invokeMethod<void>('set', {'version': 1, 'title': title});
}
