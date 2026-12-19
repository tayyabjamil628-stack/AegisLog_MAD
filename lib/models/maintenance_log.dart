enum LogStatus { active, pending, resolved, maintenanceRequired }

class MaintenanceLog {
  final int? id;
  final String title;
  final String equipmentId;
  final String category;
  final String location;
  final String operatingState;
  final String dateFormatted;
  final String updatedLabel;
  final LogStatus status;
  final String summaryNotes;
  final List<String> calibrationSteps;
  final String baselineSpec;
  final String temperatureSpec;
  final String nextReminderLabel;
  final bool reminderEnabled;
  final DateTime? reminderTime;
  final DateTime createdAt;

  MaintenanceLog({
    this.id,
    required this.title,
    required this.equipmentId,
    required this.category,
    this.location = 'Unassigned Node',
    this.operatingState = 'Operational',
    required this.dateFormatted,
    required this.updatedLabel,
    required this.status,
    required this.summaryNotes,
    this.calibrationSteps = const [],
    this.baselineSpec = 'N/A',
    this.temperatureSpec = 'N/A',
    this.nextReminderLabel = 'No reminder scheduled',
    this.reminderEnabled = false,
    this.reminderTime,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  MaintenanceLog copyWith({
    int? id,
    String? title,
    String? equipmentId,
    String? category,
    String? location,
    String? operatingState,
    String? dateFormatted,
    String? updatedLabel,
    LogStatus? status,
    String? summaryNotes,
    List<String>? calibrationSteps,
    String? baselineSpec,
    String? temperatureSpec,
    String? nextReminderLabel,
    bool? reminderEnabled,
    DateTime? reminderTime,
    DateTime? createdAt,
  }) {
    return MaintenanceLog(
      id: id ?? this.id,
      title: title ?? this.title,
      equipmentId: equipmentId ?? this.equipmentId,
      category: category ?? this.category,
      location: location ?? this.location,
      operatingState: operatingState ?? this.operatingState,
      dateFormatted: dateFormatted ?? this.dateFormatted,
      updatedLabel: updatedLabel ?? this.updatedLabel,
      status: status ?? this.status,
      summaryNotes: summaryNotes ?? this.summaryNotes,
      calibrationSteps: calibrationSteps ?? this.calibrationSteps,
      baselineSpec: baselineSpec ?? this.baselineSpec,
      temperatureSpec: temperatureSpec ?? this.temperatureSpec,
      nextReminderLabel: nextReminderLabel ?? this.nextReminderLabel,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'equipment_id': equipmentId,
      'category': category,
      'location': location,
      'operating_state': operatingState,
      'date_formatted': dateFormatted,
      'updated_label': updatedLabel,
      'status': status.name,
      'summary_notes': summaryNotes,
      'calibration_steps': calibrationSteps.join('||'),
      'baseline_spec': baselineSpec,
      'temperature_spec': temperatureSpec,
      'next_reminder_label': nextReminderLabel,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_time': reminderTime?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory MaintenanceLog.fromMap(Map<String, dynamic> map) {
    final stepsRaw = (map['calibration_steps'] as String?) ?? '';
    return MaintenanceLog(
      id: map['id'] as int?,
      title: map['title'] as String,
      equipmentId: map['equipment_id'] as String,
      category: map['category'] as String,
      location: (map['location'] as String?) ?? 'Unassigned Node',
      operatingState: (map['operating_state'] as String?) ?? 'Operational',
      dateFormatted: map['date_formatted'] as String,
      updatedLabel: map['updated_label'] as String,
      status: LogStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => LogStatus.active,
      ),
      summaryNotes: (map['summary_notes'] as String?) ?? '',
      calibrationSteps:
          stepsRaw.isEmpty ? [] : stepsRaw.split('||').toList(),
      baselineSpec: (map['baseline_spec'] as String?) ?? 'N/A',
      temperatureSpec: (map['temperature_spec'] as String?) ?? 'N/A',
      nextReminderLabel:
          (map['next_reminder_label'] as String?) ?? 'No reminder scheduled',
      reminderEnabled: (map['reminder_enabled'] as int?) == 1,
      reminderTime: map['reminder_time'] != null
          ? DateTime.tryParse(map['reminder_time'] as String)
          : null,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}