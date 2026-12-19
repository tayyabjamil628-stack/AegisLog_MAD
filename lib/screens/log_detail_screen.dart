import 'package:flutter/material.dart';
import '../models/maintenance_log.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/status_badge.dart';
import 'add_edit_log_screen.dart';

class LogDetailScreen extends StatefulWidget {
  final MaintenanceLog log;

  const LogDetailScreen({super.key, required this.log});

  @override
  State<LogDetailScreen> createState() => _LogDetailScreenState();
}

class _LogDetailScreenState extends State<LogDetailScreen> {
  late MaintenanceLog _log;

  @override
  void initState() {
    super.initState();
    _log = widget.log;
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Maintenance Log?'),
        content: Text(
          'Permanently remove "${_log.title}" (#${_log.equipmentId}) from SQLite?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (_log.id != null) {
                await DatabaseService.instance.deleteLog(_log.id!);
                await NotificationService.instance.cancelReminder(_log.id!);
              }
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Entry deleted from SQLite')),
              );
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.statusDangerText,
              minimumSize: const Size(48, 48),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _markResolved() async {
    final updated = _log.copyWith(
      status: LogStatus.resolved,
      operatingState: 'Operational',
      updatedLabel: 'Resolved just now',
    );
    await DatabaseService.instance.updateLog(updated);
    if (!mounted) return;
    setState(() => _log = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Marked as Resolved in SQLite')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Log Overview'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.accent),
            tooltip: 'Edit Log',
            onPressed: () async {
              final result = await Navigator.push<MaintenanceLog>(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditLogScreen(existingLog: _log),
                ),
              );
              if (result != null && mounted) {
                setState(() => _log = result);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'HARDWARE MAINTENANCE LOG',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    StatusBadge(status: _log.status),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _log.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 14, color: Color(0xFFCBD5E1)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${_log.dateFormatted}  |  ID: ${_log.equipmentId}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Equipment Specs',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Category',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            Text(_log.category,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Location / Node',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            Text(_log.location,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Operating State',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.statusWarningBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          _log.operatingState,
                          style: const TextStyle(
                            color: AppColors.statusWarningText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Inspection Notes',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const Divider(height: 16),
                  Text(_log.summaryNotes,
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined,
                  color: AppColors.accent),
              title: const Text('Scheduled Reminder',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              subtitle: Text(_log.nextReminderLabel,
                  style: const TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: PrimaryActionButton(
                  label: 'Delete Entry',
                  icon: Icons.delete_outline,
                  isDestructive: true,
                  isOutlined: true,
                  onPressed: _showDeleteConfirmation,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryActionButton(
                  label: 'Mark Resolved',
                  icon: Icons.check,
                  onPressed: _markResolved,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}