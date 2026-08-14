import '../../../models/care_completion.dart';

abstract interface class CareCompletionRepository {
  List<CareCompletion> getAll();

  List<CareCompletion> getByTaskId(String taskId);

  Stream<List<CareCompletion>> watchAll();

  Future<CareCompletion?> byTask(String taskId);

  Future<CareCompletion?> byIdempotencyKey(String key);

  Future<List<CareCompletion>> byPetAndRange(
    String petId,
    DateTime start,
    DateTime end,
  );
}

/// 仅供内存回归夹具；生产 Completion 的公开契约只读。
abstract interface class MutableCareCompletionRepository
    implements CareCompletionRepository {
  bool addIfAbsent(CareCompletion completion);

  void upsert(CareCompletion completion);
}
