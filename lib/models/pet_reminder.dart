enum ReminderStatus { pending, completed, skipped, cancelled }

class PetReminder {
  const PetReminder({
    required this.id,
    required this.petId,
    required this.type,
    required this.title,
    required this.dueAt,
    required this.scheduleLabel,
    this.isEnabled = true,
    this.isPinned = false,
    this.isImportant = false,
    this.isCompleted = false,
    this.completedAt,
  });

  final String id;
  final String petId;
  final String type;
  final String title;
  final DateTime dueAt;
  final String scheduleLabel;
  final bool isEnabled;
  final bool isPinned;
  final bool isImportant;
  final bool isCompleted;
  final DateTime? completedAt;

  PetReminder copyWith({
    String? id,
    String? petId,
    String? type,
    String? title,
    DateTime? dueAt,
    String? scheduleLabel,
    bool? isEnabled,
    bool? isPinned,
    bool? isImportant,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return PetReminder(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      type: type ?? this.type,
      title: title ?? this.title,
      dueAt: dueAt ?? this.dueAt,
      scheduleLabel: scheduleLabel ?? this.scheduleLabel,
      isEnabled: isEnabled ?? this.isEnabled,
      isPinned: isPinned ?? this.isPinned,
      isImportant: isImportant ?? this.isImportant,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }
}

class ReminderOccurrence {
  const ReminderOccurrence({
    required this.id,
    required this.reminderId,
    required this.petId,
    required this.dueAt,
    required this.status,
    this.completedAt,
  });

  final String id;
  final String reminderId;
  final String petId;
  final DateTime dueAt;
  final ReminderStatus status;
  final DateTime? completedAt;
}
