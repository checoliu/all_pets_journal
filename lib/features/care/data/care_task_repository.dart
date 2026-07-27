import '../../../models/care_task.dart';

abstract interface class CareTaskRepository {
  List<CareTask> getAll();

  CareTask? getById(String id);

  void upsert(CareTask task);

  bool addIfAbsent(CareTask task);
}
