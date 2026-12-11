import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _maintenanceAlerts = true;
  bool _cloudBackupSync = false;
  bool _darkModePreview = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('App Settings & Utilities'),
      ),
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
                  onChanged: (val) => setState(() => _maintenanceAlerts = val),
                  activeThumbColor: AppColors.accent,
                  title: const Text('Maintenance Alerts',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('On-device scheduled reminder notifications'),
                ),
                const Divider(height: 1),
                ListTile(
                  minVerticalPadding: 14,
                  leading: const Icon(Icons.notifications_none),
                  title: const Text('Reminder Advance Time',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('1 Hour',
                          style: TextStyle(color: AppColors.textSecondary)),
                      Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'LOCAL DATABASE MANAGEMENT',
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
                  const Row(
                    children: [
                      Icon(Icons.storage_outlined, color: AppColors.accent),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Local Storage Engine: Hive / SQLite',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            Text('1.2 MB (4 Mock Logs Active in UI Prototype)',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  PrimaryActionButton(
                    label: 'Export Logs to JSON / CSV',
                    icon: Icons.download_outlined,
                    isOutlined: true,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Export preview triggered (Implemented in Assignment 3/4)'),
                        ),
                      );
                    },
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
                  title: const Text('Cloud Backup Sync (Optional)',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Disabled by default (Local-first mode)'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _darkModePreview,
                  onChanged: (val) => setState(() => _darkModePreview = val),
                  activeThumbColor: AppColors.accent,
                  title: const Text('Dark Mode',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Standard light theme active'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('About Aegis Log',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('v1.0.0 (Offline-First Edge Maintenance Build)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}