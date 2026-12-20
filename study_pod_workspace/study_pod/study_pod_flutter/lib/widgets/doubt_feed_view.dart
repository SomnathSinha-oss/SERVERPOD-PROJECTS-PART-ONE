// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:study_pod_client/study_pod_client.dart';

import '../controllers/study_controller.dart';
import '../theme/study_theme.dart';
import '../utils/formatters.dart';
import 'latex_content_view.dart';

/// Dense StackOverflow-lite doubt feed with telemetry pills, LaTeX previews,
/// subject/topic badges, and reputation readouts.
class DoubtFeedView extends StatelessWidget {
  const DoubtFeedView({
    super.key,
    required this.controller,
    required this.questions,
    required this.onOpenQuestion,
    required this.onAskDoubt,
    this.onResetFilters,
    this.hasActiveFilters = false,
    this.heading = 'All Doubts',
  });

  final StudyController controller;
  final List<DoubtQuestion> questions;
  final ValueChanged<DoubtQuestion> onOpenQuestion;
  final VoidCallback onAskDoubt;
  final VoidCallback? onResetFilters;
  final bool hasActiveFilters;
  final String heading;

  @override
  Widget build(BuildContext context) {
    final resolvedCount = questions.where((q) => q.isResolved).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Feed summary header
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        heading,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(width: 10),
                      _CountPill(
                        text: '${questions.length} doubts',
                        color: StudyColors.cyan,
                        bg: StudyColors.cyanTint,
                        border: StudyColors.cyanBorder,
                      ),
                      const SizedBox(width: 6),
                      _CountPill(
                        text: '$resolvedCount resolved',
                        color: StudyColors.emerald,
                        bg: StudyColors.emeraldTint,
                        border: StudyColors.emeraldBorder,
                      ),
                    ],
                  ),
                  if (hasActiveFilters && onResetFilters != null)
                    TextButton.icon(
                      onPressed: onResetFilters,
                      icon: const Icon(Icons.filter_alt_off_outlined, size: 15),
                      label: const Text('Reset filters'),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (questions.isEmpty)
                _EmptyFeedCard(
                  hasActiveFilters: hasActiveFilters,
                  onAskDoubt: onAskDoubt,
                  onResetFilters: onResetFilters,
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: questions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    final answers = q.id != null
                        ? controller.answersForQuestion(q.id!)
                        : const <DoubtAnswer>[];
                    final author = controller.memberById(q.authorId);
                    return _DoubtFeedCard(
                      question: q,
                      answerCount: answers.length,
                      author: author,
                      onTap: () => onOpenQuestion(q),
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

class _DoubtFeedCard extends StatefulWidget {
  const _DoubtFeedCard({
    required this.question,
    required this.answerCount,
    required this.author,
    required this.onTap,
  });

  final DoubtQuestion question;
  final int answerCount;
  final StudyMember? author;
  final VoidCallback onTap;

  @override
  State<_DoubtFeedCard> createState() => _DoubtFeedCardState();
}

class _DoubtFeedCardState extends State<_DoubtFeedCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final tags = parseTags(q.tags);
    final isResolved = q.isResolved;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: _hovered ? StudyColors.surfaceHover : StudyColors.surface,
        borderRadius: StudyRadii.mdAll,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: StudyRadii.mdAll,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: StudyRadii.mdAll,
              border: Border.all(
                color: isResolved
                    ? (_hovered
                          ? StudyColors.emerald
                          : StudyColors.emeraldBorder)
                    : (_hovered
                          ? StudyColors.borderStrong
                          : StudyColors.border),
                width: 1,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stacked = constraints.maxWidth < 540;
                final telemetry = _FeedTelemetryColumn(
                  voteScore: q.voteScore,
                  answerCount: widget.answerCount,
                  isResolved: isResolved,
                  horizontal: stacked,
                );

                final body = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status + Subject top line
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (isResolved)
                          _StatusBadge(
                            icon: Icons.verified_rounded,
                            label: 'RESOLVED',
                            color: StudyColors.emerald,
                            bg: StudyColors.emeraldTint,
                            border: StudyColors.emeraldBorder,
                          )
                        else if (widget.answerCount == 0)
                          _StatusBadge(
                            icon: Icons.priority_high_rounded,
                            label: 'NEEDS ANSWER',
                            color: StudyColors.crimson,
                            bg: StudyColors.crimsonTint,
                            border: StudyColors.crimsonBorder,
                          )
                        else
                          _StatusBadge(
                            icon: Icons.forum_outlined,
                            label: 'OPEN',
                            color: StudyColors.amber,
                            bg: StudyColors.amberTint,
                            border: StudyColors.amberBorder,
                          ),
                        _SubjectChip(subject: q.subjectTag),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Question title with inline LaTeX support
                    LatexInlineText(
                      content: q.title,
                      style: const TextStyle(
                        color: StudyColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.32,
                      ),
                      mathFontSize: 15.5,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 6),
                    // Rendered LaTeX preview snippet
                    LatexInlineText(
                      content: q.bodyMarkdown,
                      style: const TextStyle(
                        color: StudyColors.textSecondary,
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                      mathFontSize: 13,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    // Tags + Author meta footer
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            for (final tag in tags) _TopicTagPill(tag: tag),
                          ],
                        ),
                        _AuthorMetaChip(
                          member: widget.author,
                          timestamp: q.createdAt,
                        ),
                      ],
                    ),
                  ],
                );

                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [telemetry, const SizedBox(height: 12), body],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    telemetry,
                    const SizedBox(width: 16),
                    Expanded(child: body),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedTelemetryColumn extends StatelessWidget {
  const _FeedTelemetryColumn({
    required this.voteScore,
    required this.answerCount,
    required this.isResolved,
    required this.horizontal,
  });

  final int voteScore;
  final int answerCount;
  final bool isResolved;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final voteColor = voteScore > 0
        ? StudyColors.emerald
        : voteScore < 0
        ? StudyColors.crimson
        : StudyColors.textSecondary;

    final answersBg = isResolved
        ? StudyColors.emeraldTint
        : StudyColors.surfaceElevated;
    final answersBorder = isResolved
        ? StudyColors.emeraldBorder
        : (answerCount == 0 ? StudyColors.crimsonBorder : StudyColors.border);
    final answersColor = isResolved
        ? StudyColors.emerald
        : (answerCount == 0 ? StudyColors.crimson : StudyColors.textPrimary);

    final votePill = Container(
      width: horizontal ? null : 74,
      padding: EdgeInsets.symmetric(
        horizontal: horizontal ? 10 : 6,
        vertical: horizontal ? 6 : 8,
      ),
      decoration: StudyDecorations.panel(
        color: StudyColors.surfaceElevated,
        borderColor: StudyColors.border,
        radius: StudyRadii.sm,
      ),
      child: horizontal
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$voteScore',
                  style: StudyTypography.voteCount(
                    color: voteColor,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(width: 5),
                Text('votes', style: StudyTypography.meta(fontSize: 11)),
              ],
            )
          : Column(
              children: [
                Text(
                  '$voteScore',
                  style: StudyTypography.voteCount(
                    color: voteColor,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'VOTES',
                  style: StudyTypography.badge(
                    fontSize: 9,
                    color: StudyColors.textMuted,
                  ),
                ),
              ],
            ),
    );

    final answerPill = Container(
      width: horizontal ? null : 74,
      padding: EdgeInsets.symmetric(
        horizontal: horizontal ? 10 : 6,
        vertical: horizontal ? 6 : 8,
      ),
      decoration: StudyDecorations.pill(
        backgroundColor: answersBg,
        borderColor: answersBorder,
        radius: StudyRadii.sm,
      ),
      child: horizontal
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isResolved) ...[
                  const Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: StudyColors.emerald,
                  ),
                  const SizedBox(width: 3),
                ],
                Text(
                  '$answerCount',
                  style: StudyTypography.answerCount(
                    color: answersColor,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  answerCount == 1 ? 'ans' : 'ans',
                  style: StudyTypography.meta(
                    color: isResolved
                        ? StudyColors.emerald
                        : StudyColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isResolved) ...[
                      const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: StudyColors.emerald,
                      ),
                      const SizedBox(width: 2),
                    ],
                    Text(
                      '$answerCount',
                      style: StudyTypography.answerCount(
                        color: answersColor,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isResolved ? 'SOLVED' : 'ANS',
                  style: StudyTypography.badge(
                    fontSize: 9,
                    color: isResolved
                        ? StudyColors.emerald
                        : StudyColors.textMuted,
                  ),
                ),
              ],
            ),
    );

    if (horizontal) {
      return Wrap(spacing: 8, children: [votePill, answerPill]);
    }
    return Column(children: [votePill, const SizedBox(height: 8), answerPill]);
  }
}

