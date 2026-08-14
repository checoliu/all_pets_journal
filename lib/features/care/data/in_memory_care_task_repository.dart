import '../../../models/care_task.dart';
import 'care_task_repository.dart';

class InMemoryCareTaskRepository implements MutableCareTaskRepository {
  InMemoryCareTaskRepository([Iterable<CareTask> seed = const []])
    : _tasks = {for (final task in seed) task.id: task};

  final Map<String, CareTask> _tasks;

  @override
  List<CareTask> getAll() => List.unmodifiable(_tasks.values);

  @override
  CareTask? getById(String id) => _tasks[id];

  @override
  void upsert(CareTask task) {
    _tasks[task.id] = task;
  }

  @override
  bool addIfAbsent(CareTask task) {
    if (_tasks.containsKey(task.id)) {
      return false;
    }
    _tasks[task.id] = task;
    return true;
  }

  @override
  Stream<List<CareTask>> watchAll() async* {
    yield getAll();
  }

  @override
  Future<CareTask?> fetchById(String id) async => getById(id);
  @override
  Future<CareTask> create(CareTask task) async {
    addIfAbsent(task);
    return _tasks[task.id]!;
  }

  @override
  Future<List<CareTask>> pendingByPet(String petId) async => getAll()
      .where(
        (item) =>
            item.petId == petId &&
            (item.status == CareTaskStatus.pending ||
                item.status == CareTaskStatus.overdue),
      )
      .toList();
  @override
  Future<List<CareTask>> dueBefore(DateTime until) async => getAll()
      .where(
        (item) =>
            item.dueAt != null &&
            item.dueAt!.isBefore(until) &&
            (item.status == CareTaskStatus.pending ||
                item.status == CareTaskStatus.overdue),
      )
      .toList();
}
