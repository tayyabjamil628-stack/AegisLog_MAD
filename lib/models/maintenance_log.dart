enum LogStatus { active, pending, resolved, maintenanceRequired }

class MaintenanceLog {
  final String id;
  final String title;
  final String equipmentId;
  final String category; // Sensor, Power, Network, Storage, General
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

  const MaintenanceLog({
    required this.id,
    required this.title,
    required this.equipmentId,
    required this.category,
    required this.location,
    required this.operatingState,
    required this.dateFormatted,
    required this.updatedLabel,
    required this.status,
    required this.summaryNotes,
    this.calibrationSteps = const [],
    this.baselineSpec = 'N/A',
    this.temperatureSpec = 'N/A',
    this.nextReminderLabel = 'No reminder scheduled',
    this.reminderEnabled = false,
  });
}