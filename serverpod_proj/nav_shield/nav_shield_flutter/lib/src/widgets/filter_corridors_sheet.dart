import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/nav_shield_controller.dart';
import '../theme/nav_shield_theme.dart';

/// Opens the dark-glass Filter Corridors sheet bound to [controller].
Future<void> showFilterCorridorsSheet(
  BuildContext context,
  NavShieldController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _FilterCorridorsSheet(controller: controller),
  );
}

class _FilterCorridorsSheet extends StatefulWidget {
  const _FilterCorridorsSheet({required this.controller});

  final NavShieldController controller;

  @override
  State<_FilterCorridorsSheet> createState() => _FilterCorridorsSheetState();
}

class _FilterCorridorsSheetState extends State<_FilterCorridorsSheet> {
  late CorridorPreset _corridor;
  late TelemetryStatusFilter _status;
  late double _minDrift;

  @override
  void initState() {
    super.initState();
    _corridor = widget.controller.selectedCorridor;
    _status = widget.controller.statusFilter;
    _minDrift = widget.controller.minDriftMetersFilter;
  }

  Future<void> _apply() async {
    await widget.controller.applyFilters(
      corridor: _corridor,
      status: _status,
      minDriftMeters: _minDrift,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _reset() async {
    await widget.controller.resetFilters();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GlassCard(
              borderRadius: 22,
              backgroundColor: NavShieldColors.cardSurfaceElevated,
              borderColor: NavShieldColors.cardBorder,
              padding: const EdgeInsets.all(22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.tune_rounded,
                          size: 20,
                          color: NavShieldColors.electricLime,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Filter Corridors & Telemetry',
                            style: NavShieldTypography.display(
                              size: 18,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: NavShieldColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'CORRIDOR SELECTOR',
                      style: NavShieldTypography.body(
                        size: 10,
                        weight: FontWeight.w700,
                        color: NavShieldColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final preset in CorridorPreset.values)
                          _FilterChoicePill(
                            label: preset.label,
                            selected: _corridor == preset,
                            onTap: () => setState(() => _corridor = preset),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'STATUS FILTER',
                      style: NavShieldTypography.body(
                        size: 10,
                        weight: FontWeight.w700,
                        color: NavShieldColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChoicePill(
                          label: 'All',
                          selected: _status == TelemetryStatusFilter.all,
                          onTap: () => setState(
                            () => _status = TelemetryStatusFilter.all,
                          ),
                        ),
                        _FilterChoicePill(
                          label: 'Nominal Only',
                          selected:
                              _status == TelemetryStatusFilter.nominalOnly,
                          accent: NavShieldColors.electricLime,
                          onTap: () => setState(
                            () => _status = TelemetryStatusFilter.nominalOnly,
                          ),
                        ),
                        _FilterChoicePill(
                          label: 'Spoofed Only',
                          selected:
                              _status == TelemetryStatusFilter.spoofedOnly,
                          accent: NavShieldColors.neonCrimson,
                          onTap: () => setState(
                            () => _status = TelemetryStatusFilter.spoofedOnly,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Text(
                          'MINIMUM DRIFT THRESHOLD',
                          style: NavShieldTypography.body(
                            size: 10,
                            weight: FontWeight.w700,
                            color: NavShieldColors.textMuted,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_minDrift.toStringAsFixed(0)} m',
                          style: NavShieldTypography.tabular(
                            size: 13,
                            weight: FontWeight.w700,
                            color: NavShieldColors.electricLime,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _minDrift.clamp(0.0, 15000.0),
                      min: 0.0,
                      max: 15000.0,
                      divisions: 30,
                      activeColor: NavShieldColors.electricLime,
                      inactiveColor: NavShieldColors.slateChannel,
                      onChanged: (v) => setState(() => _minDrift = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: NavShieldPillButton(
                            label: 'Reset',
                            backgroundColor: NavShieldColors.slateChannel
                                .withValues(alpha: 0.5),
                            foregroundColor: NavShieldColors.pureWhite,
                            onPressed: () => unawaited(_reset()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: NavShieldPillButton(
                            label: 'Apply Filters',
                            backgroundColor: NavShieldColors.pureWhite,
                            foregroundColor: NavShieldColors.darkInk,
                            onPressed: () => unawaited(_apply()),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChoicePill extends StatelessWidget {
  const _FilterChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.accent = NavShieldColors.electricLime,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? NavShieldColors.pureWhite : const Color(0x66090E1A),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? NavShieldColors.pureWhite
                  : accent.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            label,
            style: NavShieldTypography.body(
              size: 12,
              weight: FontWeight.w700,
              color: selected
                  ? NavShieldColors.darkInk
                  : NavShieldColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
