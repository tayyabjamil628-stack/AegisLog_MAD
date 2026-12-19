import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';

class SettingsScreen extends StatefulWidget {
  final int logCount;
  final Future<void> Function() onRefresh;

  const SettingsScreen({
    super.key,
    required this.logCount,
    required this.onRefresh,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _maintenanceAlerts = true;
  bool _cloudBackupSync = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Settings & Utilities')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'LOCAL NOTIFICATIONS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: _maintenanceAlerts,
                  onChanged: (val) async {
                    setState(() => _maintenanceAlerts = val);
                    if (val) {
                      final ok =
                          await NotificationService.instance.requestPermission();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ok
                              ? 'Notification permission granted'
                              : 'Permission denied/unavailable — in-app fallback active'),
                        ),
                      );
                    }
                  },
                  activeThumbColor: AppColors.accent,
                  title: const Text('Maintenance Alerts',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('On-device scheduled reminder notifications'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'LOCAL DATABASE (SQLITE)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.storage_outlined, color: AppColors.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Database: aegis_log.db (SQLite)',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            Text(
                              '${widget.logCount} persisted records stored offline',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  PrimaryActionButton(
                    label: 'Refresh Database Stats',
                    icon: Icons.refresh,
                    isOutlined: true,
                    onPressed: widget.onRefresh,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'APP CONFIGURATION',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: _cloudBackupSync,
                  onChanged: (val) => setState(() => _cloudBackupSync = val),
                  activeThumbColor: AppColors.accent,
                  title: const Text('Cloud Backup Sync (Optional / Assignment 4)',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Disabled by default (Local-first mode)'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('About Aegis Log',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('v2.0.0 (Assignment 3 SQLite Persistence Build)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}