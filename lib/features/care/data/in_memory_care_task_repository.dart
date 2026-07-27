import '../../../models/care_task.dart';
import 'care_task_repository.dart';

class InMemoryCareTaskRepository implements CareTaskRepository {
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
}
