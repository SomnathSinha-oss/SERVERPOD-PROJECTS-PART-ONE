import 'dart:math' as math;

/// Immutable outcome of a single SuperMemo-2 (SM-2) spacing calculation.
class Sm2Result {
  const Sm2Result({
    required this.easeFactor,
    required this.intervalDays,
    required this.repetitions,
    required this.nextReviewAt,
  });

  /// Updated SM-2 easiness factor (always >= 1.3).
  final double easeFactor;

  /// Next scheduled review interval in days (>= 1).
  final int intervalDays;

  /// Updated consecutive successful recall count.
  final int repetitions;

  /// Next scheduled review timestamp in UTC.
  final DateTime nextReviewAt;
}

/// Pure, deterministic implementation of the SuperMemo-2 (SM-2) algorithm.
abstract final class Sm2Service {
  /// Minimum allowed easiness factor per SM-2 specification.
  static const double minEaseFactor = 1.3;

  /// Default starting easiness factor for new cards.
  static const double defaultEaseFactor = 2.5;

  /// Calculates the updated SM-2 scheduling state for a review.
  ///
  /// [quality] must be in the inclusive range `0..5`:
  /// - `0..2`: Failed recall — resets [repetitions] to `0` and [intervalDays] to `1`.
  /// - `3..5`: Successful recall — advances interval (`1d`, `6d`, then `round(interval * easeFactor)`).
  ///
  /// The returned [Sm2Result.easeFactor] is clamped at a minimum of `1.3`.
  static Sm2Result calculate({
    required double easeFactor,
    required int intervalDays,
    required int repetitions,
    required int quality,
    DateTime? now,
  }) {
    if (quality < 0 || quality > 5) {
      throw ArgumentError.value(
        quality,
        'quality',
        'SM-2 quality rating must be between 0 and 5.',
      );
    }

    final currentEase = math.max(minEaseFactor, easeFactor);
    final currentInterval = math.max(0, intervalDays);
    final currentReps = math.max(0, repetitions);

    final int nextRepetitions;
    final int nextIntervalDays;

    if (quality < 3) {
      nextRepetitions = 0;
      nextIntervalDays = 1;
    } else {
      if (currentReps == 0) {
        nextIntervalDays = 1;
      } else if (currentReps == 1) {
        nextIntervalDays = 6;
      } else {
        nextIntervalDays = math.max(1, (currentInterval * currentEase).round());
      }
      nextRepetitions = currentReps + 1;
    }

    final qualityDiff = 5 - quality;
    final rawNextEase =
        currentEase + (0.1 - qualityDiff * (0.08 + qualityDiff * 0.02));
    final nextEaseFactor = math.max(minEaseFactor, rawNextEase);

    final referenceTime = (now ?? DateTime.now()).toUtc();
    final nextReviewAt = referenceTime.add(Duration(days: nextIntervalDays));

    return Sm2Result(
      easeFactor: nextEaseFactor,
      intervalDays: nextIntervalDays,
      repetitions: nextRepetitions,
      nextReviewAt: nextReviewAt,
    );
  }
}
