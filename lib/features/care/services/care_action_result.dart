import '../../../models/care_completion.dart';

enum CareActionOutcome {
  completed,
  skipped,
  duplicateWarning,
  overrideReasonRequired,
  validationError,
  alreadyResolved,
  notFound,
  busy,
}

class DuplicateCareWarning {
  const DuplicateCareWarning({
    required this.ruleLabel,
    required this.lastCompletion,
  });

  final String ruleLabel;
  final CareCompletion lastCompletion;
}

class CareActionResult {
  const CareActionResult({
    required this.outcome,
    required this.message,
    this.warning,
    this.completion,
    this.nextTaskCreated = false,
  });

  final CareActionOutcome outcome;
  final String message;
  final DuplicateCareWarning? warning;
  final CareCompletion? completion;
  final bool nextTaskCreated;

  bool get isSuccess =>
      outcome == CareActionOutcome.completed ||
      outcome == CareActionOutcome.skipped;
}
