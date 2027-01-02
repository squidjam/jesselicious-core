part of 'fit_state.dart';

final class ByokAiState {
  const ByokAiState._({required this.enabled, this.config});

  const ByokAiState.disabled() : this._(enabled: false);

  factory ByokAiState({bool enabled = false, ByokAiConfig? config}) {
    final validConfig = config?.isValid == true ? config : null;
    return ByokAiState._(enabled: enabled && validConfig != null, config: validConfig);
  }

  static const int currentVersion = 1;

  final bool enabled;
  final ByokAiConfig? config;

  Map<String, Object?> toJson() => {
    'version': currentVersion,
    'enabled': enabled,
    if (config != null) 'config': config!.toJson(),
  };

  static ByokAiState fromJson(Object? value, {bool forceDisabled = false}) {
    if (value is! Map || value['version'] != currentVersion) {
      return const ByokAiState.disabled();
    }
    final config = ByokAiConfig.tryFromJson(value['config']);
    return ByokAiState(enabled: !forceDisabled && value['enabled'] == true, config: config);
  }
}
