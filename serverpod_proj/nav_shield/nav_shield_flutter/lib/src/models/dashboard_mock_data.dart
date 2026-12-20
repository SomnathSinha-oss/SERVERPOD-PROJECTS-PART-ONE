/// Channel integrity state for the GNSS & sensor lock matrix.
enum GnssChannelStatus {
  locked,
  nominal,
  spoofed,
}

/// Severity classification for telemetry feed rows.
enum AlertSeverity {
  nominal,
  low,
  medium,
  critical,
}

/// Represents a single GNSS constellation channel or hull sensor node.
class GnssSensorChannel {
  const GnssSensorChannel({
    required this.id,
    required this.constellation,
    required this.snrDb,
    required this.status,
  });

  final String id;
  final String constellation;
  final double snrDb;
  final GnssChannelStatus status;
}

/// Represents a telemetry / alert row in the center-bottom feed table.
class TelemetryFeedItem {
  const TelemetryFeedItem({
    required this.vesselId,
    required this.timestampLabel,
    required this.reportedSpeedKnots,
    required this.calculatedSpeedKnots,
    required this.driftMeters,
    required this.severity,
    required this.isSpoofed,
  });

  final String vesselId;
  final String timestampLabel;
  final double reportedSpeedKnots;
  final double calculatedSpeedKnots;
  final double driftMeters;
  final AlertSeverity severity;
  final bool isSpoofed;
}

/// Active vessel/corridor state rendered across the NavShield bento dashboard.
class ActiveCraftSnapshot {
  const ActiveCraftSnapshot({
    required this.vesselId,
    required this.originCode,
    required this.destinationCode,
    required this.corridorName,
    required this.latitude,
    required this.longitude,
    required this.timestampLabel,
    required this.headingDegrees,
    required this.speedKnots,
    required this.gnssStatusLabel,
    required this.integrityPercent,
    required this.progressFraction,
    required this.driftMeters,
    required this.isSpoofed,
    required this.channels,
    required this.feedItems,
  });

  final String vesselId;
  final String originCode;
  final String destinationCode;
  final String corridorName;
  final double latitude;
  final double longitude;
  final String timestampLabel;
  final double headingDegrees;
  final double speedKnots;
  final String gnssStatusLabel;
  final int integrityPercent;
  final double progressFraction;
  final double driftMeters;
  final bool isSpoofed;
  final List<GnssSensorChannel> channels;
  final List<TelemetryFeedItem> feedItems;
}

/// Clean placeholder snapshots for Phase 2 UI presentation and interactive demo.
abstract final class DashboardMockData {
  static const List<String> navTabs = [
    'Dashboard',
    'Live Radar',
    'Alerts',
    'Simulator',
    'Settings',
  ];

  static final ActiveCraftSnapshot nominalSnapshot = ActiveCraftSnapshot(
    vesselId: 'MV-HORIZON-01',
    originCode: 'KOL',
    destinationCode: 'SIN',
    corridorName: 'Bay of Bengal -> Malacca Strait',
    latitude: 11.4286,
    longitude: 92.7341,
    timestampLabel: '14:50:18 UTC',
    headingDegrees: 132.4,
    speedKnots: 18.6,
    gnssStatusLabel: 'DUAL-BAND LOCK',
    integrityPercent: 98,
    progressFraction: 0.62,
    driftMeters: 14.2,
    isSpoofed: false,
    channels: _nominalChannels,
    feedItems: _nominalFeed,
  );

  static final ActiveCraftSnapshot spoofedSnapshot = ActiveCraftSnapshot(
    vesselId: 'MV-HORIZON-01',
    originCode: 'KOL',
    destinationCode: 'SIN',
    corridorName: 'Bay of Bengal -> Malacca Strait',
    latitude: 12.9840,
    longitude: 95.1120,
    timestampLabel: '14:51:04 UTC',
    headingDegrees: 132.4,
    speedKnots: 18.6,
    gnssStatusLabel: 'SPOOF ANOMALY',
    integrityPercent: 42,
    progressFraction: 0.64,
    driftMeters: 14820.5,
    isSpoofed: true,
    channels: _spoofedChannels,
    feedItems: _spoofedFeed,
  );

