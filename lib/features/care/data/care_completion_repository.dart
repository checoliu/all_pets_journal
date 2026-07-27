import '../../../models/care_completion.dart';

abstract interface class CareCompletionRepository {
  List<CareCompletion> getAll();

  List<CareCompletion> getByTaskId(String taskId);

  bool addIfAbsent(CareCompletion completion);

  void upsert(CareCompletion completion);
}
