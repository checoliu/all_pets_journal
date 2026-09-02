/// Boundary for a future platform-backed credential store.
///
/// No implementation is registered in the current local-only App. In
/// particular, refresh credentials must never be stored in Drift preferences or
/// plain text files.
abstract interface class SecureCredentialStore {
  Future<String?> readRefreshCredential();

  Future<void> writeRefreshCredential(String credential);

  Future<void> clearRefreshCredential();
}
