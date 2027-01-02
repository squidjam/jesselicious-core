import 'dart:convert';

enum AiWorkflowId { routinePlan, mealPlan, foodFromLabel, connectionTest }

enum AiProviderId { gemini, openAi, anthropic }

extension AiProviderIdDetails on AiProviderId {
  String get displayName => switch (this) {
    AiProviderId.gemini => 'Gemini',
    AiProviderId.openAi => 'OpenAI',
    AiProviderId.anthropic => 'Anthropic',
  };

  Uri get defaultEndpoint => switch (this) {
    AiProviderId.gemini => Uri.parse('https://generativelanguage.googleapis.com/v1beta'),
    AiProviderId.openAi => Uri.parse('https://api.openai.com/v1'),
    AiProviderId.anthropic => Uri.parse('https://api.anthropic.com/v1'),
  };
}

enum ByokRequestValidationError {
  missingRequestId,
  textTooLarge,
  tooManyAttachments,
  unsupportedAttachmentType,
  attachmentTooLarge,
  invalidAttachmentBytes,
  serializedRequestTooLarge,
}

const int byokMaxTextBytes = 256 * 1024;
const int byokMaxAttachmentBytes = 4 * 1024 * 1024;
const int byokMaxAttachments = 1;
const int byokMaxSerializedRequestBytes = 6 * 1024 * 1024;
const int byokMaxResponseBytes = 1024 * 1024;
const int byokMaxOutputTokens = 16384;
const int byokConnectionTestMaxOutputTokens = 64;
const Duration byokRequestTimeout = Duration(seconds: 30);
const int byokAutomaticRetries = 0;

final class ByokAiConfig {
  const ByokAiConfig({
    required this.providerId,
    required this.model,
    required this.endpoint,
    required this.schemaVersion,
  });

  static const int currentSchemaVersion = 1;

  final AiProviderId providerId;
  final String model;
  final Uri endpoint;
  final int schemaVersion;

  bool get isValid {
    final providerEndpoint = switch (providerId) {
      AiProviderId.gemini =>
        endpoint.host == 'generativelanguage.googleapis.com' && endpoint.path == '/v1beta',
      AiProviderId.openAi => endpoint.host == 'api.openai.com' && endpoint.path == '/v1',
      AiProviderId.anthropic => endpoint.host == 'api.anthropic.com' && endpoint.path == '/v1',
    };
    return model.isNotEmpty &&
        model == model.trim() &&
        RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,255}$').hasMatch(model) &&
        endpoint.isAbsolute &&
        endpoint.scheme == 'https' &&
        endpoint.port == 443 &&
        providerEndpoint &&
        endpoint.userInfo.isEmpty &&
        endpoint.query.isEmpty &&
        endpoint.fragment.isEmpty &&
        schemaVersion == currentSchemaVersion;
  }

  Map<String, Object?> toJson() {
    if (!isValid) throw ArgumentError.value(this, 'config', 'Invalid BYOK config');
    return {
      'provider': providerId.name,
      'model': model,
      'endpoint': endpoint.toString(),
      'schemaVersion': schemaVersion,
    };
  }

  static ByokAiConfig? tryFromJson(Object? value) {
    if (value is! Map) return null;
    final providerName = value['provider'];
    AiProviderId? provider;
    for (final candidate in AiProviderId.values) {
      if (candidate.name == providerName) {
        provider = candidate;
        break;
      }
    }
    final model = value['model'];
    final endpointText = value['endpoint'];
    final schemaVersion = value['schemaVersion'];
    if (provider == null || model is! String || endpointText is! String) {
      return null;
    }
    if (schemaVersion is! int) return null;
    final Uri endpoint;
    try {
      endpoint = Uri.parse(endpointText);
    } on FormatException {
      return null;
    }
    final config = ByokAiConfig(
      providerId: provider,
      model: model,
      endpoint: endpoint,
      schemaVersion: schemaVersion,
    );
    return config.isValid ? config : null;
  }
}

final class ByokAttachment {
  ByokAttachment({required this.name, required this.mimeType, required List<int> bytes})
    : bytes = List.unmodifiable(bytes);

  final String name;
  final String mimeType;
  final List<int> bytes;

  bool get hasValidBytes => bytes.every((byte) => byte >= 0 && byte <= 255);
}

final class ByokRequest {
  ByokRequest({
    required this.requestId,
    required this.workflowId,
    required this.systemText,
    required this.userText,
    required List<String> dataCategories,
    List<ByokAttachment> attachments = const [],
    this.maxOutputTokens = byokMaxOutputTokens,
  }) : dataCategories = List.unmodifiable(dataCategories),
       attachments = List.unmodifiable(attachments);

  static const Set<String> allowedAttachmentMimeTypes = {'image/jpeg', 'image/png', 'image/webp'};

  final String requestId;
  final AiWorkflowId workflowId;
  final String systemText;
  final String userText;
  final List<String> dataCategories;
  final List<ByokAttachment> attachments;
  final int maxOutputTokens;

  ByokRequestValidationError? get validationError {
    if (requestId.trim().isEmpty) {
      return ByokRequestValidationError.missingRequestId;
    }
    if (utf8.encode(systemText).length + utf8.encode(userText).length > byokMaxTextBytes) {
      return ByokRequestValidationError.textTooLarge;
    }
    if (attachments.length > byokMaxAttachments) {
      return ByokRequestValidationError.tooManyAttachments;
    }
    for (final attachment in attachments) {
      if (!allowedAttachmentMimeTypes.contains(attachment.mimeType)) {
        return ByokRequestValidationError.unsupportedAttachmentType;
      }
      if (attachment.bytes.length > byokMaxAttachmentBytes) {
        return ByokRequestValidationError.attachmentTooLarge;
      }
      if (!attachment.hasValidBytes) {
        return ByokRequestValidationError.invalidAttachmentBytes;
      }
    }
    return null;
  }
}

final class ByokPreview {
  ByokPreview({
    required this.requestId,
    required this.config,
    required this.endpoint,
    required this.request,
    required this.requestHash,
    required this.estimatedBytes,
    required this.estimatedTokens,
    List<int> requestBodyBytes = const [],
  }) : requestBodyBytes = List.unmodifiable(requestBodyBytes);

  final String requestId;
  final ByokAiConfig config;
  final Uri endpoint;
  final ByokRequest request;
  final String requestHash;
  final int estimatedBytes;
  final int estimatedTokens;
  final List<int> requestBodyBytes;
}

final class ByokPreviewException implements Exception {
  const ByokPreviewException(this.kind);

  final ByokFailureKind kind;

  @override
  String toString() => 'ByokPreviewException(${kind.name})';
}

sealed class ByokResult {
  const ByokResult();
}

final class ByokSuccess extends ByokResult {
  const ByokSuccess(this.text);

  final String text;
}

final class ByokCancelled extends ByokResult {
  const ByokCancelled();
}

enum ByokFailureKind {
  disabled,
  unsupportedPlatform,
  missingCredential,
  invalidCredential,
  invalidConfiguration,
  configurationChanged,
  invalidRequest,
  requestTooLarge,
  cancelled,
  offline,
  timeout,
  authentication,
  permission,
  rateLimited,
  modelUnavailable,
  blocked,
  incompleteResponse,
  providerUnavailable,
  invalidProviderResponse,
  responseTooLarge,
  storageFailure,
  credentialProviderMismatch,
  unknown,
}

final class ByokFailure extends ByokResult {
  const ByokFailure(this.kind, {this.httpStatus});

  final ByokFailureKind kind;
  final int? httpStatus;
}
