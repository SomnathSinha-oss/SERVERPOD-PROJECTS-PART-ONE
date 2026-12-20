import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:recall_pod_client/recall_pod_client.dart';

import '../client.dart';
import '../theme/app_theme.dart';
import '../utils/error_utils.dart';

/// Interactive spaced-repetition study screen with 3D card flip, SM-2 ratings,
/// and keyboard shortcuts (`Space` to flip, `1`–`4` to rate).
class StudyScreen extends StatefulWidget {
  const StudyScreen({
    super.key,
    required this.deck,
    this.onStreakUpdated,
  });

  final Deck deck;
  final ValueChanged<UserStreak>? onStreakUpdated;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  late final Animation<double> _flipAnimation;
  final FocusNode _focusNode = FocusNode();

  List<Flashcard> _dueCards = const [];
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isFlipped = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  int _againCount = 0;
  int _hardCount = 0;
  int _goodCount = 0;
  int _easyCount = 0;
  UserStreak? _latestStreak;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _flipAnimation = CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOutCubic,
    );
    _loadDueCards();
  }

  @override
  void dispose() {
    _flipController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadDueCards() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final cards = await client.study.getDueCards(widget.deck.id!);
      if (!mounted) return;
      setState(() {
        _dueCards = cards;
        _currentIndex = 0;
        _isFlipped = false;
        _flipController.value = 0;
        _isLoading = false;
      });
      _focusNode.requestFocus();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = formatRecallError(error);
        _isLoading = false;
      });
    }
  }

  void _toggleFlip() {
    if (_isLoading || _isSubmitting || _isSessionComplete) return;
    setState(() {
      _isFlipped = !_isFlipped;
      if (_isFlipped) {
        _flipController.forward();
      } else {
        _flipController.reverse();
      }
    });
  }

  bool get _isSessionComplete =>
      !_isLoading && _errorMessage == null && _currentIndex >= _dueCards.length;

  int get _reviewedCount => _againCount + _hardCount + _goodCount + _easyCount;

  Future<void> _submitRating(int quality) async {
    if (_isSubmitting || !_isFlipped || _isSessionComplete) return;

    final card = _dueCards[_currentIndex];
    setState(() => _isSubmitting = true);

    try {
      final result = await client.study.submitReview(card.id!, quality);
      if (!mounted) return;

      widget.onStreakUpdated?.call(result.streak);

      setState(() {
        _latestStreak = result.streak;
        if (quality <= 1) {
          _againCount++;
        } else if (quality == 2) {
          _hardCount++;
        } else if (quality == 4) {
          _goodCount++;
        } else {
          _easyCount++;
        }
        _currentIndex++;
        _isFlipped = false;
        _flipController.value = 0;
        _isSubmitting = false;
      });
      _focusNode.requestFocus();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      showRecallSnackBar(context, formatRecallError(error), isError: true);
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (event.logicalKey == LogicalKeyboardKey.space) {
      _toggleFlip();
      return KeyEventResult.handled;
    }

    if (!_isFlipped || _isSubmitting || _isSessionComplete) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.digit1 ||
        event.logicalKey == LogicalKeyboardKey.numpad1) {
      _submitRating(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit2 ||
        event.logicalKey == LogicalKeyboardKey.numpad2) {
      _submitRating(2);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit3 ||
        event.logicalKey == LogicalKeyboardKey.numpad3) {
      _submitRating(4);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit4 ||
        event.logicalKey == LogicalKeyboardKey.numpad4) {
      _submitRating(5);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  String _previewInterval(Flashcard card, int quality) {
    if (quality < 3) return '1d';
    if (card.repetitions <= 0) return '1d';
    if (card.repetitions == 1) return '6d';
    final ease = math.max(1.3, card.easeFactor);
    final days = math.max(1, (card.intervalDays * ease).round());
    return '${days}d';
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Exit Study Session',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text('Study · ${widget.deck.title}'),
          actions: [
            if (!_isLoading && _dueCards.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xl),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: AppRadius.pillAll,
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Text(
                      '${math.min(_currentIndex + 1, _dueCards.length)} / ${_dueCards.length}',
                      style: AppTypography.mono(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 36,
                color: AppColors.ratingAgain,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Unable to load due cards',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(_errorMessage!),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: _loadDueCards,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_isSessionComplete) {
      return _buildSessionComplete(context);
    }

    final currentCard = _dueCards[_currentIndex];
    final progress = _dueCards.isEmpty ? 1.0 : _currentIndex / _dueCards.length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: AppRadius.pillAll,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: _TactileFlipCard(
                  card: currentCard,
                  animation: _flipAnimation,
                  isFlipped: _isFlipped,
                  onTap: _toggleFlip,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_isSubmitting) ...[
                const ClipRRect(
                  borderRadius: AppRadius.pillAll,
                  child: LinearProgressIndicator(minHeight: 3),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _isFlipped
                    ? _buildRatingBar(currentCard)
                    : _buildFlipPromptBar(context),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildShortcutHints(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlipPromptBar(BuildContext context) {
    return SizedBox(
      key: const ValueKey('flip_bar'),
      height: 68,
      child: Center(
        child: FilledButton.icon(
          onPressed: _toggleFlip,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.lg,
            ),
          ),
          icon: const Icon(Icons.flip_rounded, size: 20),
          label: const Text('Reveal Answer'),
        ),
      ),
    );
  }

  Widget _buildRatingBar(Flashcard card) {
    return SizedBox(
      key: const ValueKey('rating_bar'),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 560;
          final buttons = [
            _RatingButton(
              label: 'Again',
              intervalLabel: _previewInterval(card, 1),
              shortcut: '1',
              color: AppColors.ratingAgain,
              background: AppColors.ratingAgainBg,
              onPressed: _isSubmitting ? null : () => _submitRating(1),
            ),
            _RatingButton(
              label: 'Hard',
              intervalLabel: _previewInterval(card, 2),
              shortcut: '2',
              color: AppColors.ratingHard,
              background: AppColors.ratingHardBg,
              onPressed: _isSubmitting ? null : () => _submitRating(2),
            ),
            _RatingButton(
              label: 'Good',
              intervalLabel: _previewInterval(card, 4),
              shortcut: '3',
              color: AppColors.ratingGood,
              background: AppColors.ratingGoodBg,
              onPressed: _isSubmitting ? null : () => _submitRating(4),
            ),
            _RatingButton(
              label: 'Easy',
              intervalLabel: _previewInterval(card, 5),
              shortcut: '4',
              color: AppColors.ratingEasy,
              background: AppColors.ratingEasyBg,
              onPressed: _isSubmitting ? null : () => _submitRating(5),
            ),
          ];

          if (isCompact) {
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: buttons
                  .map(
                    (btn) => SizedBox(
                      width: (constraints.maxWidth - AppSpacing.sm) / 2,
                      child: btn,
                    ),
                  )
                  .toList(),
            );
          }

          return Row(
            children: [
              for (var i = 0; i < buttons.length; i++) ...[
                Expanded(child: buttons[i]),
                if (i < buttons.length - 1)
                  const SizedBox(width: AppSpacing.md),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildShortcutHints(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.xs,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _KeyCap(label: 'Space'),
            const SizedBox(width: AppSpacing.xs),
            Text('Flip card', style: style),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _KeyCap(label: '1'),
            const SizedBox(width: 4),
            const _KeyCap(label: '2'),
            const SizedBox(width: 4),
            const _KeyCap(label: '3'),
            const SizedBox(width: 4),
            const _KeyCap(label: '4'),
            const SizedBox(width: AppSpacing.xs),
            Text('Rate recall', style: style),
          ],
        ),
      ],
    );
  }

  Widget _buildSessionComplete(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasReviewed = _reviewedCount > 0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          margin: AppSpacing.pagePadding,
          padding: AppSpacing.xxl == 32
              ? const EdgeInsets.all(AppSpacing.xxl)
              : AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: AppRadius.xlAll,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.ratingGoodBg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.ratingGood.withValues(alpha: 0.4),
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 32,
                  color: AppColors.ratingGood,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                hasReviewed ? 'Session Complete' : 'All Caught Up',
                style: textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                hasReviewed
                    ? 'You reviewed $_reviewedCount ${_reviewedCount == 1 ? 'card' : 'cards'} in "${widget.deck.title}".'
                    : 'No cards are currently due in "${widget.deck.title}".',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              if (hasReviewed) ...[
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    _SummaryChip(
                      label: 'Again: $_againCount',
                      color: AppColors.ratingAgain,
                      bg: AppColors.ratingAgainBg,
                    ),
                    _SummaryChip(
                      label: 'Hard: $_hardCount',
                      color: AppColors.ratingHard,
                      bg: AppColors.ratingHardBg,
                    ),
                    _SummaryChip(
                      label: 'Good: $_goodCount',
                      color: AppColors.ratingGood,
                      bg: AppColors.ratingGoodBg,
                    ),
                    _SummaryChip(
                      label: 'Easy: $_easyCount',
                      color: AppColors.ratingEasy,
                      bg: AppColors.ratingEasyBg,
                    ),
                  ],
                ),
              ],
              if (_latestStreak != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: AppRadius.pillAll,
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                        color: AppColors.ratingHard,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${_latestStreak!.currentStreak} day streak · ${_latestStreak!.totalReviews} total reviews',
                        style: AppTypography.mono(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.center,
                children: [
                  if (!hasReviewed)
                    OutlinedButton.icon(
                      onPressed: _loadDueCards,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Refresh Queue'),
                    ),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Back to Decks'),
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

class _TactileFlipCard extends StatefulWidget {
  const _TactileFlipCard({
    required this.card,
    required this.animation,
    required this.isFlipped,
    required this.onTap,
  });

  final Flashcard card;
  final Animation<double> animation;
  final bool isFlipped;
  final VoidCallback onTap;

  @override
  State<_TactileFlipCard> createState() => _TactileFlipCardState();
}

class _TactileFlipCardState extends State<_TactileFlipCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: widget.animation,
          builder: (context, _) {
            final angle = widget.animation.value * math.pi;
            final showBack = angle >= (math.pi / 2);

            final transform = Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle);

            return Transform(
              alignment: Alignment.center,
              transform: transform,
              child: showBack
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _buildFace(
                        context,
                        isBack: true,
                      ),
                    )
                  : _buildFace(
                      context,
                      isBack: false,
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFace(BuildContext context, {required bool isBack}) {
    final textTheme = Theme.of(context).textTheme;
    final borderColor = _isHovered
        ? AppColors.cardBorderFocus
        : (isBack
              ? AppColors.primary.withValues(alpha: 0.45)
              : AppColors.cardBorder);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: isBack ? AppColors.cardSurfaceFlipped : AppColors.cardSurface,
        borderRadius: AppRadius.xlAll,
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isHovered ? 0.36 : 0.24),
            blurRadius: _isHovered ? 28 : 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: isBack
                      ? AppColors.ratingGoodBg
                      : AppColors.primaryMuted,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  isBack ? 'ANSWER' : 'PROMPT',
                  style: AppTypography.mono(
                    fontSize: 11,
                    color: isBack
                        ? AppColors.ratingGood
                        : AppColors.primaryBright,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'EF ${widget.card.easeFactor.toStringAsFixed(2)} · ${widget.card.repetitions} reps',
                style: AppTypography.mono(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          if (isBack) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated.withValues(alpha: 0.7),
                borderRadius: AppRadius.mdAll,
                border: Border.all(color: AppColors.divider),
              ),
              child: Text(
                widget.card.front,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text(
                  isBack ? widget.card.back : widget.card.front,
                  style: isBack
                      ? textTheme.headlineMedium?.copyWith(height: 1.5)
                      : textTheme.displaySmall?.copyWith(height: 1.35),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              isBack
                  ? 'Rate how well you recalled this card'
                  : 'Click card or press Space to reveal answer',
              style: textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.label,
    required this.intervalLabel,
    required this.shortcut,
    required this.color,
    required this.background,
    required this.onPressed,
  });

  final String label;
  final String intervalLabel;
  final String shortcut;
  final Color color;
  final Color background;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.mdAll,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: color.withValues(alpha: 0.45)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.16),
                      borderRadius: AppRadius.xs == 6
                          ? BorderRadius.circular(4)
                          : AppRadius.smAll,
                    ),
                    child: Text(
                      shortcut,
                      style: AppTypography.mono(fontSize: 10, color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                intervalLabel,
                style: AppTypography.mono(
                  fontSize: 12,
                  color: color.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  const _KeyCap({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Text(
        label,
        style: AppTypography.mono(
          fontSize: 11,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.color,
    required this.bg,
  });

  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: AppTypography.mono(fontSize: 12, color: color),
      ),
    );
  }
}
