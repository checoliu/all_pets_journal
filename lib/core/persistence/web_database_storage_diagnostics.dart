enum WebDatabaseStorageKind {
  unknown,
  opfsShared,
  opfsLocks,
  sharedIndexedDb,
  unsafeIndexedDb,
  inMemory,
}

class WebDatabaseStorageDiagnostics {
  WebDatabaseStorageKind _kind = WebDatabaseStorageKind.unknown;
  Set<String> _missingFeatures = const {};

  WebDatabaseStorageKind get kind => _kind;

  Set<String> get missingFeatures => _missingFeatures;

  bool get isInMemory => _kind == WebDatabaseStorageKind.inMemory;

  bool get hasMultiTabRisk => _kind == WebDatabaseStorageKind.unsafeIndexedDb;

  void record({
    required String implementationName,
    Iterable<String> missingFeatures = const [],
  }) {
    _kind = WebDatabaseStorageKind.values.firstWhere(
      (value) => value.name == implementationName,
      orElse: () => WebDatabaseStorageKind.unknown,
    );
    _missingFeatures = Set.unmodifiable(missingFeatures);
  }

  void reset() {
    _kind = WebDatabaseStorageKind.unknown;
    _missingFeatures = const {};
  }
}

final webDatabaseStorageDiagnostics = WebDatabaseStorageDiagnostics();
