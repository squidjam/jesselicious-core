import 'package:jesselicious/services/byok_credential_store.dart';
import 'package:jesselicious/services/byok_ai_types.dart';

final class FakeByokCredentialStore implements ByokCredentialStore {
  String? _credential;
  AiProviderId? _providerId;
  int saveCalls = 0;
  int readCalls = 0;
  int deleteCalls = 0;
  int hasCredentialCalls = 0;
  CredentialStoreError? nextSaveError;
  CredentialStoreError? nextReadError;
  CredentialStoreError? nextDeleteError;
  CredentialStoreError? nextHasCredentialError;

  @override
  Future<CredentialStoreResult<void>> save(
    String key, {
    AiProviderId providerId = AiProviderId.gemini,
  }) async {
    saveCalls++;
    final error = nextSaveError;
    nextSaveError = null;
    if (error != null) return CredentialStoreFailure(error);
    if (key.trim().isEmpty || key.trim() != key || RegExp(r'\s').hasMatch(key)) {
      return const CredentialStoreFailure(CredentialStoreError.invalidCredential);
    }
    _credential = key;
    _providerId = providerId;
    return const CredentialStoreSuccess(null);
  }

  @override
  Future<CredentialStoreResult<String?>> read({AiProviderId providerId = AiProviderId.gemini}) async {
    readCalls++;
    final error = nextReadError;
    nextReadError = null;
    if (error != null) return CredentialStoreFailure(error);
    if (_credential != null && _providerId != providerId) {
      return const CredentialStoreFailure(CredentialStoreError.providerMismatch);
    }
    return CredentialStoreSuccess(_credential);
  }

  @override
  Future<CredentialStoreResult<void>> delete() async {
    deleteCalls++;
    final error = nextDeleteError;
    nextDeleteError = null;
    if (error != null) return CredentialStoreFailure(error);
    _credential = null;
    _providerId = null;
    return const CredentialStoreSuccess(null);
  }

  @override
  Future<CredentialStoreResult<bool>> hasCredential({AiProviderId providerId = AiProviderId.gemini}) async {
    hasCredentialCalls++;
    final error = nextHasCredentialError;
    nextHasCredentialError = null;
    if (error != null) return CredentialStoreFailure(error);
    return CredentialStoreSuccess(_credential != null && _providerId == providerId);
  }

  void resetCallCounts() {
    saveCalls = 0;
    readCalls = 0;
    deleteCalls = 0;
    hasCredentialCalls = 0;
  }
}
