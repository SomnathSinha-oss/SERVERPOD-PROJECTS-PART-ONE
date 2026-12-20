// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/rack_models.dart';
import '../theme/rack_theme.dart';

Color nodeStatusColor(NodeStatus status) {
  return switch (status) {
    NodeStatus.online => RackColors.statusOnline,
    NodeStatus.maintenance => RackColors.statusMaintenance,
    NodeStatus.offline => RackColors.statusOffline,
    NodeStatus.decommissioned => RackColors.statusDecommissioned,
  };
}

Color serviceStatusColor(ServiceStatus status) {
  return switch (status) {
    ServiceStatus.running => RackColors.statusOnline,
    ServiceStatus.restarting => RackColors.statusMaintenance,
    ServiceStatus.stopped => RackColors.statusOffline,
    ServiceStatus.degraded => RackColors.neonCrimson,
  };
}

Color allocationTypeColor(IpAllocationType type) {
  return switch (type) {
    IpAllocationType.gateway => RackColors.accentCyan,
    IpAllocationType.staticIp => RackColors.accentBlue,
    IpAllocationType.dhcpReserved => RackColors.statusMaintenance,
    IpAllocationType.vip => RackColors.accentPurple,
  };
}

Color logTypeColor(MaintenanceLogType type) {
  return switch (type) {
    MaintenanceLogType.osUpgrade => RackColors.accentCyan,
    MaintenanceLogType.hardwareSwap => RackColors.accentPurple,
    MaintenanceLogType.backup => RackColors.statusOnline,
    MaintenanceLogType.incident => RackColors.neonCrimson,
    MaintenanceLogType.firmware => RackColors.statusMaintenance,
  };
}

IconData nodeTypeIcon(NodeType type) {
  return switch (type) {
    NodeType.bareMetal => Icons.dns_rounded,
    NodeType.vm => Icons.layers_rounded,
    NodeType.sbc => Icons.memory_rounded,
    NodeType.nas => Icons.storage_rounded,
    NodeType.router => Icons.router_rounded,
  };
}

IconData logTypeIcon(MaintenanceLogType type) {
  return switch (type) {
    MaintenanceLogType.osUpgrade => Icons.system_update_alt_rounded,
    MaintenanceLogType.hardwareSwap => Icons.build_circle_outlined,
    MaintenanceLogType.backup => Icons.backup_rounded,
    MaintenanceLogType.incident => Icons.warning_amber_rounded,
    MaintenanceLogType.firmware => Icons.developer_board_rounded,
  };
}

String formatStorageCapacity(int storageGb) {
  if (storageGb >= 1000) {
    final tb = storageGb / 1000.0;
    return '${tb.toStringAsFixed(tb == tb.roundToDouble() ? 0 : 1)} TB';
  }
  return '$storageGb GB';
}

String formatTimestamp(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$y-$m-$d $hh:$mm';
}

String formatRelativeTime(DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

/// Compact pill displaying a status label with a glowing dot indicator.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.showDot = true,
    this.compact = false,
  });

  final String label;
  final Color color;
  final bool showDot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: compact ? 6 : 7,
              height: compact ? 6 : 7,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.55),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bounded icon tile representing a node hardware form factor.
class NodeTypeBadge extends StatelessWidget {
  const NodeTypeBadge({super.key, required this.type, this.size = 34});

  final NodeType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: type.label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: RackColors.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: RackColors.borderStrong),
        ),
        child: Icon(
          nodeTypeIcon(type),
          size: size * 0.52,
          color: RackColors.accentCyan,
        ),
      ),
    );
  }
}

/// Consistent empty state panel when search or filters match zero records.
class EmptyStatePanel extends StatelessWidget {
  const EmptyStatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: RackColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: RackColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 38, color: RackColors.textMuted),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: RackColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: RackColors.textSecondary,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: 16),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Standard modal header with icon, title, and close button.
class ModalHeader extends StatelessWidget {
  const ModalHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onClose,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: RackColors.accentCyan.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: RackColors.accentCyan.withValues(alpha: 0.35),
            ),
          ),
          child: Icon(icon, color: RackColors.accentCyan, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: RackColors.textPrimary,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: RackColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          onPressed: onClose,
          tooltip: 'Close (Esc)',
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }
}

/// Dialog presenting generated CSV export and copying it to clipboard.
class CsvExportDialog extends StatelessWidget {
  const CsvExportDialog({super.key, required this.csvContent});

  final String csvContent;

  @override
  Widget build(BuildContext context) {
    final lineCount = csvContent.trim().split('\n').length;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 540),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModalHeader(
                icon: Icons.download_rounded,
                title: 'Export Inventory CSV',
                subtitle:
                    '$lineCount rows generated (copied to clipboard automatically)',
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: RackColors.canvas,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: RackColors.border),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      csvContent,
                      style: RackTheme.mono(
                        fontSize: 12,
                        color: RackColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: csvContent));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('CSV copied to clipboard.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy CSV'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
