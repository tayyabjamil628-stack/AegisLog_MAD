import 'package:flutter/material.dart';
import '../data/mock_logs.dart';
import '../models/maintenance_log.dart';
import '../theme/app_theme.dart';
import '../widgets/log_item_card.dart';
import '../widgets/section_header.dart';
import 'log_detail_screen.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final TextEditingController _searchController =
      TextEditingController(text: 'camera');
  final Set<String> _selectedCategories = {'Sensor', 'Network'};
  String _selectedDateRange = 'Last 30 Days';
  String _selectedStatus = 'All';

  final List<String> _allCategories = ['Sensor', 'Power', 'Storage', 'Network'];
  final List<String> _dateRanges = ['Last 7 Days', 'Last 30 Days', 'Custom'];
  final List<String> _statuses = ['All', 'Resolved', 'Pending'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MaintenanceLog> get _matchingLogs {
    final query = _searchController.text.trim().toLowerCase();
    return MockLogsData.logs.where((log) {
      final matchesQuery = query.isEmpty ||
          log.title.toLowerCase().contains(query) ||
          log.equipmentId.toLowerCase().contains(query);

      final matchesCategory = _selectedCategories.isEmpty ||
          _selectedCategories.contains(log.category);

      final matchesStatus = _selectedStatus == 'All' ||
          (_selectedStatus == 'Resolved' && log.status == LogStatus.resolved) ||
          (_selectedStatus == 'Pending' &&
              (log.status == LogStatus.pending ||
                  log.status == LogStatus.maintenanceRequired));

      return matchesQuery && matchesCategory && matchesStatus;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedCategories.clear();
      _selectedDateRange = 'Last 30 Days';
      _selectedStatus = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = _matchingLogs;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AEGIS LOG',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: AppColors.textSecondary,
              ),
            ),
            const Text('Search & Filter'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Search TextField with Clear button
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: AppColors.accent),
              hintText: 'Search title or hardware ID...',
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 18),

          // Category 2x2 Grid Checkboxes
          const SectionHeader(
            title: 'Category',
            subtitle: 'Select one or more',
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 3.2,
            children: _allCategories.map((category) {
              final selected = _selectedCategories.contains(category);
              return InkWell(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedCategories.remove(category);
                    } else {
                      _selectedCategories.add(category);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFEFF6FF)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected ? AppColors.accent : AppColors.border,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: selected
                            ? AppColors.accent
                            : AppColors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: selected
                              ? AppColors.accent
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // Date Range Chips
          const SectionHeader(title: 'Date Range'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _dateRanges.map((range) {
              final selected = _selectedDateRange == range;
              return ChoiceChip(
                label: Text(range),
                selected: selected,
                onSelected: (_) => setState(() => _selectedDateRange = range),
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surface,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // Status Segmented Control
          const SectionHeader(title: 'Status'),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              segments: _statuses
                  .map((s) => ButtonSegment<String>(value: s, label: Text(s)))
                  .toList(),
              selected: {_selectedStatus},
              onSelectionChanged: (newSet) {
                setState(() => _selectedStatus = newSet.first);
              },
            ),
          ),
          const SizedBox(height: 20),

          // Matching Results Header
          SectionHeader(
            title: 'Matching Results (${results.length})',
            subtitle: 'Stored locally on this device',
            trailing: TextButton(
              onPressed: _resetFilters,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text(
                'Reset',
                style: TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Results or Empty State
          if (results.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.search_off,
                      size: 44, color: AppColors.textSecondary),
                  const SizedBox(height: 10),
                  const Text(
                    'No matching hardware logs found',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Try clearing your search keyword or resetting category filters.',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: _resetFilters,
                    child: const Text('Reset All Filters'),
                  ),
                ],
              ),
            )
          else
            ...results.map(
              (log) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LogItemCard(
                  log: log,
                  showCompactMeta: true,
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
        ],
      ),
    );
  }
}