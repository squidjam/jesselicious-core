import 'dart:convert';

import 'byok_ai_transport.dart';
import 'byok_ai_types.dart';
import 'byok_provider_adapter.dart';

final class AnthropicByokProvider implements ByokProviderAdapter {
  const AnthropicByokProvider();

  static const String protocolVersion = 'anthropic-messages-v1-2023-06-01';

  @override
  AiProviderId get id => AiProviderId.anthropic;

  @override
  String get displayName => AiProviderId.anthropic.displayName;

  @override
  String get protocolVersionId => protocolVersion;

  @override
  Uri endpointFor(ByokAiConfig config) {
    _validateConfig(config);
    return config.endpoint.replace(path: '${config.endpoint.path}/messages', query: null, fragment: null);
  }

  @override
  ByokProviderRequest buildRequest({required ByokAiConfig config, required ByokRequest request}) {
    _validateConfig(config);
    final validationError = request.validationError;
    if (validationError != null) {
      throw ByokPreviewException(_failureForValidation(validationError));
    }

    final userContent = <Map<String, Object?>>[
      {'type': 'text', 'text': request.userText},
      for (final attachment in request.attachments)
        {
          'type': 'image',
          'source': {
            'type': 'base64',
            'media_type': attachment.mimeType,
            'data': base64Encode(attachment.bytes),
          },
        },
    ];
    final bodyBytes = utf8.encode(
      jsonEncode({
        'model': config.model,
        'max_tokens': request.maxOutputTokens,
        'system': request.systemText,
        'messages': [
          {'role': 'user', 'content': userContent},
        ],
      }),
    );
    if (bodyBytes.length > byokMaxSerializedRequestBytes) {
      throw const ByokPreviewException(ByokFailureKind.requestTooLarge);
    }
    return ByokProviderRequest(
      method: 'POST',
      uri: endpointFor(config),
      bodyBytes: bodyBytes,
      credentialAuth: ByokCredentialAuth.anthropicApiKey,
    );
  }

  @override
  ByokResult parseResponse({required int statusCode, required List<int> responseBytes}) {
    if (statusCode < 200 || statusCode >= 300) {
      return ByokFailure(_failureForStatus(statusCode), httpStatus: statusCode);
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(responseBytes));
    } on FormatException {
      return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    }
    if (decoded is! Map) return const ByokFailure(ByokFailureKind.invalidProviderResponse);

    switch (decoded['stop_reason']) {
      case 'max_tokens':
        return const ByokFailure(ByokFailureKind.incompleteResponse);
      case 'refusal':
        return const ByokFailure(ByokFailureKind.blocked);
      case 'end_turn':
      case 'stop_sequence':
        break;
      default:
        return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    }

    final content = decoded['content'];
    if (content is! List) return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    final text = StringBuffer();
    for (final block in content) {
      if (block is Map && block['type'] == 'text' && block['text'] is String) {
        text.write(block['text'] as String);
      }
    }
    if (text.isEmpty) return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    return ByokSuccess(text.toString());
  }

  void _validateConfig(ByokAiConfig config) {
    if (!config.isValid || config.providerId != AiProviderId.anthropic) {
      throw const ByokPreviewException(ByokFailureKind.invalidConfiguration);
    }
  }

  ByokFailureKind _failureForStatus(int statusCode) => switch (statusCode) {
    401 => ByokFailureKind.authentication,
    403 => ByokFailureKind.permission,
    404 => ByokFailureKind.modelUnavailable,
    413 => ByokFailureKind.requestTooLarge,
    429 => ByokFailureKind.rateLimited,
    >= 500 => ByokFailureKind.providerUnavailable,
    _ => ByokFailureKind.invalidProviderResponse,
  };

  ByokFailureKind _failureForValidation(ByokRequestValidationError error) => switch (error) {
    ByokRequestValidationError.textTooLarge ||
    ByokRequestValidationError.tooManyAttachments ||
    ByokRequestValidationError.attachmentTooLarge ||
    ByokRequestValidationError.serializedRequestTooLarge => ByokFailureKind.requestTooLarge,
    ByokRequestValidationError.missingRequestId ||
    ByokRequestValidationError.unsupportedAttachmentType ||
    ByokRequestValidationError.invalidAttachmentBytes => ByokFailureKind.invalidRequest,
  };
}
