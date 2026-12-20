import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

import '../controllers/nav_shield_controller.dart';
import '../theme/nav_shield_theme.dart';
import 'data_source_toggle_pill.dart';

/// Interactive Attack Control Deck supporting live stream play/pause,
/// 1s/2s/5s tick speed slider, one-click attack injectors, and manual
/// PostgreSQL `TelemetryPoint` ingestion.
class SimulatorView extends StatefulWidget {
  const SimulatorView({
    super.key,
    required this.controller,
    required this.onFeedback,
  });

  final NavShieldController controller;
  final void Function(String message, {bool isAlert}) onFeedback;

  @override
  State<SimulatorView> createState() => _SimulatorViewState();
}

class _SimulatorViewState extends State<SimulatorView> {
  late final TextEditingController _vesselController;
  final TextEditingController _latController = TextEditingController(
    text: '11.4025',
  );
  final TextEditingController _lonController = TextEditingController(
    text: '92.7025',
  );
  final TextEditingController _speedController = TextEditingController(
    text: '18.6',
  );
  final TextEditingController _headingController = TextEditingController(
    text: '135.0',
  );

  @override
  void initState() {
    super.initState();
    _vesselController = TextEditingController(
      text: widget.controller.selectedVesselId,
    );
  }

  @override
  void dispose() {
    _vesselController.dispose();
    _latController.dispose();
    _lonController.dispose();
    _speedController.dispose();
    _headingController.dispose();
    super.dispose();
  }

  bool get _isAviation =>
      widget.controller.selectedVesselId.toUpperCase().contains('AIR') ||
      widget.controller.selectedVesselId.toUpperCase().contains('FLT');

  Future<void> _selectCraftMode({required bool aviation}) async {
    final targetId = aviation ? 'AIR-402' : 'MV-HORIZON-01';
    _vesselController.text = targetId;
    _speedController.text = aviation ? '420.0' : '18.6';
    await widget.controller.selectVessel(targetId);
  }

  Future<void> _activateMode(AttackMode mode, String label) async {
    if (mode == AttackMode.nominal) {
      await widget.controller.armAttackMode(AttackMode.nominal);
    } else if (mode == AttackMode.gradualDrift) {
      await widget.controller.armAttackMode(AttackMode.gradualDrift);
    } else if (mode == AttackMode.teleportJump) {
      await widget.controller.armAttackMode(AttackMode.teleportJump);
    } else {
      await widget.controller.armAttackMode(AttackMode.speedAnomaly);
    }

    if (!mounted) return;
    if (widget.controller.errorMessage != null) {
      widget.onFeedback(
        'Backend error: ${widget.controller.errorMessage}',
        isAlert: true,
      );
      return;
    }

    widget.onFeedback(
      '$label active on ${widget.controller.selectedVesselId} (persisted to PostgreSQL).',
      isAlert: mode != AttackMode.nominal && widget.controller.isSpoofedActive,
    );
  }

  Future<void> _sendManualToDatabase() async {
    final vesselId = _vesselController.text.trim();
    final lat = double.tryParse(_latController.text.trim());
    final lon = double.tryParse(_lonController.text.trim());
    final speed = double.tryParse(_speedController.text.trim());
    final heading = double.tryParse(_headingController.text.trim()) ?? 135.0;

    if (vesselId.isEmpty || lat == null || lon == null || speed == null) {
      widget.onFeedback(
        'Enter valid Vessel ID, Latitude, Longitude, and Speed values.',
        isAlert: true,
      );
      return;
    }

    final point = await widget.controller.injectCustomTelemetry(
      vesselIdOverride: vesselId,
      latitude: lat,
      longitude: lon,
      reportedSpeedKnots: speed,
      headingDegrees: heading,
    );
    if (!mounted) return;
    if (point == null) {
      widget.onFeedback(
        'Database ingestion failed: ${widget.controller.errorMessage ?? 'unknown error'}',
        isAlert: true,
      );
      return;
    }

    widget.onFeedback(
      point.isSpoofed
          ? 'Persisted TelemetryPoint #${point.id ?? '-'} to PostgreSQL (SPOOFED, drift ${point.driftMeters.toStringAsFixed(1)} m).'
          : 'Persisted TelemetryPoint #${point.id ?? '-'} to PostgreSQL (NOMINAL, drift ${point.driftMeters.toStringAsFixed(1)} m).',
      isAlert: point.isSpoofed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final latest = controller.latestPoint;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        final leftPane = _AttackControlDeckCard(
          controller: controller,
          isAviation: _isAviation,
          onSelectMaritime: () => unawaited(_selectCraftMode(aviation: false)),
          onSelectAviation: () => unawaited(_selectCraftMode(aviation: true)),
          onTriggerMode: (mode, label) => unawaited(_activateMode(mode, label)),
        );

        final rightPane = _ManualDatabaseInjectorCard(
          vesselController: _vesselController,
          latController: _latController,
          lonController: _lonController,
          speedController: _speedController,
          headingController: _headingController,
          latestPoint: latest,
          isSimulating: controller.isSimulating,
          onSendToDatabase: () => unawaited(_sendManualToDatabase()),
        );

        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: leftPane),
              const SizedBox(width: 16),
              Expanded(flex: 5, child: rightPane),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            leftPane,
            const SizedBox(height: 16),
            rightPane,
          ],
        );
      },
    );
  }
}

