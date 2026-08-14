class CareCompletion {
  CareCompletion({
    required this.id,
    required this.taskId,
    required this.petId,
    String? completedByLocalActorId,
    String? completedBy,
    required this.completedAt,
    this.note,
    this.linkedRecordId,
    this.overrideReason,
    String? idempotencyKey,
    DateTime? createdAt,
  }) : completedByLocalActorId =
           completedByLocalActorId ?? completedBy ?? 'local-demo-actor',
       idempotencyKey = idempotencyKey ?? 'completion:$id',
       createdAt = (createdAt ?? completedAt).toLocal();

  final String id;
  final String taskId;
  final String petId;
  final String completedByLocalActorId;
  final DateTime completedAt;
  final String? note;
  final String? linkedRecordId;
  final String? overrideReason;
  final String idempotencyKey;
  final DateTime createdAt;

  String get completedBy => '我';

  CareCompletion copyWith({String? linkedRecordId}) {
    return CareCompletion(
      id: id,
      taskId: taskId,
      petId: petId,
      completedByLocalActorId: completedByLocalActorId,
      completedAt: completedAt,
      note: note,
      linkedRecordId: linkedRecordId ?? this.linkedRecordId,
      overrideReason: overrideReason,
      idempotencyKey: idempotencyKey,
      createdAt: createdAt,
    );
  }
}
