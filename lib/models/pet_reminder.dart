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
  });

  final String id;
  final String petId;
  final String type;
  final String title;
  final DateTime dueAt;
  final String scheduleLabel;
  final bool isEnabled;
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