/// Full question & answers thread view with voting, accepted answer pinning,
/// delete confirmation, and a live LaTeX answer composer.
class DoubtDetailView extends StatefulWidget {
  const DoubtDetailView({
    super.key,
    required this.controller,
    required this.question,
    required this.onBack,
  });

  final StudyController controller;
  final DoubtQuestion question;
  final VoidCallback onBack;

  @override
  State<DoubtDetailView> createState() => _DoubtDetailViewState();
}

class _DoubtDetailViewState extends State<DoubtDetailView> {
  final TextEditingController _answerController = TextEditingController();
  final FocusNode _answerFocusNode = FocusNode();
  bool _submitting = false;
  String? _composerError;

  @override
  void dispose() {
    _answerController.dispose();
    _answerFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitAnswer() async {
    final text = _answerController.text.trim();
    final qId = widget.question.id;
    if (qId == null) return;
    if (text.length < 10) {
      setState(
        () => _composerError =
            'Write at least 10 characters so peers can follow your derivation.',
      );
      return;
    }

    setState(() {
      _submitting = true;
      _composerError = null;
    });
    try {
      await widget.controller.createAnswer(
        questionId: qId,
        bodyMarkdown: text,
      );
      if (!mounted) return;
      _answerController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Answer posted to thread.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _composerError = 'Could not post answer: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _confirmDeleteQuestion(DoubtQuestion question) async {
    final qId = question.id;
    if (qId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete doubt question?'),
        content: const Text(
          'This removes the question and all attached answers from the workspace.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: StudyColors.crimson,
              foregroundColor: StudyColors.textPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteQuestion(qId);
      if (mounted) widget.onBack();
    }
  }

  Future<void> _confirmDeleteAnswer(DoubtAnswer answer) async {
    final aId = answer.id;
    if (aId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete answer?'),
        content: const Text(
          'If this answer is accepted, the question will return to open status.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: StudyColors.crimson,
              foregroundColor: StudyColors.textPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteAnswer(aId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final qId = q.id;
    final answers = qId != null
        ? widget.controller.answersForQuestion(qId)
        : const <DoubtAnswer>[];
    final author = widget.controller.memberById(q.authorId);
    final tags = parseTags(q.tags);
    final myVote = qId != null ? widget.controller.myQuestionVote(qId) : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Breadcrumb back bar
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_rounded, size: 16),
                    label: const Text('Doubt Feed'),
                  ),
                  const SizedBox(width: 8),
                  const _KeycapHint(label: 'Esc'),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _confirmDeleteQuestion(q),
                    style: TextButton.styleFrom(
                      foregroundColor: StudyColors.crimson,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 16),
                    label: const Text('Delete Doubt'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Question panel
              Container(
                padding: const EdgeInsets.all(20),
                decoration: StudyDecorations.panel(
                  borderColor: q.isResolved
                      ? StudyColors.emeraldBorder
                      : StudyColors.border,
                  radius: StudyRadii.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (q.isResolved)
                          _StatusBadge(
                            icon: Icons.verified_rounded,
                            label: 'RESOLVED',
                            color: StudyColors.emerald,
                            bg: StudyColors.emeraldTint,
                            border: StudyColors.emeraldBorder,
                          )
                        else
                          _StatusBadge(
                            icon: Icons.help_outline_rounded,
                            label: 'OPEN DOUBT',
                            color: StudyColors.crimson,
                            bg: StudyColors.crimsonTint,
                            border: StudyColors.crimsonBorder,
                          ),
                        _SubjectChip(subject: q.subjectTag),
                        Text(
                          'Asked ${formatRelativeTime(q.createdAt)}',
                          style: StudyTypography.meta(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _VoteRail(
                          score: q.voteScore,
                          myVote: myVote,
                          upvoteTooltip: 'Upvote (+5 rep)',
                          onUpvote: qId == null
                              ? null
                              : () => widget.controller.voteQuestion(qId, 1),
                          onDownvote: qId == null
                              ? null
                              : () => widget.controller.voteQuestion(qId, -1),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              LatexInlineText(
                                content: q.title,
                                style:
                                    Theme.of(context).textTheme.headlineSmall
                                        ?.copyWith(height: 1.28) ??
                                    const TextStyle(
                                      color: StudyColors.textPrimary,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                    ),
                                mathFontSize: 20,
                                maxLines: 5,
                              ),
                              const SizedBox(height: 14),
                              const Divider(height: 1),
                              const SizedBox(height: 16),
                              LatexContentView(
                                content: q.bodyMarkdown,
                                mathFontSize: 15,
                                blockMathFontSize: 17,
                              ),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      for (final tag in tags)
                                        _TopicTagPill(tag: tag),
                                    ],
                                  ),
                                  _AuthorMetaChip(
                                    member: author,
                                    timestamp: q.createdAt,
                                    showAvatar: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Answers header
              Row(
                children: [
                  Text(
                    answers.length == 1
                        ? '1 Answer'
                        : '${answers.length} Answers',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(width: 10),
                  if (q.isResolved)
                    _CountPill(
                      text: 'Accepted pinned first',
                      color: StudyColors.emerald,
                      bg: StudyColors.emeraldTint,
                      border: StudyColors.emeraldBorder,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (answers.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: StudyDecorations.panel(
                    color: StudyColors.surface,
                    borderColor: StudyColors.border,
                  ),
                  child: Center(
                    child: Text(
                      'No answers yet. Share a derivation below with inline \$...\$ or block \$\$...\$\$ LaTeX.',
                      style: StudyTypography.meta(
                        color: StudyColors.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: answers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final a = answers[index];
                    final aId = a.id;
                    return _AnswerCard(
                      answer: a,
                      author: widget.controller.memberById(a.authorId),
                      myVote: aId != null
                          ? widget.controller.myAnswerVote(aId)
                          : 0,
                      onUpvote: aId == null
                          ? null
                          : () => widget.controller.voteAnswer(aId, 1),
                      onDownvote: aId == null
                          ? null
                          : () => widget.controller.voteAnswer(aId, -1),
                      onAccept: (qId == null || aId == null)
                          ? null
                          : () => widget.controller.acceptAnswer(
                              questionId: qId,
                              answerId: aId,
                            ),
                      onDelete: () => _confirmDeleteAnswer(a),
                    );
                  },
                ),
              const SizedBox(height: 26),
              // Write Answer Composer
              Container(
                padding: const EdgeInsets.all(18),
                decoration: StudyDecorations.panel(
                  borderColor: StudyColors.border,
                  radius: StudyRadii.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Write Your Answer',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (widget.controller.activeMember != null)
                          Text(
                            'Posting as ${widget.controller.activeMember!.handle}',
                            style: StudyTypography.meta(
                              color: StudyColors.cyan,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LatexEditorPane(
                      controller: _answerController,
                      focusNode: _answerFocusNode,
                      hintText:
                          r'Write step-by-step reasoning. Use $...$ or $$...$$ for equations...',
                      minLines: 6,
                      maxLines: 12,
                    ),
                    if (_composerError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _composerError!,
                        style: StudyTypography.meta(color: StudyColors.crimson),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FilledButton.icon(
                          onPressed: _submitting ? null : _submitAnswer,
                          icon: _submitting
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: StudyColors.textInverse,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 15),
                          label: const Text('Post Answer'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    required this.answer,
    required this.author,
    required this.myVote,
    required this.onUpvote,
    required this.onDownvote,
    required this.onAccept,
    required this.onDelete,
  });

  final DoubtAnswer answer;
  final StudyMember? author;
  final int myVote;
  final VoidCallback? onUpvote;
  final VoidCallback? onDownvote;
  final VoidCallback? onAccept;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isAccepted = answer.isAccepted;

    return Container(
      decoration: isAccepted
          ? StudyDecorations.acceptedAnswer(radius: StudyRadii.lg)
          : StudyDecorations.panel(radius: StudyRadii.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isAccepted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                color: StudyColors.emeraldTint,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(StudyRadii.lg - 1),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: StudyColors.emeraldBorder,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 16,
                    color: StudyColors.emerald,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Accepted Answer (+15 rep)',
                    style: StudyTypography.badge(
                      color: StudyColors.emerald,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _VoteRail(
                  score: answer.voteScore,
                  myVote: myVote,
                  onUpvote: onUpvote,
                  onDownvote: onDownvote,
                  showAcceptedIcon: isAccepted,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LatexContentView(
                        content: answer.bodyMarkdown,
                        mathFontSize: 15,
                        blockMathFontSize: 16.5,
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (!isAccepted)
                                OutlinedButton.icon(
                                  onPressed: onAccept,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: StudyColors.emerald,
                                    side: const BorderSide(
                                      color: StudyColors.emeraldBorder,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 15,
                                  ),
                                  label: const Text('Accept Answer'),
                                )
                              else
                                _StatusBadge(
                                  icon: Icons.check_rounded,
                                  label: 'ACCEPTED',
                                  color: StudyColors.emerald,
                                  bg: StudyColors.emeraldTint,
                                  border: StudyColors.emeraldBorder,
                                ),
                              TextButton.icon(
                                onPressed: onDelete,
                                style: TextButton.styleFrom(
                                  foregroundColor: StudyColors.crimson,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 15,
                                ),
                                label: const Text('Delete'),
                              ),
                            ],
                          ),
                          _AuthorMetaChip(
                            member: author,
                            timestamp: answer.createdAt,
                            showAvatar: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VoteRail extends StatelessWidget {
  const _VoteRail({
    required this.score,
    required this.myVote,
    required this.onUpvote,
    required this.onDownvote,
    this.upvoteTooltip = 'Upvote (+10 rep)',
    this.showAcceptedIcon = false,
  });

  final int score;
  final int myVote;
  final VoidCallback? onUpvote;
  final VoidCallback? onDownvote;
  final String upvoteTooltip;
  final bool showAcceptedIcon;

  @override
  Widget build(BuildContext context) {
    final upActive = myVote == 1;
    final downActive = myVote == -1;
    final scoreColor = upActive
        ? StudyColors.emerald
        : downActive
        ? StudyColors.crimson
        : StudyColors.textPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _VoteButton(
          icon: Icons.keyboard_arrow_up_rounded,
          tooltip: upvoteTooltip,
          active: upActive,
          activeColor: StudyColors.emerald,
          activeBg: StudyColors.emeraldTint,
          activeBorder: StudyColors.emeraldBorder,
          onTap: onUpvote,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            '$score',
            style: StudyTypography.voteCount(
              color: scoreColor,
              fontSize: 19,
            ),
          ),
        ),
        _VoteButton(
          icon: Icons.keyboard_arrow_down_rounded,
          tooltip: 'Downvote (-2 rep)',
          active: downActive,
          activeColor: StudyColors.crimson,
          activeBg: StudyColors.crimsonTint,
          activeBorder: StudyColors.crimsonBorder,
          onTap: onDownvote,
        ),
        if (showAcceptedIcon) ...[
          const SizedBox(height: 10),
          const Icon(
            Icons.check_circle_rounded,
            size: 20,
            color: StudyColors.emerald,
          ),
        ],
      ],
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.activeColor,
    required this.activeBg,
    required this.activeBorder,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final Color activeColor;
  final Color activeBg;
  final Color activeBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: StudyRadii.smAll,
        child: Container(
          width: 36,
          height: 32,
          decoration: BoxDecoration(
            color: active ? activeBg : StudyColors.surfaceElevated,
            borderRadius: StudyRadii.smAll,
            border: Border.all(
              color: active ? activeBorder : StudyColors.border,
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: 22,
            color: active ? activeColor : StudyColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Opens the Ask Doubt modal dialog and returns the created question if posted.
Future<DoubtQuestion?> showAskDoubtDialog({
  required BuildContext context,
  required StudyController controller,
  String? initialSubject,
}) {
  return showDialog<DoubtQuestion>(
    context: context,
    barrierColor: const Color(0xCC05070B),
    builder: (ctx) => _AskDoubtDialog(
      controller: controller,
      initialSubject: initialSubject,
    ),
  );
}

class _AskDoubtDialog extends StatefulWidget {
  const _AskDoubtDialog({
    required this.controller,
    this.initialSubject,
  });

  final StudyController controller;
  final String? initialSubject;

  @override
  State<_AskDoubtDialog> createState() => _AskDoubtDialogState();
}

class _AskDoubtDialogState extends State<_AskDoubtDialog> {
  final _titleController = TextEditingController();
  final _tagsController = TextEditingController();
  final _bodyController = TextEditingController();
  final _bodyFocusNode = FocusNode();

  late String _selectedSubject;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedSubject =
        (widget.initialSubject != null &&
            studySubjects.contains(widget.initialSubject))
        ? widget.initialSubject!
        : studySubjects.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tagsController.dispose();
    _bodyController.dispose();
    _bodyFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    if (title.length < 6) {
      setState(() => _error = 'Please enter a descriptive doubt title.');
      return;
    }
    if (body.length < 10) {
      setState(
        () => _error = 'Please describe your doubt (at least 10 characters).',
      );
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final created = await widget.controller.createQuestion(
        title: title,
        bodyMarkdown: body,
        subjectTag: _selectedSubject,
        tags: _tagsController.text,
      );
      if (mounted) Navigator.of(context).pop(created);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to post doubt: $e';
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.controller.activeMember;
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820, maxHeight: 740),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Modal header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: StudyColors.border, width: 1),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.add_comment_outlined,
                    size: 19,
                    color: StudyColors.cyan,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Ask a Doubt',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(width: 10),
                  if (active != null)
                    _CountPill(
                      text: active.handle,
                      color: StudyColors.amber,
                      bg: StudyColors.amberTint,
                      border: StudyColors.amberBorder,
                    ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close (Esc)',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            // Form body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'TITLE',
                      style: StudyTypography.badge(
                        color: StudyColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _titleController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText:
                            r'e.g. Why is the gain-bandwidth product constant for an op-amp?',
                      ),
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final subjectField = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SUBJECT',
                              style: StudyTypography.badge(
                                color: StudyColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedSubject,
                              dropdownColor: StudyColors.surfaceElevated,
                              items: [
                                for (final s in studySubjects)
                                  DropdownMenuItem(value: s, child: Text(s)),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedSubject = val);
                                }
                              },
                            ),
                          ],
                        );

                        final tagsField = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TAGS (COMMA-SEPARATED)',
                              style: StudyTypography.badge(
                                color: StudyColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _tagsController,
                              decoration: const InputDecoration(
                                hintText: 'op-amp, bode-plot, stability',
                              ),
                            ),
                          ],
                        );

                        if (constraints.maxWidth < 540) {
                          return Column(
                            children: [
                              subjectField,
                              const SizedBox(height: 12),
                              tagsField,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(flex: 5, child: subjectField),
                            const SizedBox(width: 12),
                            Expanded(flex: 6, child: tagsField),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'BODY & LATEX EQUATIONS',
                      style: StudyTypography.badge(
                        color: StudyColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    LatexEditorPane(
                      controller: _bodyController,
                      focusNode: _bodyFocusNode,
                      hintText:
                          r'Show what you tried. Inline: $V_{out} = A_v V_{in}$, Block: $$H(s) = \frac{1}{1+sRC}$$',
                      minLines: 7,
                      maxLines: 14,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: StudyTypography.meta(color: StudyColors.crimson),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Footer
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: StudyColors.border, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel (Esc)'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _submitting ? null : _submit,
                    icon: _submitting
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: StudyColors.textInverse,
                            ),
                          )
                        : const Icon(Icons.publish_rounded, size: 16),
                    label: const Text('Post Doubt'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFeedCard extends StatelessWidget {
  const _EmptyFeedCard({
    required this.hasActiveFilters,
    required this.onAskDoubt,
    this.onResetFilters,
  });

  final bool hasActiveFilters;
  final VoidCallback onAskDoubt;
  final VoidCallback? onResetFilters;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      decoration: StudyDecorations.panel(
        color: StudyColors.surface,
        borderColor: StudyColors.border,
        radius: StudyRadii.lg,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 36,
            color: StudyColors.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            hasActiveFilters
                ? 'No doubts match your active filters'
                : 'No doubts posted yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            hasActiveFilters
                ? 'Try clearing the search bar or choosing a different subject.'
                : 'Start the study pod by posting your first LaTeX-backed doubt.',
            style: StudyTypography.meta(color: StudyColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              if (hasActiveFilters && onResetFilters != null)
                OutlinedButton(
                  onPressed: onResetFilters,
                  child: const Text('Reset Filters'),
                ),
              ElevatedButton.icon(
                onPressed: onAskDoubt,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Ask Doubt'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.border,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: StudyDecorations.pill(
        backgroundColor: bg,
        borderColor: border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: StudyTypography.badge(color: color, fontSize: 10)),
        ],
      ),
    );
  }
}

class _SubjectChip extends StatelessWidget {
  const _SubjectChip({required this.subject});

  final String subject;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: StudyDecorations.pill(
        backgroundColor: StudyColors.cyanTint,
        borderColor: StudyColors.cyanBorder,
      ),
      child: Text(
        subject,
        style: StudyTypography.badge(
          color: StudyColors.cyan,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TopicTagPill extends StatelessWidget {
  const _TopicTagPill({required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: StudyDecorations.pill(
        backgroundColor: StudyColors.surfaceElevated,
        borderColor: StudyColors.border,
      ),
      child: Text(
        '#$tag',
        style: StudyTypography.meta(
          color: StudyColors.textSecondary,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _AuthorMetaChip extends StatelessWidget {
  const _AuthorMetaChip({
    required this.member,
    required this.timestamp,
    this.showAvatar = false,
  });

  final StudyMember? member;
  final DateTime timestamp;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    final handle = member?.handle ?? '@peer';
    final rep = member?.reputationPoints ?? 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showAvatar) ...[
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: StudyColors.surfaceElevated,
              borderRadius: BorderRadius.circular(StudyRadii.xs),
              border: Border.all(color: StudyColors.cyanBorder, width: 1),
            ),
            child: Text(
              memberInitials(member?.displayName ?? handle),
              style: StudyTypography.badge(
                color: StudyColors.cyan,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(width: 7),
        ],
        Text(
          handle,
          style: StudyTypography.meta(
            color: StudyColors.textPrimary,
            fontSize: 11.5,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: StudyDecorations.pill(
            backgroundColor: StudyColors.amberTint,
            borderColor: StudyColors.amberBorder,
          ),
          child: Text(
            '$rep',
            style: StudyTypography.reputation(
              color: StudyColors.amber,
              fontSize: 10.5,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          formatRelativeTime(timestamp),
          style: StudyTypography.meta(fontSize: 11.5),
        ),
      ],
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.text,
    required this.color,
    required this.bg,
    required this.border,
  });

  final String text;
  final Color color;
  final Color bg;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: StudyDecorations.pill(
        backgroundColor: bg,
        borderColor: border,
      ),
      child: Text(
        text,
        style: StudyTypography.badge(color: color, fontSize: 10),
      ),
    );
  }
}

class _KeycapHint extends StatelessWidget {
  const _KeycapHint({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: StudyDecorations.pill(
        backgroundColor: StudyColors.surfaceElevated,
        borderColor: StudyColors.border,
      ),
      child: Text(
        label,
        style: StudyTypography.badge(
          color: StudyColors.textMuted,
          fontSize: 10,
        ),
      ),
    );
  }
}
