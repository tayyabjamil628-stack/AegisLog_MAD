import 'package:flutter/material.dart';
import '../models/maintenance_log.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

class LogItemCard extends StatelessWidget {
  final MaintenanceLog log;
  final VoidCallback onTap;
  final bool showCompactMeta;

  const LogItemCard({
    super.key,
    required this.log,
    required this.onTap,
    this.showCompactMeta = false,
  });

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'sensor':
        return Icons.memory_outlined;
      case 'power':
        return Icons.battery_charging_full_outlined;
      case 'network':
        return Icons.router_outlined;
      default:
        return Icons.build_outlined;
    }
  }

  Color _categoryTint(String category) {
    switch (category.toLowerCase()) {
      case 'sensor':
        return const Color(0xFFDCFCE7);
      case 'power':
        return const Color(0xFFFEF3C7);
      case 'network':
        return const Color(0xFFE0E7FF);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _categoryIconColor(String category) {
    switch (category.toLowerCase()) {
      case 'sensor':
        return const Color(0xFF15803D);
      case 'power':
        return const Color(0xFFB45309);
      case 'network':
        return const Color(0xFF4338CA);
      default:
        return AppColors.textPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _categoryTint(log.category),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _categoryIcon(log.category),
                    color: _categoryIconColor(log.category),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.title,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        showCompactMeta
                            ? '${log.equipmentId} • ${log.category} • ${log.dateFormatted}'
                            : '#${log.equipmentId} • ${log.updatedLabel}',
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!showCompactMeta) ...[
                        const SizedBox(height: 8),
                        StatusBadge(status: log.status),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (showCompactMeta)
                  StatusBadge(status: log.status)
                else
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}