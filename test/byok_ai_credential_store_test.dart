import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jesselicious/services/byok_ai_service.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/byok_credential_store.dart';
import 'package:jesselicious/widgets/byok_ai_scope.dart';

import 'support/fake_byok_credential_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SecureByokCredentialStore', () {
    late _MemoryBackend backend;
    late SecureByokCredentialStore store;

    setUp(() {
      backend = _MemoryBackend();
      store = SecureByokCredentialStore(backend: backend, isSupported: () async => true);
    });

    test('stores one key and exposes only typed lifecycle results', () async {
      const credential = 'test-only-key-value';

      final saved = await store.save(credential);
      final hasCredential = await store.hasCredential();
      final read = await store.read();

      expect(saved, isA<CredentialStoreSuccess<void>>());
      expect((hasCredential as CredentialStoreSuccess<bool>).value, isTrue);
      expect((read as CredentialStoreSuccess<String?>).value == credential, isTrue);
      expect(backend.keysWritten, [byokCredentialStorageKey]);

      final deleted = await store.delete();
      expect(deleted, isA<CredentialStoreSuccess<void>>());
      expect(backend.values, isEmpty);
    });

    test('live plugin adapter round-trips through the package mock platform', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final pluginStore = SecureByokCredentialStore(isSupported: () async => true);

      final saved = await pluginStore.save('test-only-plugin-key');
      final read = await pluginStore.read();
      final deleted = await pluginStore.delete();

      expect(saved, isA<CredentialStoreSuccess<void>>());
      expect((read as CredentialStoreSuccess<String?>).value == 'test-only-plugin-key', isTrue);
      expect(deleted, isA<CredentialStoreSuccess<void>>());
    });

    test('credential records are provider-bound and legacy raw keys remain Gemini-only', () async {
      final saved = await store.save('openai-test-key', providerId: AiProviderId.openAi);
      final openAiRead = await store.read(providerId: AiProviderId.openAi);
      final geminiRead = await store.read(providerId: AiProviderId.gemini);
      expect(saved, isA<CredentialStoreSuccess<void>>());
      expect((openAiRead as CredentialStoreSuccess<String?>).value, 'openai-test-key');
      expect((geminiRead as CredentialStoreFailure<String?>).error, CredentialStoreError.providerMismatch);

      backend.values[byokCredentialStorageKey] = 'legacy-gemini-key';
      final legacyGemini = await store.read(providerId: AiProviderId.gemini);
      final legacyOpenAi = await store.read(providerId: AiProviderId.openAi);
      expect((legacyGemini as CredentialStoreSuccess<String?>).value, 'legacy-gemini-key');
      expect((legacyOpenAi as CredentialStoreFailure<String?>).error, CredentialStoreError.providerMismatch);
    });

    test('rejects blank and whitespace-containing keys without storing them', () async {
      final blank = await store.save('  ');
      final spaced = await store.save('not a key');

      expect((blank as CredentialStoreFailure<void>).error, CredentialStoreError.invalidCredential);
      expect((spaced as CredentialStoreFailure<void>).error, CredentialStoreError.invalidCredential);
      expect(backend.values, isEmpty);
    });

    test('maps backend exceptions to a non-sensitive typed failure', () async {
      backend.writeFailure = StateError('test-only secret-bearing backend detail');

      final result = await store.save('test-only-key-value');

      expect((result as CredentialStoreFailure<void>).error, CredentialStoreError.storageFailure);
      expect(result.toString(), isNot(contains('test-only secret-bearing backend detail')));
    });

    test('does not contact the backend on unsupported platforms', () async {
      final unsupported = SecureByokCredentialStore(backend: backend, isSupported: () async => false);

      final result = await unsupported.hasCredential();

      expect((result as CredentialStoreFailure<bool>).error, CredentialStoreError.unsupportedPlatform);
      expect(backend.operationCount, 0);
    });
  });

  testWidgets('service is retrieved through the scope and delegates to its fake', (tester) async {
    final credentials = FakeByokCredentialStore();
    final service = ByokAiService(credentials: credentials);
    ByokAiService? found;

    await tester.pumpWidget(
      ByokAiScope(
        service: service,
        child: Builder(
          builder: (context) {
            found = ByokAiScope.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(identical(found, service), isTrue);
    expect(await service.saveCredential('test-only-key-value'), isA<CredentialStoreSuccess<void>>());
    final read = await service.readCredential();
    expect((read as CredentialStoreSuccess<String?>).value == 'test-only-key-value', isTrue);

    credentials.nextDeleteError = CredentialStoreError.storageFailure;
    final deletion = await service.removeCredential();
    expect((deletion as CredentialStoreFailure<void>).error, CredentialStoreError.storageFailure);
    expect((await service.hasCredential() as CredentialStoreSuccess<bool>).value, isTrue);
  });
}

final class _MemoryBackend implements ByokSecureStorageBackend {
  final Map<String, String> values = {};
  final List<String> keysWritten = [];
  Object? writeFailure;
  int operationCount = 0;

  @override
  Future<bool> containsKey(String key) async {
    operationCount++;
    return values.containsKey(key);
  }

  @override
  Future<void> delete(String key) async {
    operationCount++;
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async {
    operationCount++;
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    operationCount++;
    if (writeFailure case final failure?) throw failure;
    keysWritten.add(key);
    values[key] = value;
  }
}
