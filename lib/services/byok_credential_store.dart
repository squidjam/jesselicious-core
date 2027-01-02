import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'byok_ai_types.dart';
import 'device_kind.dart';

const String byokCredentialStorageKey = 'jesselicious.byok.active_credential.v1';

enum CredentialStoreError { unsupportedPlatform, invalidCredential, providerMismatch, storageFailure }

sealed class CredentialStoreResult<T> {
  const CredentialStoreResult();
}

final class CredentialStoreSuccess<T> extends CredentialStoreResult<T> {
  const CredentialStoreSuccess(this.value);

  final T value;
}

final class CredentialStoreFailure<T> extends CredentialStoreResult<T> {
  const CredentialStoreFailure(this.error);

  final CredentialStoreError error;
}

abstract interface class ByokCredentialStore {
  Future<CredentialStoreResult<void>> save(String key, {AiProviderId providerId = AiProviderId.gemini});

  Future<CredentialStoreResult<String?>> read({AiProviderId providerId = AiProviderId.gemini});

  Future<CredentialStoreResult<void>> delete();

  Future<CredentialStoreResult<bool>> hasCredential({AiProviderId providerId = AiProviderId.gemini});
}

abstract interface class ByokSecureStorageBackend {
  Future<void> write(String key, String value);

  Future<String?> read(String key);

  Future<void> delete(String key);

  Future<bool> containsKey(String key);
}

final class SecureByokCredentialStore implements ByokCredentialStore {
  SecureByokCredentialStore({ByokSecureStorageBackend? backend, Future<bool> Function()? isSupported})
    : _backend = backend ?? FlutterSecureStorageBackend(),
      _isSupported = isSupported ?? _supportsCurrentPlatform;

  final ByokSecureStorageBackend _backend;
  final Future<bool> Function() _isSupported;

  @override
  Future<CredentialStoreResult<void>> save(String key, {AiProviderId providerId = AiProviderId.gemini}) {
    if (key.trim().isEmpty || key.trim() != key || RegExp(r'\s').hasMatch(key)) {
      return Future.value(const CredentialStoreFailure(CredentialStoreError.invalidCredential));
    }
    final record = jsonEncode({'provider': providerId.name, 'key': key});
    return _run<void>(() => _backend.write(byokCredentialStorageKey, record));
  }

  @override
  Future<CredentialStoreResult<String?>> read({AiProviderId providerId = AiProviderId.gemini}) async {
    final stored = await _run<String?>(() => _backend.read(byokCredentialStorageKey));
    if (stored is CredentialStoreFailure<String?>) return stored;
    final value = (stored as CredentialStoreSuccess<String?>).value;
    if (value == null) return const CredentialStoreSuccess(null);

    final Object? decoded;
    try {
      decoded = jsonDecode(value);
    } on FormatException {
      if (providerId == AiProviderId.gemini) return CredentialStoreSuccess(value);
      return const CredentialStoreFailure(CredentialStoreError.providerMismatch);
    }
    if (decoded is! Map) {
      if (providerId == AiProviderId.gemini) return CredentialStoreSuccess(value);
      return const CredentialStoreFailure(CredentialStoreError.providerMismatch);
    }
    final storedProvider = decoded['provider'];
    final key = decoded['key'];
    final matches = storedProvider == providerId.name;
    if (key is! String || key.isEmpty) {
      return const CredentialStoreFailure(CredentialStoreError.storageFailure);
    }
    if (!matches) return const CredentialStoreFailure(CredentialStoreError.providerMismatch);
    return CredentialStoreSuccess(key);
  }

  @override
  Future<CredentialStoreResult<void>> delete() => _run<void>(() => _backend.delete(byokCredentialStorageKey));

  @override
  Future<CredentialStoreResult<bool>> hasCredential({AiProviderId providerId = AiProviderId.gemini}) async {
    final result = await read(providerId: providerId);
    if (result is CredentialStoreSuccess<String?>) return CredentialStoreSuccess(result.value != null);
    final error = (result as CredentialStoreFailure<String?>).error;
    if (error == CredentialStoreError.providerMismatch) return const CredentialStoreSuccess(false);
    return CredentialStoreFailure(error);
  }

  Future<CredentialStoreResult<T>> _run<T>(Future<T> Function() action) async {
    try {
      if (!await _isSupported()) {
        return const CredentialStoreFailure(CredentialStoreError.unsupportedPlatform);
      }
      return CredentialStoreSuccess(await action());
    } catch (_) {
      return const CredentialStoreFailure(CredentialStoreError.storageFailure);
    }
  }

  static Future<bool> _supportsCurrentPlatform() async {
    if (kIsWeb) return false;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return !await DeviceKind.isWatch();
      case TargetPlatform.iOS:
        return true;
      default:
        return false;
    }
  }
}

final class FlutterSecureStorageBackend implements ByokSecureStorageBackend {
  FlutterSecureStorageBackend({FlutterSecureStorage? storage}) : _storage = storage ?? _storageWithOptions;

  static const FlutterSecureStorage _storageWithOptions = FlutterSecureStorage(
    aOptions: AndroidOptions(
      storageNamespace: 'jesselicious_byok_v1',
      resetOnError: false,
      migrateOnAlgorithmChange: true,
      migrateWithBackup: false,
    ),
    iOptions: IOSOptions(
      accountName: 'com.jesselicious.byok',
      accessibility: KeychainAccessibility.unlocked_this_device,
      synchronizable: false,
      groupId: null,
      useSecureEnclave: false,
    ),
  );

  final FlutterSecureStorage _storage;

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<bool> containsKey(String key) => _storage.containsKey(key: key);
}
