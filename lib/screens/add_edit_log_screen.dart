import 'package:flutter/material.dart';
import '../models/maintenance_log.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';

class AddEditLogScreen extends StatefulWidget {
  final MaintenanceLog? existingLog;

  const AddEditLogScreen({super.key, this.existingLog});

  @override
  State<AddEditLogScreen> createState() => _AddEditLogScreenState();
}

class _AddEditLogScreenState extends State<AddEditLogScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _equipmentIdController;
  late final TextEditingController _locationController;
  late final TextEditingController _dateController;
  late final TextEditingController _notesController;

  String? _selectedCategory;
  LogStatus _selectedStatus = LogStatus.pending;
  bool _scheduleReminder = false;
  DateTime _pickedDate = DateTime.now();
  bool _isSaving = false;

  final List<String> _categories = [
    'Sensor',
    'Power',
    'Network',
    'Storage',
    'General',
  ];

  bool get _isEditing => widget.existingLog != null;

  @override
  void initState() {
    super.initState();
    final log = widget.existingLog;
    _titleController = TextEditingController(text: log?.title ?? '');
    _equipmentIdController =
        TextEditingController(text: log?.equipmentId ?? '');
    _locationController =
        TextEditingController(text: log?.location ?? 'Bay 01 - Edge A');
    _dateController = TextEditingController(
      text: log?.dateFormatted ?? _formatDate(_pickedDate),
    );
    _notesController = TextEditingController(text: log?.summaryNotes ?? '');
    _selectedCategory = log?.category;
    _selectedStatus = log?.status ?? LogStatus.pending;
    _scheduleReminder = log?.reminderEnabled ?? false;
    _pickedDate = log?.reminderTime ?? DateTime.now().add(const Duration(days: 1));
  }

  String _formatDate(DateTime d) {
    return '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _equipmentIdController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    final now = DateTime.now();
    final updatedLabel =
        'Updated ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final entry = MaintenanceLog(
      id: widget.existingLog?.id,
      title: _titleController.text.trim(),
      equipmentId: _equipmentIdController.text.trim().toUpperCase(),
      category: _selectedCategory!,
      location: _locationController.text.trim().isEmpty
          ? 'Unassigned Node'
          : _locationController.text.trim(),
      operatingState: _selectedStatus == LogStatus.resolved
          ? 'Operational'
          : 'Monitoring',
      dateFormatted: _dateController.text.trim(),
      updatedLabel: updatedLabel,
      status: _selectedStatus,
      summaryNotes: _notesController.text.trim().isEmpty
          ? 'No additional notes recorded.'
          : _notesController.text.trim(),
      reminderEnabled: _scheduleReminder,
      reminderTime: _scheduleReminder ? _pickedDate : null,
      nextReminderLabel: _scheduleReminder
          ? 'Scheduled for ${_formatDate(_pickedDate)}'
          : 'No reminder scheduled',
      createdAt: widget.existingLog?.createdAt ?? now,
    );

    int savedId;
    if (_isEditing && entry.id != null) {
      await DatabaseService.instance.updateLog(entry);
      savedId = entry.id!;
    } else {
      savedId = await DatabaseService.instance.insertLog(entry);
    }

    String feedback =
        _isEditing ? 'Log updated in SQLite' : 'Log saved to SQLite';

    if (_scheduleReminder) {
      final scheduled = await NotificationService.instance.scheduleReminder(
        id: savedId,
        title: 'Aegis Log Reminder: ${entry.equipmentId}',
        body: entry.title,
        scheduledTime: _pickedDate,
      );
      if (!scheduled) {
        feedback += ' (Notification permission denied/unavailable — saved locally)';
      } else {
        feedback += ' & reminder scheduled';
      }
    } else if (_isEditing && entry.id != null) {
      await NotificationService.instance.cancelReminder(entry.id!);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(feedback), backgroundColor: AppColors.primary),
    );
    Navigator.pop(context, entry.copyWith(id: savedId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEditing ? 'Edit Maintenance Log' : 'New Maintenance Log'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'LOG DETAILS',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isEditing
                  ? 'Update field maintenance record'
                  : 'Record field maintenance',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),

            const Text('Log Title *',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleController,
              maxLength: 80,
              decoration: const InputDecoration(
                hintText: 'e.g., Cooling fan inspection',
                counterText: '',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Log title is required' : null,
            ),
            const SizedBox(height: 14),

            const Text('Hardware ID / Tag *',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _equipmentIdController,
              maxLength: 24,
              decoration: const InputDecoration(
                hintText: 'e.g., JETSON-01',
                counterText: '',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Hardware ID / Tag is required'
                  : null,
            ),
            const SizedBox(height: 14),

            const Text('Location / Node',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                hintText: 'e.g., Bay 03 - Edge A',
              ),
            ),
            const SizedBox(height: 14),

            const Text('Category *',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              isExpanded: true,
              decoration: const InputDecoration(
                hintText: 'Select hardware category',
              ),
              items: _categories
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
              validator: (v) => (v == null || v.isEmpty)
                  ? 'Please select a hardware category'
                  : null,
            ),
            const SizedBox(height: 14),

            const Text('Status',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            DropdownButtonFormField<LogStatus>(
              initialValue: _selectedStatus,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: LogStatus.active, child: Text('Active')),
                DropdownMenuItem(
                    value: LogStatus.pending, child: Text('Pending')),
                DropdownMenuItem(
                    value: LogStatus.maintenanceRequired,
                    child: Text('Maintenance Required')),
                DropdownMenuItem(
                    value: LogStatus.resolved, child: Text('Resolved')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedStatus = val);
              },
            ),
            const SizedBox(height: 14),

            const Text('Date',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _dateController,
              readOnly: true,
              decoration: const InputDecoration(
                suffixIcon: Icon(Icons.calendar_today_outlined, size: 20),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _pickedDate,
                  firstDate: DateTime(2025),
                  lastDate: DateTime(2028),
                );
                if (picked != null) {
                  setState(() {
                    _pickedDate = picked;
                    _dateController.text = _formatDate(picked);
                  });
                }
              },
            ),
            const SizedBox(height: 14),

            const Text('Inspection Notes / Telemetry Data',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _notesController,
              maxLines: 4,
              maxLength: 500,
              decoration: const InputDecoration(
                hintText: 'Add readings, observations, or work completed...',
              ),
            ),
            const SizedBox(height: 8),

            Card(
              child: SwitchListTile(
                value: _scheduleReminder,
                onChanged: (val) => setState(() => _scheduleReminder = val),
                activeThumbColor: AppColors.accent,
                title: const Text(
                  'Schedule Local Maintenance Reminder',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: const Text(
                  'Triggers on-device notification (handles denied permission)',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            PrimaryActionButton(
              label: _isSaving
                  ? 'Saving...'
                  : (_isEditing ? 'Update Log Entry' : 'Save Log Entry'),
              icon: Icons.check_circle_outline,
              onPressed: _isSaving ? () {} : _handleSave,
            ),
          ],
        ),
      ),
    );
  }
}