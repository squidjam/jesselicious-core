import 'dart:async';
import 'dart:collection';

import 'package:http/http.dart' as http;

import 'byok_ai_types.dart';

final class ByokCancellationToken {
  final Completer<void> _cancelled = Completer<void>();

  bool get isCancelled => _cancelled.isCompleted;

  Future<void> get whenCancelled => _cancelled.future;

  void cancel() {
    if (!_cancelled.isCompleted) _cancelled.complete();
  }
}

final class ByokProviderRequest {
  ByokProviderRequest({
    required this.method,
    required this.uri,
    required List<int> bodyBytes,
    this.credentialAuth = ByokCredentialAuth.googleApiKey,
  }) : bodyBytes = UnmodifiableListView(List<int>.of(bodyBytes));

  final String method;
  final Uri uri;
  final List<int> bodyBytes;
  final ByokCredentialAuth credentialAuth;

  @override
  String toString() => 'ByokProviderRequest($method ${uri.host}${uri.path}, ${bodyBytes.length} bytes)';
}

enum ByokCredentialAuth { googleApiKey, bearerToken, anthropicApiKey }

const String byokAnthropicApiVersion = '2023-06-01';

sealed class ByokTransportResult {
  const ByokTransportResult();
}

final class ByokTransportResponse extends ByokTransportResult {
  ByokTransportResponse({required this.statusCode, required List<int> bodyBytes})
    : bodyBytes = UnmodifiableListView(List<int>.of(bodyBytes));

  final int statusCode;
  final List<int> bodyBytes;
}

final class ByokTransportFailure extends ByokTransportResult {
  const ByokTransportFailure(this.kind);

  final ByokFailureKind kind;
}

abstract interface class ByokTransport {
  Future<ByokTransportResult> send(
    ByokProviderRequest request, {
    required String apiKey,
    required Duration timeout,
    ByokCancellationToken? cancellationToken,
  });
}

final class HttpByokTransport implements ByokTransport {
  HttpByokTransport({http.Client Function()? clientFactory})
    : _clientFactory = clientFactory ?? http.Client.new;

  final http.Client Function() _clientFactory;

  @override
  Future<ByokTransportResult> send(
    ByokProviderRequest request, {
    required String apiKey,
    required Duration timeout,
    ByokCancellationToken? cancellationToken,
  }) async {
    if (!_isApprovedUri(request)) {
      return const ByokTransportFailure(ByokFailureKind.invalidConfiguration);
    }
    if (request.bodyBytes.length > byokMaxSerializedRequestBytes) {
      return const ByokTransportFailure(ByokFailureKind.requestTooLarge);
    }
    if (apiKey.isEmpty || apiKey.trim() != apiKey || RegExp(r'\s').hasMatch(apiKey)) {
      return const ByokTransportFailure(ByokFailureKind.invalidCredential);
    }
    if (cancellationToken?.isCancelled == true) {
      return const ByokTransportFailure(ByokFailureKind.cancelled);
    }
    if (timeout <= Duration.zero) {
      return const ByokTransportFailure(ByokFailureKind.timeout);
    }

    final abortRequest = Completer<void>();
    final timedOut = Completer<ByokTransportResult>();
    final cancelled = Completer<ByokTransportResult>();
    http.Client? client;
    var didTimeout = false;

    void abort() {
      if (!abortRequest.isCompleted) abortRequest.complete();
      try {
        client?.close();
      } catch (_) {
        // Do not leak transport errors or request details through diagnostics.
      }
    }

    final timeoutTimer = Timer(timeout, () {
      didTimeout = true;
      abort();
      if (!timedOut.isCompleted) {
        timedOut.complete(const ByokTransportFailure(ByokFailureKind.timeout));
      }
    });
    if (cancellationToken != null) {
      unawaited(
        cancellationToken.whenCancelled.then((_) {
          abort();
          if (!cancelled.isCompleted) {
            cancelled.complete(const ByokTransportFailure(ByokFailureKind.cancelled));
          }
        }),
      );
    }

    final operation = _perform(
      request,
      apiKey: apiKey,
      abortTrigger: abortRequest.future,
      cancellationToken: cancellationToken,
      setClient: (value) => client = value,
      closeClient: () {
        try {
          client?.close();
        } catch (_) {
          // Close failures are intentionally not surfaced with request details.
        }
      },
      abort: abort,
    );
    final candidates = <Future<ByokTransportResult>>[operation, timedOut.future];
    if (cancellationToken != null) candidates.add(cancelled.future);

    try {
      return await Future.any(candidates);
    } catch (_) {
      if (cancellationToken?.isCancelled == true) {
        return const ByokTransportFailure(ByokFailureKind.cancelled);
      }
      if (didTimeout) return const ByokTransportFailure(ByokFailureKind.timeout);
      return const ByokTransportFailure(ByokFailureKind.offline);
    } finally {
      timeoutTimer.cancel();
    }
  }

