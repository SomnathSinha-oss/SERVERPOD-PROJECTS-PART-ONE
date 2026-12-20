const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// Formats a scheduled review timestamp into a concise relative or calendar label.
String formatNextReview(DateTime nextReviewAt, {DateTime? now}) {
  final reference = (now ?? DateTime.now()).toUtc();
  final target = nextReviewAt.toUtc();
  final diff = target.difference(reference);

  if (diff.inSeconds <= 0) {
    return 'Due now';
  }
  if (diff.inHours < 1) {
    final mins = diff.inMinutes.clamp(1, 59);
    return 'In ${mins}m';
  }
  if (diff.inHours < 24) {
    return 'In ${diff.inHours}h';
  }
  if (diff.inDays == 1) {
    return 'Tomorrow';
  }
  if (diff.inDays < 30) {
    return 'In ${diff.inDays}d';
  }
  return '${_months[target.month - 1]} ${target.day}, ${target.year}';
}

/// Formats a UTC date into `Dec 13, 2026`.
String formatShortDate(DateTime dateTime) {
  final local = dateTime.toLocal();
  return '${_months[local.month - 1]} ${local.day}, ${local.year}';
}

/// Formats an ISO `YYYY-MM-DD` key into a short chart label like `Mon 13`.
String formatChartDayLabel(String isoDateKey, {bool isLast = false}) {
  if (isLast) {
    return 'Today';
  }
  final parsed = DateTime.tryParse(isoDateKey);
  if (parsed == null) {
    return isoDateKey;
  }
  return '${_weekdays[parsed.weekday - 1]} ${parsed.day}';
}

/// Formats a deck title into a safe `.json` filename slug.
String sanitizeJsonFilename(String title) {
  final slug = title
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  return '${slug.isEmpty ? 'recall_pod_deck' : slug}.json';
}
