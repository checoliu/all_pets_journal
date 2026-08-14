import '../../../models/care_task.dart';

abstract interface class CareTaskRepository {
  List<CareTask> getAll();

  CareTask? getById(String id);

  Stream<List<CareTask>> watchAll();

  Future<CareTask?> fetchById(String id);

  Future<CareTask> create(CareTask task);

  Future<List<CareTask>> pendingByPet(String petId);

  Future<List<CareTask>> dueBefore(DateTime until);
}

/// 仅供内存回归夹具；生产终态变更必须经过领域事务。
abstract interface class MutableCareTaskRepository
    implements CareTaskRepository {
  void upsert(CareTask task);

  bool addIfAbsent(CareTask task);
}