  Future<ByokTransportResult> _perform(
    ByokProviderRequest request, {
    required String apiKey,
    required Future<void> abortTrigger,
    required ByokCancellationToken? cancellationToken,
    required void Function(http.Client) setClient,
    required void Function() closeClient,
    required void Function() abort,
  }) async {
    if (cancellationToken?.isCancelled == true) {
      return const ByokTransportFailure(ByokFailureKind.cancelled);
    }
    final client = _clientFactory();
    setClient(client);
    try {
      final httpRequest = http.AbortableRequest(request.method, request.uri, abortTrigger: abortTrigger)
        ..followRedirects = false
        ..maxRedirects = 0
        ..headers['content-type'] = 'application/json; charset=utf-8'
        ..bodyBytes = request.bodyBytes;
      switch (request.credentialAuth) {
        case ByokCredentialAuth.googleApiKey:
          httpRequest.headers['x-goog-api-key'] = apiKey;
        case ByokCredentialAuth.bearerToken:
          httpRequest.headers['authorization'] = 'Bearer $apiKey';
        case ByokCredentialAuth.anthropicApiKey:
          httpRequest.headers['x-api-key'] = apiKey;
          httpRequest.headers['anthropic-version'] = byokAnthropicApiVersion;
      }
      final response = await client.send(httpRequest);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final subscription = response.stream.listen((_) {}, onError: (Object _) {});
        await subscription.cancel();
        return ByokTransportResponse(statusCode: response.statusCode, bodyBytes: const []);
      }
      if ((response.contentLength ?? 0) > byokMaxResponseBytes) {
        abort();
        return const ByokTransportFailure(ByokFailureKind.responseTooLarge);
      }

      final body = await _readBounded(response.stream, byokMaxResponseBytes);
      if (body == null) {
        abort();
        return const ByokTransportFailure(ByokFailureKind.responseTooLarge);
      }
      return ByokTransportResponse(statusCode: response.statusCode, bodyBytes: body);
    } catch (_) {
      if (cancellationToken?.isCancelled == true) {
        return const ByokTransportFailure(ByokFailureKind.cancelled);
      }
      return const ByokTransportFailure(ByokFailureKind.offline);
    } finally {
      closeClient();
    }
  }

  Future<List<int>?> _readBounded(Stream<List<int>> stream, int maxBytes) async {
    final bytes = <int>[];
    var size = 0;
    await for (final chunk in stream) {
      size += chunk.length;
      if (size > maxBytes) return null;
      bytes.addAll(chunk);
    }
    return bytes;
  }

  bool _isApprovedUri(ByokProviderRequest request) {
    final uri = request.uri;
    if (request.method != 'POST' ||
        !uri.isAbsolute ||
        uri.scheme != 'https' ||
        uri.port != 443 ||
        uri.userInfo.isNotEmpty ||
        uri.query.isNotEmpty ||
        uri.fragment.isNotEmpty) {
      return false;
    }
    return switch (request.credentialAuth) {
      ByokCredentialAuth.googleApiKey =>
        uri.host == 'generativelanguage.googleapis.com' &&
            uri.path.startsWith('/v1beta/models/') &&
            uri.path.endsWith(':generateContent'),
      ByokCredentialAuth.bearerToken => uri.host == 'api.openai.com' && uri.path == '/v1/chat/completions',
      ByokCredentialAuth.anthropicApiKey => uri.host == 'api.anthropic.com' && uri.path == '/v1/messages',
    };
  }
}
