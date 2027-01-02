import 'dart:convert';

import 'byok_ai_transport.dart';
import 'byok_ai_types.dart';
import 'byok_provider_adapter.dart';

final class GeminiByokProvider implements ByokProviderAdapter {
  const GeminiByokProvider();

  static const String providerName = 'Gemini';
  static const String protocolVersion = 'gemini-generate-content-v1';

  @override
  AiProviderId get id => AiProviderId.gemini;

  @override
  String get protocolVersionId => protocolVersion;

  @override
  String get displayName => providerName;

  @override
  Uri endpointFor(ByokAiConfig config) {
    if (!config.isValid || config.providerId != AiProviderId.gemini || !_isValidModel(config.model)) {
      throw const ByokPreviewException(ByokFailureKind.invalidConfiguration);
    }
    return config.endpoint.replace(
      path: '${config.endpoint.path}/models/${config.model}:generateContent',
      query: null,
      fragment: null,
      userInfo: null,
    );
  }

  @override
  ByokProviderRequest buildRequest({required ByokAiConfig config, required ByokRequest request}) {
    if (!config.isValid || config.providerId != AiProviderId.gemini || !_isValidModel(config.model)) {
      throw const ByokPreviewException(ByokFailureKind.invalidConfiguration);
    }
    final validationError = request.validationError;
    if (validationError != null) {
      throw ByokPreviewException(_failureForValidation(validationError));
    }

    final body = <String, Object?>{
      'systemInstruction': {
        'parts': [
          {'text': request.systemText},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': request.userText},
            for (final attachment in request.attachments)
              {
                'inlineData': {'mimeType': attachment.mimeType, 'data': base64Encode(attachment.bytes)},
              },
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'maxOutputTokens': request.maxOutputTokens,
      },
    };
    final bodyBytes = utf8.encode(jsonEncode(body));
    if (bodyBytes.length > byokMaxSerializedRequestBytes) {
      throw const ByokPreviewException(ByokFailureKind.requestTooLarge);
    }
    return ByokProviderRequest(method: 'POST', uri: endpointFor(config), bodyBytes: bodyBytes);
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

    final promptFeedback = decoded['promptFeedback'];
    if (promptFeedback is Map && promptFeedback['blockReason'] is String) {
      return const ByokFailure(ByokFailureKind.blocked);
    }
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty || candidates.first is! Map) {
      return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    }
    final candidate = candidates.first as Map;
    switch (candidate['finishReason']) {
      case 'MAX_TOKENS':
        return const ByokFailure(ByokFailureKind.incompleteResponse);
      case 'SAFETY':
      case 'RECITATION':
        return const ByokFailure(ByokFailureKind.blocked);
    }
    final content = candidate['content'];
    final parts = content is Map ? content['parts'] : null;
    if (parts is! List) return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    final text = StringBuffer();
    for (final part in parts) {
      if (part is Map && part['text'] is String) text.write(part['text'] as String);
    }
    if (text.isEmpty) return const ByokFailure(ByokFailureKind.invalidProviderResponse);
    return ByokSuccess(text.toString());
  }

  bool _isValidModel(String model) => RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,255}$').hasMatch(model);

  ByokFailureKind _failureForStatus(int statusCode) => switch (statusCode) {
    401 => ByokFailureKind.authentication,
    403 => ByokFailureKind.permission,
    404 => ByokFailureKind.modelUnavailable,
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
