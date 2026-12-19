import 'package:flutter/material.dart';
import '../models/maintenance_log.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'search_filter_screen.dart';
import 'settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  List<MaintenanceLog> _logs = [];
  bool _isLoading = true;
  bool _newestFirst = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);
    final data =
        await DatabaseService.instance.getAllLogs(newestFirst: _newestFirst);
    if (!mounted) return;
    setState(() {
      _logs = data;
      _isLoading = false;
    });
  }

  Future<void> _toggleSort() async {
    _newestFirst = !_newestFirst;
    await _loadLogs();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        logs: _logs,
        isLoading: _isLoading,
        newestFirst: _newestFirst,
        onToggleSort: _toggleSort,
        onRefresh: _loadLogs,
        onSearchTap: () => setState(() => _currentIndex = 1),
      ),
      SearchFilterScreen(
        logs: _logs,
        onRefresh: _loadLogs,
      ),
      SettingsScreen(
        logCount: _logs.length,
        onRefresh: _loadLogs,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        backgroundColor: AppColors.surface,
        indicatorColor: const Color(0xFFDBEAFE),
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt, color: AppColors.accent),
            label: 'Logs',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search, color: AppColors.accent),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: AppColors.accent),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}