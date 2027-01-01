import 'dart:convert';

import '../models/period.dart';
import '../state/fit_state.dart';

String exportLocalPeriodHistory(FitState state) => const JsonEncoder.withIndent('  ').convert({
  'schemaVersion': 1,
  'exportedAt': DateTime.now().toIso8601String(),
  'cycles': state.periodEntries
      .where((entry) => !entry.id.startsWith('hc-period-'))
      .map((entry) => entry.toJson())
      .toList(),
  'daily': state.periodDayLogs
      .where((entry) => entry.source == PeriodDayLogSource.local)
      .map((entry) => entry.toJson())
      .toList(),
  'productProfiles': state.periodProductProfiles.map((profile) => profile.toJson()).toList(),
});
