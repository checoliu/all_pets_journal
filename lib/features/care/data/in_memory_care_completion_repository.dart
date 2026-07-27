import '../../../models/care_completion.dart';
import 'care_completion_repository.dart';

class InMemoryCareCompletionRepository implements CareCompletionRepository {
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
}
