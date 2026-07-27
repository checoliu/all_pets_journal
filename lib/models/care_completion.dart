class CareCompletion {
  const CareCompletion({
    required this.id,
    required this.taskId,
    required this.petId,
    required this.completedBy,
    required this.completedAt,
    this.note,
    this.linkedRecordId,
    this.overrideReason,
  });

  final String id;
  final String taskId;
  final String petId;

  /// 第一版显示“我”；后续可替换为 caregiverId，不需要共享账号密码。
  final String completedBy;
  final DateTime completedAt;
  final String? note;
  final String? linkedRecordId;
  final String? overrideReason;

  CareCompletion copyWith({String? linkedRecordId}) {
    return CareCompletion(
      id: id,
      taskId: taskId,
      petId: petId,
      completedBy: completedBy,
      completedAt: completedAt,
      note: note,
      linkedRecordId: linkedRecordId ?? this.linkedRecordId,
      overrideReason: overrideReason,
    );
  }
}
