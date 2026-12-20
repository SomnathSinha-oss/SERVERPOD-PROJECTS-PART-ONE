// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:study_pod_client/study_pod_client.dart';

import '../controllers/study_controller.dart';
import '../theme/study_theme.dart';
import '../utils/formatters.dart';

/// Displays ranked peer member cards and the recent `ReputationEvent` history log.
class ReputationBoardView extends StatelessWidget {
  const ReputationBoardView({
    super.key,
    required this.controller,
    this.onOpenQuestion,
  });

  final StudyController controller;
  final ValueChanged<DoubtQuestion>? onOpenQuestion;

  @override
  Widget build(BuildContext context) {
    final ranked = List<StudyMember>.of(controller.members)
      ..sort((a, b) {
        final repCmp = b.reputationPoints.compareTo(a.reputationPoints);
        if (repCmp != 0) return repCmp;
        return b.acceptedCount.compareTo(a.acceptedCount);
      });

    final events = controller.reputationEvents;
    final totalRep = ranked.fold<int>(0, (sum, m) => sum + m.reputationPoints);
    final totalAccepted = ranked.fold<int>(
      0,
      (sum, m) => sum + m.acceptedCount,
    );
    final activeId = controller.activeMember?.id;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Reputation Leaderboard',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Earned from question upvotes (+5), answer upvotes (+10), accepted answers (+15), and resolving doubts (+2).',
                style: StudyTypography.meta(color: StudyColors.textSecondary),
              ),
              const SizedBox(height: 16),
              // Summary KPI strip
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _KpiTile(
                    label: 'MEMBERS',
                    value: '${ranked.length}',
                    color: StudyColors.cyan,
                    icon: Icons.groups_rounded,
                  ),
                  _KpiTile(
                    label: 'TOTAL REP',
                    value: '$totalRep',
                    color: StudyColors.amber,
                    icon: Icons.bolt_rounded,
                  ),
                  _KpiTile(
                    label: 'ACCEPTED',
                    value: '$totalAccepted',
                    color: StudyColors.emerald,
                    icon: Icons.verified_rounded,
                  ),
                  _KpiTile(
                    label: 'REP EVENTS',
                    value: '${events.length}',
                    color: StudyColors.textPrimary,
                    icon: Icons.history_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 820;
                  final memberList = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'RANKED PEERS',
                        style: StudyTypography.badge(
                          color: StudyColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (var i = 0; i < ranked.length; i++) ...[
                        _MemberRankCard(
                          rank: i + 1,
                          member: ranked[i],
                          isActive: ranked[i].id == activeId,
                        ),
                        if (i != ranked.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  );

                  final eventLog = _ReputationEventLog(
                    controller: controller,
                    events: events,
                    onOpenQuestion: onOpenQuestion,
                  );

                  if (!wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        memberList,
                        const SizedBox(height: 22),
                        eventLog,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: memberList),
                      const SizedBox(width: 18),
                      Expanded(flex: 5, child: eventLog),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 185,
      padding: const EdgeInsets.all(14),
      decoration: StudyDecorations.panel(
        color: StudyColors.surface,
        borderColor: StudyColors.border,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: StudyDecorations.panel(
              color: StudyColors.surfaceElevated,
              borderColor: StudyColors.border,
              radius: StudyRadii.sm,
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: StudyTypography.voteCount(color: color, fontSize: 19),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: StudyTypography.badge(
                  color: StudyColors.textMuted,
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MemberRankCard extends StatelessWidget {
  const _MemberRankCard({
    required this.rank,
    required this.member,
    required this.isActive,
  });

  final int rank;
  final StudyMember member;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final isTop = rank == 1;
    final rankColor = switch (rank) {
      1 => StudyColors.amber,
      2 => StudyColors.cyan,
      3 => StudyColors.emerald,
      _ => StudyColors.textMuted,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: StudyDecorations.panel(
        color: StudyColors.surface,
        borderColor: isTop
            ? StudyColors.amberBorder
            : (isActive ? StudyColors.cyanBorder : StudyColors.border),
        radius: StudyRadii.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Rank badge
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: StudyDecorations.pill(
                  backgroundColor: isTop
                      ? StudyColors.amberTint
                      : StudyColors.surfaceElevated,
                  borderColor: isTop
                      ? StudyColors.amberBorder
                      : StudyColors.border,
                  radius: StudyRadii.sm,
                ),
                child: Text(
                  '#$rank',
                  style: StudyTypography.reputation(
                    color: rankColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Name & handle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          member.displayName,
                          style: const TextStyle(
                            color: StudyColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: StudyDecorations.pill(
                              backgroundColor: StudyColors.cyanTint,
                              borderColor: StudyColors.cyanBorder,
                            ),
                            child: Text(
                              'YOU',
                              style: StudyTypography.badge(
                                color: StudyColors.cyan,
                                fontSize: 9,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          member.handle,
                          style: StudyTypography.meta(
                            color: StudyColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: StudyDecorations.pill(
                            backgroundColor: StudyColors.surfaceElevated,
                            borderColor: StudyColors.border,
                          ),
                          child: Text(
                            member.department,
                            style: StudyTypography.badge(
                              color: StudyColors.cyan,
                              fontSize: 9.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Reputation score
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${member.reputationPoints}',
                    style: StudyTypography.voteCount(
                      color: StudyColors.amber,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    'REP',
                    style: StudyTypography.badge(
                      color: StudyColors.textMuted,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _StatPair(
                label: 'Accepted',
                value: '${member.acceptedCount}',
                color: StudyColors.emerald,
              ),
              _StatPair(
                label: 'Q / A Ratio',
                value: '${member.questionsCount} / ${member.answersCount}',
                color: StudyColors.textPrimary,
              ),
              _StatPair(
                label: 'Joined',
                value: formatRelativeTime(member.createdAt),
                color: StudyColors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPair extends StatelessWidget {
  const _StatPair({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ',
          style: StudyTypography.meta(
            color: StudyColors.textMuted,
            fontSize: 11.5,
          ),
        ),
        Text(
          value,
          style: StudyTypography.answerCount(color: color, fontSize: 12),
        ),
      ],
    );
  }
}

class _ReputationEventLog extends StatelessWidget {
  const _ReputationEventLog({
    required this.controller,
    required this.events,
    this.onOpenQuestion,
  });

  final StudyController controller;
  final List<ReputationEvent> events;
  final ValueChanged<DoubtQuestion>? onOpenQuestion;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'RECENT ACTIVITY LOG',
          style: StudyTypography.badge(color: StudyColors.textSecondary),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: StudyDecorations.panel(
            color: StudyColors.surface,
            borderColor: StudyColors.border,
            radius: StudyRadii.md,
          ),
          child: events.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No reputation events recorded yet.',
                    style: StudyTypography.meta(),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: events.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final ev = events[index];
                    final member = controller.memberById(ev.memberId);
                    final target = controller.questionById(ev.targetId);
                    final deltaColor = reputationDeltaColor(ev.delta);

                    return InkWell(
                      onTap: (target != null && onOpenQuestion != null)
                          ? () => onOpenQuestion!(target)
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              alignment: Alignment.center,
                              decoration: StudyDecorations.pill(
                                backgroundColor: deltaColor.withValues(
                                  alpha: 0.12,
                                ),
                                borderColor: deltaColor.withValues(alpha: 0.4),
                              ),
                              child: Text(
                                formatSignedDelta(ev.delta),
                                style: StudyTypography.reputation(
                                  color: deltaColor,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          reputationReasonLabel(ev.reason),
                                          style: const TextStyle(
                                            color: StudyColors.textPrimary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        formatRelativeTime(ev.createdAt),
                                        style: StudyTypography.meta(
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    member?.handle ?? '@peer',
                                    style: StudyTypography.meta(
                                      color: StudyColors.cyan,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  if (target != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      target.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: StudyTypography.meta(
                                        color: StudyColors.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
