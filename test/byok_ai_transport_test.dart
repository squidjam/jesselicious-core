import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jesselicious/services/byok_ai_transport.dart';
import 'package:jesselicious/services/byok_ai_types.dart';

void main() {
  final request = ByokProviderRequest(
    method: 'POST',
    uri: Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-test:generateContent'),
    bodyBytes: utf8.encode('{"contents":[]}'),
  );

  test('sends only to Gemini, puts the key in a header, and disables redirects', () async {
    http.BaseRequest? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response('{"ok":true}', 200);
    });
    final transport = HttpByokTransport(clientFactory: () => client);

    final result = await transport.send(
      request,
      apiKey: 'test-only-secret',
      timeout: const Duration(seconds: 2),
    );

    expect(result, isA<ByokTransportResponse>());
    expect(captured!.url.host, 'generativelanguage.googleapis.com');
    expect(captured!.url.query, isEmpty);
    expect(captured!.headers['x-goog-api-key'], 'test-only-secret');
    expect(captured!.followRedirects, isFalse);
    expect(captured!.maxRedirects, 0);
    expect(request.toString(), isNot(contains('test-only-secret')));
  });

  test('sends OpenAI credentials only as bearer auth to the fixed OpenAI endpoint', () async {
    http.BaseRequest? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response('{"choices":[]}', 200);
    });
    final transport = HttpByokTransport(clientFactory: () => client);
    final openAiRequest = ByokProviderRequest(
      method: 'POST',
      uri: Uri.parse('https://api.openai.com/v1/chat/completions'),
      bodyBytes: utf8.encode('{}'),
      credentialAuth: ByokCredentialAuth.bearerToken,
    );

    final result = await transport.send(
      openAiRequest,
      apiKey: 'test-openai-key',
      timeout: const Duration(seconds: 2),
    );

    expect(result, isA<ByokTransportResponse>());
    expect(captured!.url.host, 'api.openai.com');
    expect(captured!.headers['authorization'], 'Bearer test-openai-key');
    expect(captured!.headers.containsKey('x-goog-api-key'), isFalse);
    expect(captured!.followRedirects, isFalse);
  });

  test('sends Anthropic API key and fixed version header only to Messages endpoint', () async {
    http.BaseRequest? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response('{"content":[]}', 200);
    });
    final transport = HttpByokTransport(clientFactory: () => client);
    final anthropicRequest = ByokProviderRequest(
      method: 'POST',
      uri: Uri.parse('https://api.anthropic.com/v1/messages'),
      bodyBytes: utf8.encode('{}'),
      credentialAuth: ByokCredentialAuth.anthropicApiKey,
    );

    final result = await transport.send(
      anthropicRequest,
      apiKey: 'test-anthropic-key',
      timeout: const Duration(seconds: 2),
    );

    expect(result, isA<ByokTransportResponse>());
    expect(captured!.url.host, 'api.anthropic.com');
    expect(captured!.url.path, '/v1/messages');
    expect(captured!.url.query, isEmpty);
    expect(captured!.headers['x-api-key'], 'test-anthropic-key');
    expect(captured!.headers['anthropic-version'], '2023-06-01');
    expect(captured!.headers.containsKey('authorization'), isFalse);
    expect(captured!.headers.containsKey('x-goog-api-key'), isFalse);
    expect(captured!.followRedirects, isFalse);
    expect(anthropicRequest.toString(), isNot(contains('test-anthropic-key')));
  });

  test('rejects unapproved hosts and oversized request bodies before creating a client', () async {
    var clientCreated = false;
    final transport = HttpByokTransport(
      clientFactory: () {
        clientCreated = true;
        return MockClient((_) async => http.Response('', 200));
      },
    );
    final foreign = ByokProviderRequest(
      method: 'POST',
      uri: Uri.parse('https://example.com/v1beta/models/test:generateContent'),
      bodyBytes: const [],
    );
    final oversized = ByokProviderRequest(
      method: 'POST',
      uri: request.uri,
      bodyBytes: List.filled(byokMaxSerializedRequestBytes + 1, 0),
    );
    final mismatchedProviderAuth = ByokProviderRequest(
      method: 'POST',
      uri: Uri.parse('https://example.com/v1/chat/completions'),
      bodyBytes: const [],
      credentialAuth: ByokCredentialAuth.bearerToken,
    );
    final anthropicWrongHost = ByokProviderRequest(
      method: 'POST',
      uri: Uri.parse('https://api.anthropic.com.attacker.example/v1/messages'),
      bodyBytes: const [],
      credentialAuth: ByokCredentialAuth.anthropicApiKey,
    );

    final hostFailure = await transport.send(foreign, apiKey: 'key', timeout: const Duration(seconds: 1));
    final sizeFailure = await transport.send(oversized, apiKey: 'key', timeout: const Duration(seconds: 1));
    final providerHostFailure = await transport.send(
      mismatchedProviderAuth,
      apiKey: 'key',
      timeout: const Duration(seconds: 1),
    );
    final anthropicHostFailure = await transport.send(
      anthropicWrongHost,
      apiKey: 'key',
      timeout: const Duration(seconds: 1),
    );

    expect((hostFailure as ByokTransportFailure).kind, ByokFailureKind.invalidConfiguration);
    expect((sizeFailure as ByokTransportFailure).kind, ByokFailureKind.requestTooLarge);
    expect((providerHostFailure as ByokTransportFailure).kind, ByokFailureKind.invalidConfiguration);
    expect((anthropicHostFailure as ByokTransportFailure).kind, ByokFailureKind.invalidConfiguration);
    expect(clientCreated, isFalse);
  });

  test('bounds response accumulation', () async {
    final client = MockClient(
      (_) async => http.Response.bytes(List.filled(byokMaxResponseBytes + 1, 1), 200),
    );
    final transport = HttpByokTransport(clientFactory: () => client);

    final result = await transport.send(
      request,
      apiKey: 'test-only-key',
      timeout: const Duration(seconds: 2),
    );

    expect((result as ByokTransportFailure).kind, ByokFailureKind.responseTooLarge);
  });

  test('cancellation aborts an in-flight HTTP request and closes its client', () async {
    final token = ByokCancellationToken();
    final client = _PendingClient();
    final transport = HttpByokTransport(clientFactory: () => client);

    final resultFuture = transport.send(
      request,
      apiKey: 'test-only-key',
      timeout: const Duration(seconds: 5),
      cancellationToken: token,
    );
    await Future<void>.delayed(Duration.zero);
    token.cancel();
    final result = await resultFuture;

    expect(
      result,
      isA<ByokTransportFailure>().having((failure) => failure.kind, 'kind', ByokFailureKind.cancelled),
    );
    expect(client.captured, isA<http.AbortableRequest>());
    await (client.captured as http.AbortableRequest).abortTrigger;
    expect(client.closed, isTrue);
  });

  test('timeout is typed and does not retry', () async {
    final pendingResponse = Completer<http.Response>();
    final transport = HttpByokTransport(clientFactory: () => MockClient((_) => pendingResponse.future));

    final result = await transport.send(
      request,
      apiKey: 'test-only-key',
      timeout: const Duration(milliseconds: 10),
    );

    expect((result as ByokTransportFailure).kind, ByokFailureKind.timeout);
  });
}

final class _PendingClient extends http.BaseClient {
  final Completer<http.StreamedResponse> _pendingResponse = Completer<http.StreamedResponse>();
  http.BaseRequest? captured;
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    captured = request;
    return _pendingResponse.future;
  }

  @override
  void close() => closed = true;
}