class _AttackControlDeckCard extends StatelessWidget {
  const _AttackControlDeckCard({
    required this.controller,
    required this.isAviation,
    required this.onSelectMaritime,
    required this.onSelectAviation,
    required this.onTriggerMode,
  });

  final NavShieldController controller;
  final bool isAviation;
  final VoidCallback onSelectMaritime;
  final VoidCallback onSelectAviation;
  final void Function(AttackMode mode, String label) onTriggerMode;

  @override
  Widget build(BuildContext context) {
    final currentSeconds = controller.pollInterval.inSeconds;
    final sliderValue = currentSeconds <= 1
        ? 0.0
        : (currentSeconds <= 2 ? 1.0 : 2.0);

    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Interactive Attack Control Deck',
                    style: NavShieldTypography.display(
                      size: 19,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Target: ${controller.selectedVesselId} • Tick #${controller.tickCounter}',
                    style: NavShieldTypography.tabular(
                      size: 12,
                      color: NavShieldColors.textSecondary,
                    ),
                  ),
                ],
              ),
              _CraftTypeToggle(
                isAviation: isAviation,
                onSelectMaritime: onSelectMaritime,
                onSelectAviation: onSelectAviation,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataSourceTogglePill(
              mode: controller.dataSourceMode,
              onModeChanged: (mode) => switchDataSourceMode(controller, mode),
            ),
          ),
          const SizedBox(height: 16),
          // Live stream Play/Pause + Tick speed slider (1s / 2s / 5s).
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0x52090E1A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: NavShieldColors.cardBorderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    NavShieldPillButton(
                      label: controller.isLiveMonitoring
                          ? 'Pause Stream'
                          : 'Play Live Stream',
                      icon: controller.isLiveMonitoring
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      backgroundColor: controller.isLiveMonitoring
                          ? NavShieldColors.electricLime
                          : NavShieldColors.pureWhite,
                      foregroundColor: NavShieldColors.darkInk,
                      verticalPadding: 8,
                      onPressed: controller.toggleLiveMonitoring,
                    ),
                    const Spacer(),
                    Text(
                      'Tick Rate: ${currentSeconds}s',
                      style: NavShieldTypography.tabular(
                        size: 12,
                        weight: FontWeight.w700,
                        color: NavShieldColors.cobaltAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '1s',
                      style: NavShieldTypography.tabular(
                        size: 11,
                        color: NavShieldColors.textMuted,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: sliderValue,
                        min: 0,
                        max: 2,
                        divisions: 2,
                        activeColor: NavShieldColors.electricLime,
                        inactiveColor: NavShieldColors.slateChannel,
                        onChanged: (val) {
                          final seconds = val < 0.5 ? 1 : (val < 1.5 ? 2 : 5);
                          controller.setTickInterval(
                            Duration(seconds: seconds),
                          );
                        },
                      ),
                    ),
                    Text(
                      '5s',
                      style: NavShieldTypography.tabular(
                        size: 11,
                        color: NavShieldColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'ONE-CLICK ATTACK INJECTORS',
            style: NavShieldTypography.body(
              size: 11,
              weight: FontWeight.w700,
              color: NavShieldColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          _InjectorOptionButton(
            title: 'Nominal Cruise',
            subtitle:
                'Follow KOL -> SIN dead-reckoning trajectory within 500 m tolerance.',
            badge: 'NOMINAL',
            accent: NavShieldColors.electricLime,
            active: controller.attackMode == AttackMode.nominal,
            onPressed: () =>
                onTriggerMode(AttackMode.nominal, 'Nominal Cruise'),
          ),
          const SizedBox(height: 8),
          _InjectorOptionButton(
            title: 'Teleport Jump (+15 km)',
            subtitle:
                'Sudden 15 km coordinate jump in 2 seconds (7,500 m/s spike).',
            badge: 'CRITICAL',
            accent: NavShieldColors.neonCrimson,
            active: controller.attackMode == AttackMode.teleportJump,
            onPressed: () => onTriggerMode(
              AttackMode.teleportJump,
              'Teleport Jump (+15 km)',
            ),
          ),
          const SizedBox(height: 8),
          _InjectorOptionButton(
            title: 'Gradual Drift',
            subtitle:
                'Slow 120 m/step dead-reckoning drift crossing 500 m on step 5.',
            badge: 'FROG-BOIL',
            accent: NavShieldColors.amberWarning,
            active: controller.attackMode == AttackMode.gradualDrift,
            onPressed: () =>
                onTriggerMode(AttackMode.gradualDrift, 'Gradual Drift'),
          ),
          const SizedBox(height: 8),
          _InjectorOptionButton(
            title: 'Speed Anomaly (140 kt)',
            subtitle:
                'Impossible velocity spike (140 kt cargo / 820 kt aviation).',
            badge: 'CRITICAL',
            accent: NavShieldColors.neonCrimson,
            active: controller.attackMode == AttackMode.speedAnomaly,
            onPressed: () => onTriggerMode(
              AttackMode.speedAnomaly,
              'Speed Anomaly (140 kt)',
            ),
          ),
        ],
      ),
    );
  }
}

