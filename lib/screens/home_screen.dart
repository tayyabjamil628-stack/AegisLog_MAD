import 'package:flutter/material.dart';
import '../models/maintenance_log.dart';
import '../theme/app_theme.dart';
import '../widgets/log_item_card.dart';
import '../widgets/section_header.dart';
import 'add_edit_log_screen.dart';
import 'log_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final List<MaintenanceLog> logs;
  final bool isLoading;
  final bool newestFirst;
  final VoidCallback onToggleSort;
  final Future<void> Function() onRefresh;
  final VoidCallback onSearchTap;

  const HomeScreen({
    super.key,
    required this.logs,
    required this.isLoading,
    required this.newestFirst,
    required this.onToggleSort,
    required this.onRefresh,
    required this.onSearchTap,
  });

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
    if (_selectedCategory == 'All') return widget.logs;
    if (_selectedCategory == 'Maintenance Due') {
      return widget.logs
          .where((log) =>
              log.status == LogStatus.maintenanceRequired ||
              log.status == LogStatus.pending)
          .toList();
    }
    return widget.logs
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
        title: const Column(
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
            Text('Aegis Log'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              avatar:
                  const Icon(Icons.circle, size: 10, color: Color(0xFF16A34A)),
              label: const Text(
                'SQLite Offline',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              backgroundColor: AppColors.statusSuccessBg,
              side: BorderSide.none,
            ),
          ),
        ],
      ),
      body: widget.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: widget.onRefresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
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
                                '${widget.logs.length} Saved Equipment Logs',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Persisted locally in SQLite on this device',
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

                  // Search Trigger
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
                          Icon(Icons.search,
                              color: AppColors.textSecondary, size: 20),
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

                  // Category Chips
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
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                          selectedColor: AppColors.accent,
                          backgroundColor: AppColors.surface,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          side: BorderSide(
                            color:
                                isSelected ? AppColors.accent : AppColors.border,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Section Header with Live Sort Toggle
                  SectionHeader(
                    title: 'Recent Logs',
                    subtitle: '${logs.length} records shown',
                    trailing: InkWell(
                      onTap: widget.onToggleSort,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.newestFirst ? 'Newest' : 'Oldest',
                              style: const TextStyle(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Icon(
                              widget.newestFirst
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: AppColors.accent,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Empty State or Live Log List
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
                          Text(
                            widget.logs.isEmpty
                                ? 'No hardware logs recorded yet'
                                : 'No logs in this category',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.logs.isEmpty
                                ? 'Tap the + button to save your first maintenance entry.'
                                : 'Try switching to the All filter.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                          ),
                          if (widget.logs.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () =>
                                  setState(() => _selectedCategory = 'All'),
                              child: const Text('Show All Logs'),
                            ),
                          ],
                        ],
                      ),
                    )
                  else
                    ...logs.map(
                      (log) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: LogItemCard(
                          log: log,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LogDetailScreen(log: log),
                              ),
                            );
                            await widget.onRefresh();
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 64),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditLogScreen(),
            ),
          );
          await widget.onRefresh();
        },
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        tooltip: 'Add Maintenance Log',
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}