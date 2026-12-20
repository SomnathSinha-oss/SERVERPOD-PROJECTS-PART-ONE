import 'package:recall_pod_server/src/services/sm2_service.dart';
import 'package:test/test.dart';

void main() {
  final fixedNow = DateTime.utc(2026, 12, 13, 10, 0);

  group('Given Sm2Service.calculate', () {
    test(
      'when quality is below 3 (0, 1, or 2) then resets repetitions to 0 and interval to 1',
      () {
        for (final q in [0, 1, 2]) {
          final result = Sm2Service.calculate(
            easeFactor: 2.5,
            intervalDays: 15,
            repetitions: 4,
            quality: q,
            now: fixedNow,
          );

          expect(result.repetitions, 0);
          expect(result.intervalDays, 1);
          expect(result.nextReviewAt, fixedNow.add(const Duration(days: 1)));
          expect(result.easeFactor, lessThan(2.5));
          expect(result.easeFactor, greaterThanOrEqualTo(1.3));
        }
      },
    );

    test(
      'when quality is 3 then advances repetitions while lowering easeFactor',
      () {
        final result = Sm2Service.calculate(
          easeFactor: 2.5,
          intervalDays: 6,
          repetitions: 2,
          quality: 3,
          now: fixedNow,
        );

        expect(result.repetitions, 3);
        expect(result.intervalDays, 15);
        expect(result.easeFactor, closeTo(2.36, 1e-9));
        expect(result.nextReviewAt, fixedNow.add(const Duration(days: 15)));
      },
    );

    test(
      'when easeFactor drops repeatedly on quality 0 then clamps at 1.3',
      () {
        var ease = 1.4;
        for (var i = 0; i < 5; i++) {
          final result = Sm2Service.calculate(
            easeFactor: ease,
            intervalDays: 6,
            repetitions: 2,
            quality: 0,
            now: fixedNow,
          );
          ease = result.easeFactor;
        }

        expect(ease, 1.3);
      },
    );

    test(
      'when quality >= 3 across consecutive repetitions then advances 1d -> 6d -> round(interval * ease)',
      () {
        final first = Sm2Service.calculate(
          easeFactor: 2.5,
          intervalDays: 0,
          repetitions: 0,
          quality: 4,
          now: fixedNow,
        );
        expect(first.repetitions, 1);
        expect(first.intervalDays, 1);
        expect(first.easeFactor, closeTo(2.5, 1e-9));

        final second = Sm2Service.calculate(
          easeFactor: first.easeFactor,
          intervalDays: first.intervalDays,
          repetitions: first.repetitions,
          quality: 4,
          now: fixedNow,
        );
        expect(second.repetitions, 2);
        expect(second.intervalDays, 6);

        final third = Sm2Service.calculate(
          easeFactor: second.easeFactor,
          intervalDays: second.intervalDays,
          repetitions: second.repetitions,
          quality: 5,
          now: fixedNow,
        );
        expect(third.repetitions, 3);
        expect(third.intervalDays, (6 * second.easeFactor).round());
        expect(third.easeFactor, closeTo(2.6, 1e-9));
        expect(
          third.nextReviewAt,
          fixedNow.add(Duration(days: third.intervalDays)),
        );
      },
    );

    test('when quality is outside 0..5 then throws ArgumentError', () {
      expect(
        () => Sm2Service.calculate(
          easeFactor: 2.5,
          intervalDays: 0,
          repetitions: 0,
          quality: -1,
        ),
        throwsArgumentError,
      );
      expect(
        () => Sm2Service.calculate(
          easeFactor: 2.5,
          intervalDays: 0,
          repetitions: 0,
          quality: 6,
        ),
        throwsArgumentError,
      );
    });
  });
}
