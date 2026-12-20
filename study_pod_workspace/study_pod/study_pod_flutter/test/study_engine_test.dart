import 'package:flutter_test/flutter_test.dart';
import 'package:study_pod/controllers/study_controller.dart';
import 'package:study_pod/services/study_engine.dart';
import 'package:study_pod/utils/formatters.dart';
import 'package:study_pod_client/study_pod_client.dart';

void main() {
  group('parseLatexSegments', () {
    test('returns plainText segment for ordinary prose', () {
      final segments = parseLatexSegments(
        'Ohm law relates voltage and current.',
      );
      expect(segments, [
        const LatexSegment(
          type: LatexSegmentType.plainText,
          content: 'Ohm law relates voltage and current.',
        ),
      ]);
    });

    test('splits mixed prose, inline math, and block math accurately', () {
      const input =
          r'Gain is $V_{out}/V_{in}$ and resonant frequency is $$f_0 = \frac{1}{2\pi RC}$$ in steady state.';
      final segments = parseLatexSegments(input);

      expect(segments, [
        const LatexSegment(
          type: LatexSegmentType.plainText,
          content: 'Gain is ',
        ),
        const LatexSegment(
          type: LatexSegmentType.inlineMath,
          content: r'V_{out}/V_{in}',
        ),
        const LatexSegment(
          type: LatexSegmentType.plainText,
          content: ' and resonant frequency is ',
        ),
        const LatexSegment(
          type: LatexSegmentType.blockMath,
          content: r'f_0 = \frac{1}{2\pi RC}',
        ),
        const LatexSegment(
          type: LatexSegmentType.plainText,
          content: ' in steady state.',
        ),
      ]);
    });

    test('handles multi-line block math', () {
      const input =
          'Start\n\$\$\n\\int_0^1 x^2 \\, dx\n= \\frac{1}{3}\n\$\$\nEnd';
      final segments = parseLatexSegments(input);
      expect(segments.length, 3);
      expect(segments[1].type, LatexSegmentType.blockMath);
      expect(segments[1].content, contains(r'\int_0^1 x^2'));
    });

    test('safely preserves unmatched dollar signs and currency values', () {
      expect(
        parseLatexSegments(r'The board costs $50 total.'),
        [
          const LatexSegment(
            type: LatexSegmentType.plainText,
            content: r'The board costs $50 total.',
          ),
        ],
      );

      expect(
        parseLatexSegments(r'Budget is $5 and $10 respectively.'),
        [
          const LatexSegment(
            type: LatexSegmentType.plainText,
            content: r'Budget is $5 and $10 respectively.',
          ),
        ],
      );

      expect(
        parseLatexSegments(r'Unmatched $$f_0 = 1/(2\pi RC)'),
        [
          const LatexSegment(
            type: LatexSegmentType.plainText,
            content: r'Unmatched $$f_0 = 1/(2\pi RC)',
          ),
        ],
      );

      expect(
        parseLatexSegments(r'Escaped price is \$25.'),
        [
          const LatexSegment(
            type: LatexSegmentType.plainText,
            content: r'Escaped price is $25.',
          ),
        ],
      );
    });

    test('captures malformed block math without throwing', () {
      final segments = parseLatexSegments(r'$$\frac{1}{$$');
      expect(segments, [
        const LatexSegment(
          type: LatexSegmentType.blockMath,
          content: r'\frac{1}{',
        ),
      ]);
    });
  });

  group('reputation scoring rules', () {
    test('awards +5 for question upvote and -2 for downvote', () {
      final up = computeQuestionVoteEffect(previousVote: 0, requestedDelta: 1);
      expect(up.voteScoreDelta, 1);
      expect(up.reputationDelta, 5);
      expect(up.reason, ReputationRules.reasonQuestionUpvote);

      final down = computeQuestionVoteEffect(
        previousVote: 0,
        requestedDelta: -1,
      );
      expect(down.voteScoreDelta, -1);
      expect(down.reputationDelta, -2);
      expect(down.reason, ReputationRules.reasonDownvote);
    });

    test(
      'awards +10 for answer upvote and reverses cleanly on toggle/switch',
      () {
        final up = computeAnswerVoteEffect(previousVote: 0, requestedDelta: 1);
        expect(up.voteScoreDelta, 1);
        expect(up.reputationDelta, 10);
        expect(up.reason, ReputationRules.reasonAnswerUpvote);

        final toggleOff = computeAnswerVoteEffect(
          previousVote: 1,
          requestedDelta: 1,
        );
        expect(toggleOff.voteScoreDelta, -1);
        expect(toggleOff.reputationDelta, -10);

        final switchToDown = computeAnswerVoteEffect(
          previousVote: 1,
          requestedDelta: -1,
        );
        expect(switchToDown.voteScoreDelta, -2);
        expect(switchToDown.reputationDelta, -12);
      },
    );

    test('clamps reputation so member score never drops below 0', () {
      expect(ReputationRules.applyDelta(1, -2), 0);
      expect(ReputationRules.applyDelta(0, -15), 0);
      expect(ReputationRules.applyDelta(10, 5), 15);
    });

    test(
      'awards +15 accepted answer, +2 bonus, and reverses +15 on switch',
      () async {
        const uuid = Uuid();
        final asker = StudyMember(
          id: uuid.v4obj(),
          displayName: 'Asker',
          handle: '@asker',
          department: 'ECE',
          reputationPoints: 10,
        );
        final alice = StudyMember(
          id: uuid.v4obj(),
          displayName: 'Alice',
          handle: '@alice',
          department: 'CSE',
          reputationPoints: 20,
        );
        final bob = StudyMember(
          id: uuid.v4obj(),
          displayName: 'Bob',
          handle: '@bob',
          department: 'Mathematics',
          reputationPoints: 30,
        );

        final q = DoubtQuestion(
          id: uuid.v4obj(),
          authorId: asker.id!,
          title: 'Test doubt',
          bodyMarkdown: r'Derive $x^2$',
          subjectTag: 'Algorithms',
          tags: 'test',
        );
        final a1 = DoubtAnswer(
          id: uuid.v4obj(),
          questionId: q.id!,
          authorId: alice.id!,
          bodyMarkdown: 'Answer 1',
        );
        final a2 = DoubtAnswer(
          id: uuid.v4obj(),
          questionId: q.id!,
          authorId: bob.id!,
          bodyMarkdown: 'Answer 2',
        );

        final controller = InMemoryStudyController(
          members: [asker, alice, bob],
          questions: [q],
          answers: [a1, a2],
        );

        // Accept Alice's answer first -> +15 to Alice, +2 bonus to Asker.
        await controller.acceptAnswer(questionId: q.id!, answerId: a1.id!);
        expect(controller.memberById(alice.id!)!.reputationPoints, 35);
        expect(controller.memberById(alice.id!)!.acceptedCount, 1);
        expect(controller.memberById(asker.id!)!.reputationPoints, 12);
        expect(controller.questionById(q.id!)!.isResolved, isTrue);
        expect(controller.questionById(q.id!)!.acceptedAnswerId, a1.id);

        // Switch accepted answer to Bob -> -15 from Alice, +15 to Bob, no second +2 bonus.
        await controller.acceptAnswer(questionId: q.id!, answerId: a2.id!);
        expect(controller.memberById(alice.id!)!.reputationPoints, 20);
        expect(controller.memberById(alice.id!)!.acceptedCount, 0);
        expect(controller.memberById(bob.id!)!.reputationPoints, 45);
        expect(controller.memberById(bob.id!)!.acceptedCount, 1);
        expect(controller.memberById(asker.id!)!.reputationPoints, 12);
        expect(controller.questionById(q.id!)!.acceptedAnswerId, a2.id);
      },
    );
  });

  group('deterministic answer sorting', () {
    test('pins accepted first, then voteScore desc, then createdAt asc', () {
      const uuid = Uuid();
      final qId = uuid.v4obj();
      final authorId = uuid.v4obj();
      final t0 = DateTime.utc(2026, 1, 1, 10, 0);

      final aAcceptedLowScore = DoubtAnswer(
        id: uuid.v4obj(),
        questionId: qId,
        authorId: authorId,
        bodyMarkdown: 'accepted',
        voteScore: 1,
        isAccepted: true,
        createdAt: t0.add(const Duration(hours: 3)),
      );
      final aHighScore = DoubtAnswer(
        id: uuid.v4obj(),
        questionId: qId,
        authorId: authorId,
        bodyMarkdown: 'high',
        voteScore: 12,
        isAccepted: false,
        createdAt: t0.add(const Duration(hours: 2)),
      );
      final aMidOlder = DoubtAnswer(
        id: uuid.v4obj(),
        questionId: qId,
        authorId: authorId,
        bodyMarkdown: 'mid older',
        voteScore: 5,
        isAccepted: false,
        createdAt: t0,
      );
      final aMidNewer = DoubtAnswer(
        id: uuid.v4obj(),
        questionId: qId,
        authorId: authorId,
        bodyMarkdown: 'mid newer',
        voteScore: 5,
        isAccepted: false,
        createdAt: t0.add(const Duration(hours: 1)),
      );

      final sorted = sortAnswers([
        aMidNewer,
        aHighScore,
        aAcceptedLowScore,
        aMidOlder,
      ]);

      expect(
        sorted.map((a) => a.bodyMarkdown).toList(),
        ['accepted', 'high', 'mid older', 'mid newer'],
      );
    });
  });

  group('buildDoubtsCsv', () {
    test('prepends UTF-8 BOM and writes expected archive headers', () {
      const uuid = Uuid();
      final member = StudyMember(
        id: uuid.v4obj(),
        displayName: 'Ananya',
        handle: '@ananya_ece',
        department: 'ECE',
      );
      final q = DoubtQuestion(
        id: uuid.v4obj(),
        authorId: member.id!,
        title: 'Wien-bridge, f₀ = 1/(2πRC)',
        bodyMarkdown: 'Body',
        subjectTag: 'Analog Electronics',
        tags: 'oscillator, rc',
        voteScore: 12,
        isResolved: true,
        createdAt: DateTime.utc(2026, 12, 20, 12, 0),
      );

      final csv = buildDoubtsCsv(
        questions: [q],
        resolveMember: (_) => member,
        countAnswers: (_) => 2,
      );

      expect(csv.startsWith('\uFEFF'), isTrue);
      final lines = csv.substring(1).trim().split('\n');
      expect(
        lines.first,
        'questionId,subjectTag,title,authorHandle,voteScore,answerCount,isResolved,tags,createdAt',
      );
      expect(lines[1], contains('"Wien-bridge, f₀ = 1/(2πRC)"'));
      expect(lines[1], contains('@ananya_ece,12,2,true'));
    });
  });
}
