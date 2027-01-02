import 'byok_ai_transport.dart';
import 'byok_ai_types.dart';

abstract interface class ByokProviderAdapter {
  AiProviderId get id;

  String get displayName;

  String get protocolVersionId;

  Uri endpointFor(ByokAiConfig config);

  ByokProviderRequest buildRequest({required ByokAiConfig config, required ByokRequest request});

  ByokResult parseResponse({required int statusCode, required List<int> responseBytes});
}
