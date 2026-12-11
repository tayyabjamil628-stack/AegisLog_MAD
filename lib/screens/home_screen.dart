import 'package:flutter/material.dart';
import '../data/mock_logs.dart';
import '../models/maintenance_log.dart';
import '../theme/app_theme.dart';
import '../widgets/log_item_card.dart';
import '../widgets/section_header.dart';
import 'add_edit_log_screen.dart';
import 'log_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onSearchTap;

  const HomeScreen({super.key, required this.onSearchTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _categories = [
    'All',
    'Sensor',
    'Power',
    'Network',
    'Maintenance Due',
  ];
  String _selectedCategory = 'All';

  List<MaintenanceLog> get _filteredLogs {
    if (_selectedCategory == 'All') return MockLogsData.logs;
    if (_selectedCategory == 'Maintenance Due') {
      return MockLogsData.logs
          .where((log) =>
              log.status == LogStatus.maintenanceRequired ||
              log.status == LogStatus.pending)
          .toList();
    }
    return MockLogsData.logs
        .where((log) =>
            log.category.toLowerCase() == _selectedCategory.toLowerCase())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final logs = _filteredLogs;

    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.developer_board, color: AppColors.accent),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EDGE MAINTENANCE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: AppColors.textSecondary,
              ),
            ),
            const Text('Aegis Log'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              avatar: const Icon(Icons.circle, size: 10, color: Color(0xFF16A34A)),
              label: const Text(
                'Offline Ready',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              backgroundColor: AppColors.statusSuccessBg,
              side: BorderSide.none,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Equipment Overview Banner Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'EQUIPMENT OVERVIEW',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${MockLogsData.logs.length} Active Equipment Logs',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'All field data available offline on device',
                        style: TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.sensors,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Search Bar Trigger (Navigates to Screen 4 per Flow Diagram)
          InkWell(
            onTap: widget.onSearchTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Search equipment or log ID...',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Category Filter Chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategory = category),
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.surface,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Section Header
          SectionHeader(
            title: 'Recent Logs',
            subtitle: '${logs.length} records shown',
            trailing: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Recent',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Icon(Icons.keyboard_arrow_down,
                    color: AppColors.accent, size: 18),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Log List or Visual Empty State
          if (logs.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.inbox_outlined,
                      size: 42, color: AppColors.textSecondary),
                  const SizedBox(height: 10),
                  const Text(
                    'No logs in this category',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => setState(() => _selectedCategory = 'All'),
                    child: const Text('Show All Logs'),
                  ),
                ],
              ),
            )
          else
            ...logs.map(
              (log) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LogItemCard(
                  log: log,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LogDetailScreen(log: log),
                      ),
                    );
                  },
                ),
              ),
            ),
          const SizedBox(height: 64), // Clearance for FAB
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditLogScreen(),
            ),
          );
        },
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        tooltip: 'Add Maintenance Log',
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}