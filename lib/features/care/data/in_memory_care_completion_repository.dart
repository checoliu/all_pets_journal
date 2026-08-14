import '../../../models/care_completion.dart';
import 'care_completion_repository.dart';

class InMemoryCareCompletionRepository
    implements MutableCareCompletionRepository {
  InMemoryCareCompletionRepository([Iterable<CareCompletion> seed = const []])
    : _completions = {for (final completion in seed) completion.id: completion};

  final Map<String, CareCompletion> _completions;

  @override
  List<CareCompletion> getAll() => List.unmodifiable(_completions.values);

  @override
  List<CareCompletion> getByTaskId(String taskId) => List.unmodifiable(
    _completions.values.where((completion) => completion.taskId == taskId),
  );

  @override
  bool addIfAbsent(CareCompletion completion) {
    if (_completions.containsKey(completion.id)) {
      return false;
    }
    _completions[completion.id] = completion;
    return true;
  }

  @override
  void upsert(CareCompletion completion) {
    _completions[completion.id] = completion;
  }

  @override
  Stream<List<CareCompletion>> watchAll() async* {
    yield getAll();
  }

  @override
  Future<CareCompletion?> byTask(String taskId) async {
    final values = getByTaskId(taskId);
    return values.isEmpty ? null : values.first;
  }

  @override
  Future<CareCompletion?> byIdempotencyKey(String key) async {
    for (final value in _completions.values) {
      if (value.idempotencyKey == key) return value;
    }
    return null;
  }

  @override
  Future<List<CareCompletion>> byPetAndRange(
    String petId,
    DateTime start,
    DateTime end,
  ) async => getAll()
      .where(
        (item) =>
            item.petId == petId &&
            !item.completedAt.isBefore(start) &&
            item.completedAt.isBefore(end),
      )
      .toList();
}
