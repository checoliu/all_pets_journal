enum PersistenceDiagnosticCode {
  unknownPetSpecies,
  unknownPetGender,
  unknownManagementMode,
  unknownWeightUnit,
  unknownWeightUnitPreference,
  invalidSpeciesDetails,
  unsupportedSpeciesDetailsVersion,
}

class PersistenceDiagnostic {
  const PersistenceDiagnostic({
    required this.code,
    required this.entityType,
    required this.entityId,
  });

  final PersistenceDiagnosticCode code;
  final String entityType;
  final String entityId;
}

typedef PersistenceDiagnosticSink =
    void Function(PersistenceDiagnostic diagnostic);

void ignorePersistenceDiagnostic(PersistenceDiagnostic diagnostic) {}
