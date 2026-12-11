import '../models/maintenance_log.dart';

class MockLogsData {
  static const List<MaintenanceLog> logs = [
    MaintenanceLog(
      id: '1',
      title: 'OAK-D Camera Calibration',
      equipmentId: 'CAM-004',
      category: 'Sensor',
      location: 'Bay 03 - Edge A',
      operatingState: 'Limited operation',
      dateFormatted: 'Oct 30, 2026',
      updatedLabel: 'Updated today, 09:42',
      status: LogStatus.maintenanceRequired,
      summaryNotes:
          'Depth alignment drift detected during scheduled optical inspection. RGB sensor remained within tolerance; stereo pair required recalibration.',
      calibrationSteps: [
        'Cleaned both stereo lenses and confirmed unobstructed field of view.',
        'Ran checkerboard calibration at 0.5 m, 1.0 m, and 2.0 m distances.',
        'Recorded residual reprojection error of 0.82 px (Target <= 0.50 px).',
      ],
      baselineSpec: '75.0 mm',
      temperatureSpec: '42.6 °C',
      nextReminderLabel: 'Next calibration check due in 14 days',
      reminderEnabled: true,
    ),
    MaintenanceLog(
      id: '2',
      title: 'Backup Battery Array',
      equipmentId: 'PWR-018',
      category: 'Power',
      location: 'Power Substation B',
      operatingState: 'Nominal output',
      dateFormatted: 'Oct 30, 2026',
      updatedLabel: 'Updated today, 08:15',
      status: LogStatus.active,
      summaryNotes:
          'LiFePO4 cell bank voltage balanced at 26.4V under 120W continuous Jetson Orin load.',
      calibrationSteps: [
        'Verified BMS cell balancing across all 8 cells.',
        'Tested automatic failover switch under simulated AC mains drop.',
      ],
      baselineSpec: '26.4 V DC',
      temperatureSpec: '31.2 °C',
      nextReminderLabel: 'Scheduled load test on Nov 15, 2026',
      reminderEnabled: true,
    ),
    MaintenanceLog(
      id: '3',
      title: 'Edge Gateway Connection',
      equipmentId: 'NET-207',
      category: 'Network',
      location: 'Tower Server 2',
      operatingState: 'Active mesh link',
      dateFormatted: 'Oct 29, 2026',
      updatedLabel: 'Updated yesterday, 16:30',
      status: LogStatus.pending,
      summaryNotes:
          'Local LoRaWAN and Wi-Fi 6 fallback bridge verified for zero-internet telemetry buffering.',
      calibrationSteps: [
        'Measured packet loss (< 0.1%) across 50m concrete barrier.',
        'Updated static local IP lease table on edge router.',
      ],
      baselineSpec: '-54 dBm',
      temperatureSpec: '38.0 °C',
      nextReminderLabel: 'Firmware audit in 7 days',
      reminderEnabled: false,
    ),
    MaintenanceLog(
      id: '4',
      title: 'Thermal Camera Lens Check',
      equipmentId: 'CAM-011',
      category: 'Sensor',
      location: 'Perimeter Station 1',
      operatingState: 'Operational',
      dateFormatted: 'Oct 27, 2026',
      updatedLabel: 'Updated Oct 27, 11:20',
      status: LogStatus.resolved,
      summaryNotes:
          'Cleared dust accumulation on germanium window and verified flat-field correction.',
      calibrationSteps: [
        'Performed non-uniformity correction (NUC) shutter cycle.',
      ],
      baselineSpec: '0.05 °C NETD',
      temperatureSpec: '35.4 °C',
      nextReminderLabel: 'No reminder scheduled',
      reminderEnabled: false,
    ),
  ];
}