class _InjectorOptionButton extends StatelessWidget {
  const _InjectorOptionButton({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accent,
    required this.active,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final String badge;
  final Color accent;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? const Color(0x8018284C) : const Color(0x4D090E1A),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? accent.withValues(alpha: 0.75)
                  : NavShieldColors.cardBorderSubtle,
              width: active ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                active ? Icons.bolt_rounded : Icons.play_circle_outline_rounded,
                size: 20,
                color: accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: NavShieldTypography.display(
                        size: 14,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: NavShieldTypography.body(
                        size: 11,
                        color: NavShieldColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              StatusPillBadge(
                label: badge,
                backgroundColor: accent.withValues(alpha: 0.14),
                foregroundColor: accent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CraftTypeToggle extends StatelessWidget {
  const _CraftTypeToggle({
    required this.isAviation,
    required this.onSelectMaritime,
    required this.onSelectAviation,
  });

  final bool isAviation;
  final VoidCallback onSelectMaritime;
  final VoidCallback onSelectAviation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0x66090E1A),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: NavShieldColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CraftOptionPill(
            label: 'Maritime',
            selected: !isAviation,
            onTap: onSelectMaritime,
          ),
          _CraftOptionPill(
            label: 'Aviation',
            selected: isAviation,
            onTap: onSelectAviation,
          ),
        ],
      ),
    );
  }
}

class _CraftOptionPill extends StatelessWidget {
  const _CraftOptionPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? NavShieldColors.pureWhite : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: NavShieldTypography.body(
              size: 12,
              weight: FontWeight.w700,
              color: selected
                  ? NavShieldColors.darkInk
                  : NavShieldColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ManualDatabaseInjectorCard extends StatelessWidget {
  const _ManualDatabaseInjectorCard({
    required this.vesselController,
    required this.latController,
    required this.lonController,
    required this.speedController,
    required this.headingController,
    required this.latestPoint,
    required this.isSimulating,
    required this.onSendToDatabase,
  });

  final TextEditingController vesselController;
  final TextEditingController latController;
  final TextEditingController lonController;
  final TextEditingController speedController;
  final TextEditingController headingController;
  final TelemetryPoint? latestPoint;
  final bool isSimulating;
  final VoidCallback onSendToDatabase;

  @override
  Widget build(BuildContext context) {
    final latest = latestPoint;
    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Manual Telemetry Injector',
            style: NavShieldTypography.display(
              size: 18,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Submit custom telemetry directly to PostgreSQL via client.telemetry.ingestTelemetry().',
            style: NavShieldTypography.body(
              size: 12,
              color: NavShieldColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          _LabeledInputField(
            label: 'VESSEL / FLIGHT ID',
            controller: vesselController,
            numeric: false,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _LabeledInputField(
                  label: 'LATITUDE (°)',
                  controller: latController,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LabeledInputField(
                  label: 'LONGITUDE (°)',
                  controller: lonController,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _LabeledInputField(
                  label: 'SPEED (KNOTS)',
                  controller: speedController,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LabeledInputField(
                  label: 'HEADING (°)',
                  controller: headingController,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          NavShieldPillButton(
            label: isSimulating ? 'Sending to DB...' : 'Send to Database',
            icon: Icons.cloud_upload_outlined,
            backgroundColor: NavShieldColors.electricLime,
            foregroundColor: NavShieldColors.darkInk,
            expanded: true,
            onPressed: isSimulating ? null : onSendToDatabase,
          ),
          if (latest != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x4D090E1A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: NavShieldColors.cardBorderSubtle),
              ),
              child: Text(
                'Latest DB Row #${latest.id ?? '-'}: '
                '${latest.latitude.toStringAsFixed(4)}°, '
                '${latest.longitude.toStringAsFixed(4)}° • '
                'Drift ${latest.driftMeters.toStringAsFixed(1)} m',
                style: NavShieldTypography.tabular(
                  size: 12,
                  color: NavShieldColors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LabeledInputField extends StatelessWidget {
  const _LabeledInputField({
    required this.label,
    required this.controller,
    this.numeric = true,
  });

  final String label;
  final TextEditingController controller;
  final bool numeric;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: NavShieldTypography.body(
            size: 10,
            weight: FontWeight.w700,
            color: NavShieldColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0x66090E1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: NavShieldColors.cardBorder),
          ),
          child: TextField(
            controller: controller,
            keyboardType: numeric
                ? const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  )
                : TextInputType.text,
            style: NavShieldTypography.tabular(
              size: 13,
              weight: FontWeight.w600,
            ),
            cursorColor: NavShieldColors.electricLime,
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}
