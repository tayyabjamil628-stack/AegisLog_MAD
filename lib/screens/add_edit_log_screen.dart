import 'package:flutter/material.dart';
import '../models/maintenance_log.dart';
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
  late final TextEditingController _dateController;
  late final TextEditingController _notesController;

  String? _selectedCategory;
  bool _scheduleReminder = true;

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
    _equipmentIdController = TextEditingController(text: log?.equipmentId ?? '');
    _dateController = TextEditingController(
      text: log?.dateFormatted ?? '10/30/2026 14:30',
    );
    _notesController = TextEditingController(text: log?.summaryNotes ?? '');
    _selectedCategory = log?.category;
    _scheduleReminder = log?.reminderEnabled ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _equipmentIdController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState?.validate() ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Log updated (Static UI preview - persistence in Assignment 3)'
                : 'Log entry validated (Static UI preview - persistence in Assignment 3)',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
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
            const SizedBox(height: 4),
            Text(
              'Entries are stored securely on this device while offline.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),

            // Log Title Field
            const Text('Log Title *',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'e.g., Cooling fan inspection',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Log title is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Hardware ID Field
            const Text('Hardware ID / Tag *',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _equipmentIdController,
              decoration: const InputDecoration(
                hintText: 'e.g., JETSON-01',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Hardware ID / Tag is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Category Dropdown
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
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a hardware category';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Date & Time Picker Field
            const Text('Date & Time',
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
                  initialDate: DateTime(2026, 12, 11),
                  firstDate: DateTime(2025),
                  lastDate: DateTime(2028),
                );
                if (picked != null) {
                  setState(() {
                    _dateController.text =
                        '${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}/${picked.year} 14:30';
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Inspection Notes Text Area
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

            // Local Maintenance Reminder Switch Card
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
                  'Receive an on-device notification',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Save CTA Button
            PrimaryActionButton(
              label: _isEditing ? 'Update Log Entry' : 'Save Log Entry',
              icon: Icons.check_circle_outline,
              onPressed: _handleSave,
            ),
          ],
        ),
      ),
    );
  }
}