  static const List<GnssSensorChannel> _nominalChannels = [
    GnssSensorChannel(
      id: 'G04',
      constellation: 'GPS',
      snrDb: 44.2,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'G11',
      constellation: 'GPS',
      snrDb: 42.8,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'E08',
      constellation: 'GAL',
      snrDb: 41.5,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'R14',
      constellation: 'GLO',
      snrDb: 36.1,
      status: GnssChannelStatus.nominal,
    ),
    GnssSensorChannel(
      id: 'B09',
      constellation: 'BDS',
      snrDb: 38.4,
      status: GnssChannelStatus.nominal,
    ),
    GnssSensorChannel(
      id: 'IMU',
      constellation: 'INS',
      snrDb: 49.0,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'G22',
      constellation: 'GPS',
      snrDb: 43.0,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'E19',
      constellation: 'GAL',
      snrDb: 40.2,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'R03',
      constellation: 'GLO',
      snrDb: 35.7,
      status: GnssChannelStatus.nominal,
    ),
    GnssSensorChannel(
      id: 'L1C',
      constellation: 'ANT',
      snrDb: 46.5,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'L5A',
      constellation: 'ANT',
      snrDb: 45.1,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'AIS',
      constellation: 'VHF',
      snrDb: 37.9,
      status: GnssChannelStatus.nominal,
    ),
    GnssSensorChannel(
      id: 'G27',
      constellation: 'GPS',
      snrDb: 39.8,
      status: GnssChannelStatus.nominal,
    ),
    GnssSensorChannel(
      id: 'E24',
      constellation: 'GAL',
      snrDb: 43.6,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'R21',
      constellation: 'GLO',
      snrDb: 34.4,
      status: GnssChannelStatus.nominal,
    ),
    GnssSensorChannel(
      id: 'B16',
      constellation: 'BDS',
      snrDb: 41.0,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'MAG',
      constellation: 'HDG',
      snrDb: 48.0,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'BAR',
      constellation: 'ALT',
      snrDb: 39.0,
      status: GnssChannelStatus.nominal,
    ),
  ];

  static const List<GnssSensorChannel> _spoofedChannels = [
    GnssSensorChannel(
      id: 'G04',
      constellation: 'GPS',
      snrDb: 58.9,
      status: GnssChannelStatus.spoofed,
    ),
    GnssSensorChannel(
      id: 'G11',
      constellation: 'GPS',
      snrDb: 57.4,
      status: GnssChannelStatus.spoofed,
    ),
    GnssSensorChannel(
      id: 'E08',
      constellation: 'GAL',
      snrDb: 41.5,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'R14',
      constellation: 'GLO',
      snrDb: 19.2,
      status: GnssChannelStatus.spoofed,
    ),
    GnssSensorChannel(
      id: 'B09',
      constellation: 'BDS',
      snrDb: 38.4,
      status: GnssChannelStatus.nominal,
    ),
    GnssSensorChannel(
      id: 'IMU',
      constellation: 'INS',
      snrDb: 49.0,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'G22',
      constellation: 'GPS',
      snrDb: 59.3,
      status: GnssChannelStatus.spoofed,
    ),
    GnssSensorChannel(
      id: 'E19',
      constellation: 'GAL',
      snrDb: 40.2,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'R03',
      constellation: 'GLO',
      snrDb: 21.0,
      status: GnssChannelStatus.spoofed,
    ),
    GnssSensorChannel(
      id: 'L1C',
      constellation: 'ANT',
      snrDb: 55.1,
      status: GnssChannelStatus.spoofed,
    ),
    GnssSensorChannel(
      id: 'L5A',
      constellation: 'ANT',
      snrDb: 45.1,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'AIS',
      constellation: 'VHF',
      snrDb: 37.9,
      status: GnssChannelStatus.nominal,
    ),
    GnssSensorChannel(
      id: 'G27',
      constellation: 'GPS',
      snrDb: 56.8,
      status: GnssChannelStatus.spoofed,
    ),
    GnssSensorChannel(
      id: 'E24',
      constellation: 'GAL',
      snrDb: 43.6,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'R21',
      constellation: 'GLO',
      snrDb: 34.4,
      status: GnssChannelStatus.nominal,
    ),
    GnssSensorChannel(
      id: 'B16',
      constellation: 'BDS',
      snrDb: 41.0,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'MAG',
      constellation: 'HDG',
      snrDb: 48.0,
      status: GnssChannelStatus.locked,
    ),
    GnssSensorChannel(
      id: 'BAR',
      constellation: 'ALT',
      snrDb: 39.0,
      status: GnssChannelStatus.nominal,
    ),
  ];

