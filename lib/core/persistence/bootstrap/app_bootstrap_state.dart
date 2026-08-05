enum AppBootstrapStatus { loading, ready, empty, recoveryRequired, fatalError }

class AppBootstrapState {
  const AppBootstrapState({
    required this.status,
    this.message,
    this.recoveryAttempts = 0,
    this.diagnosticBackupPath,
    this.webBackupUnavailable = false,
  });

  const AppBootstrapState.loading() : this(status: AppBootstrapStatus.loading);

  const AppBootstrapState.ready() : this(status: AppBootstrapStatus.ready);

  const AppBootstrapState.empty() : this(status: AppBootstrapStatus.empty);

  final AppBootstrapStatus status;
  final String? message;
  final int recoveryAttempts;
  final String? diagnosticBackupPath;
  final bool webBackupUnavailable;

  bool get canBuildPetPages => status == AppBootstrapStatus.ready;
}
