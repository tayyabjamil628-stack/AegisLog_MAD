import 'package:flutter/material.dart';
import '../models/maintenance_log.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final LogStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (String label, Color bg, Color fg) = switch (status) {
      LogStatus.active => (
          'Active',
          AppColors.statusSuccessBg,
          AppColors.statusSuccessText,
        ),
      LogStatus.resolved => (
          'Resolved',
          AppColors.statusSuccessBg,
          AppColors.statusSuccessText,
        ),
      LogStatus.pending => (
          'Pending',
          AppColors.statusWarningBg,
          AppColors.statusWarningText,
        ),
      LogStatus.maintenanceRequired => (
          'Maintenance Req.',
          AppColors.statusDangerBg,
          AppColors.statusDangerText,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}