  static const List<TelemetryFeedItem> _nominalFeed = [
    TelemetryFeedItem(
      vesselId: 'MV-HORIZON-01',
      timestampLabel: '14:50:18',
      reportedSpeedKnots: 18.6,
      calculatedSpeedKnots: 18.5,
      driftMeters: 14.2,
      severity: AlertSeverity.nominal,
      isSpoofed: false,
    ),
    TelemetryFeedItem(
      vesselId: 'AIR-812',
      timestampLabel: '14:49:52',
      reportedSpeedKnots: 462.0,
      calculatedSpeedKnots: 461.4,
      driftMeters: 28.7,
      severity: AlertSeverity.nominal,
      isSpoofed: false,
    ),
    TelemetryFeedItem(
      vesselId: 'MV-TITAN-09',
      timestampLabel: '14:48:30',
      reportedSpeedKnots: 14.2,
      calculatedSpeedKnots: 22.8,
      driftMeters: 742.0,
      severity: AlertSeverity.low,
      isSpoofed: true,
    ),
    TelemetryFeedItem(
      vesselId: 'FLT-204',
      timestampLabel: '14:46:11',
      reportedSpeedKnots: 485.0,
      calculatedSpeedKnots: 812.5,
      driftMeters: 3190.4,
      severity: AlertSeverity.medium,
      isSpoofed: true,
    ),
    TelemetryFeedItem(
      vesselId: 'MV-HORIZON-01',
      timestampLabel: '14:45:00',
      reportedSpeedKnots: 18.6,
      calculatedSpeedKnots: 18.6,
      driftMeters: 9.8,
      severity: AlertSeverity.nominal,
      isSpoofed: false,
    ),
  ];

  static const List<TelemetryFeedItem> _spoofedFeed = [
    TelemetryFeedItem(
      vesselId: 'MV-HORIZON-01',
      timestampLabel: '14:51:04',
      reportedSpeedKnots: 18.6,
      calculatedSpeedKnots: 1942.0,
      driftMeters: 14820.5,
      severity: AlertSeverity.critical,
      isSpoofed: true,
    ),
    TelemetryFeedItem(
      vesselId: 'MV-HORIZON-01',
      timestampLabel: '14:50:54',
      reportedSpeedKnots: 18.6,
      calculatedSpeedKnots: 1128.4,
      driftMeters: 9210.2,
      severity: AlertSeverity.critical,
      isSpoofed: true,
    ),
    TelemetryFeedItem(
      vesselId: 'MV-HORIZON-01',
      timestampLabel: '14:50:18',
      reportedSpeedKnots: 18.6,
      calculatedSpeedKnots: 18.5,
      driftMeters: 14.2,
      severity: AlertSeverity.nominal,
      isSpoofed: false,
    ),
    TelemetryFeedItem(
      vesselId: 'AIR-812',
      timestampLabel: '14:49:52',
      reportedSpeedKnots: 462.0,
      calculatedSpeedKnots: 461.4,
      driftMeters: 28.7,
      severity: AlertSeverity.nominal,
      isSpoofed: false,
    ),
    TelemetryFeedItem(
      vesselId: 'FLT-204',
      timestampLabel: '14:46:11',
      reportedSpeedKnots: 485.0,
      calculatedSpeedKnots: 812.5,
      driftMeters: 3190.4,
      severity: AlertSeverity.medium,
      isSpoofed: true,
    ),
  ];
}
