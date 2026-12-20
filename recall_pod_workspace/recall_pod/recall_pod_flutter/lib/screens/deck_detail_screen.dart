// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:recall_pod_client/recall_pod_client.dart';

import '../client.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import '../utils/error_utils.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/flashcard_form_dialog.dart';
import 'study_screen.dart';

/// Card Manager screen listing all flashcards in a [Deck] with add/edit/delete
/// and search capabilities.
class DeckDetailScreen extends StatefulWidget {
  const DeckDetailScreen({
    super.key,
    required this.deck,
    this.onDataChanged,
    this.onStreakUpdated,
  });

  final Deck deck;
  final VoidCallback? onDataChanged;
  final ValueChanged<UserStreak>? onStreakUpdated;

  @override
  State<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends State<DeckDetailScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Flashcard> _cards = const [];
  bool _isLoading = true;
  bool _isMutating = false;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCards() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final cards = await client.deck.getFlashcards(widget.deck.id!);
      if (!mounted) return;
      setState(() {
        _cards = cards;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = formatRecallError(error);
        _isLoading = false;
      });
    }
  }

  Future<void> _addCard() async {
    if (_isMutating) return;
    final values = await FlashcardFormDialog.show(context);
    if (values == null || !mounted) return;

    setState(() => _isMutating = true);
    try {
      await client.deck.createFlashcard(
        widget.deck.id!,
        values.front,
        values.back,
      );
      widget.onDataChanged?.call();
      await _loadCards();
      if (mounted) {
        showRecallSnackBar(
          context,
          'Flashcard added to "${widget.deck.title}".',
        );
      }
    } catch (error) {
      if (mounted) {
        showRecallSnackBar(context, formatRecallError(error), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _editCard(Flashcard card) async {
    if (_isMutating) return;
    final values = await FlashcardFormDialog.show(
      context,
      initialFront: card.front,
      initialBack: card.back,
    );
    if (values == null || !mounted) return;

    setState(() => _isMutating = true);
    try {
      await client.deck.updateFlashcard(
        card.id!,
        values.front,
        values.back,
      );
      widget.onDataChanged?.call();
      await _loadCards();
      if (mounted) {
        showRecallSnackBar(context, 'Flashcard updated.');
      }
    } catch (error) {
      if (mounted) {
        showRecallSnackBar(context, formatRecallError(error), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _deleteCard(Flashcard card) async {
    if (_isMutating) return;
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      title: 'Delete Flashcard',
      message: 'Are you sure you want to permanently delete this flashcard?',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isMutating = true);
    try {
      await client.deck.deleteFlashcard(card.id!);
      widget.onDataChanged?.call();
      await _loadCards();
      if (mounted) {
        showRecallSnackBar(context, 'Flashcard deleted.');
      }
    } catch (error) {
      if (mounted) {
        showRecallSnackBar(context, formatRecallError(error), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _openStudy() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudyScreen(
          deck: widget.deck,
          onStreakUpdated: widget.onStreakUpdated,
        ),
      ),
    );
    widget.onDataChanged?.call();
    await _loadCards();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final filteredCards = _searchQuery.isEmpty
        ? _cards
        : _cards.where((card) {
            final q = _searchQuery.toLowerCase();
            return card.front.toLowerCase().contains(q) ||
                card.back.toLowerCase().contains(q);
          }).toList();

    final dueCount = _cards
        .where((c) => !c.nextReviewAt.toUtc().isAfter(now))
        .length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Decks',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.deck.title),
            if (widget.deck.description != null)
              Text(
                widget.deck.description!,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        actions: [
          if (dueCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: OutlinedButton.icon(
                onPressed: _openStudy,
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text('Study ($dueCount due)'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: FilledButton.icon(
              onPressed: _addCard,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Card'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: AppSpacing.pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildToolbar(context, dueCount),
                if (_isMutating) ...[
                  const SizedBox(height: AppSpacing.md),
                  const ClipRRect(
                    borderRadius: AppRadius.pillAll,
                    child: LinearProgressIndicator(minHeight: 3),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Expanded(child: _buildBody(context, filteredCards, now)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar(BuildContext context, int dueCount) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _StatBadge(
              label: '${_cards.length} total cards',
              color: AppColors.textSecondary,
              background: AppColors.surfaceElevated,
            ),
            _StatBadge(
              label: '$dueCount due now',
              color: dueCount > 0
                  ? AppColors.primaryBright
                  : AppColors.ratingGood,
              background: dueCount > 0
                  ? AppColors.primaryMuted
                  : AppColors.ratingGoodBg,
            ),
          ],
        ),
        SizedBox(
          width: 320,
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value.trim()),
            decoration: InputDecoration(
              hintText: 'Filter cards by prompt or answer...',
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<Flashcard> filteredCards,
    DateTime now,
  ) {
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
                Icons.cloud_off_rounded,
                size: 36,
                color: AppColors.ratingAgain,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Failed to load flashcards',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: _loadCards,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_cards.isEmpty) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: AppRadius.xlAll,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.style_outlined,
                size: 42,
                color: AppColors.primaryBright,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No flashcards in this deck yet',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Add your first card to start spaced-repetition scheduling.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: _addCard,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add First Card'),
              ),
            ],
          ),
        ),
      );
    }

    if (filteredCards.isEmpty) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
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
                Icons.search_off_rounded,
                size: 36,
                color: AppColors.textTertiary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No cards match "$_searchQuery".',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                icon: const Icon(Icons.clear_rounded, size: 18),
                label: const Text('Clear Filter'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: filteredCards.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final card = filteredCards[index];
        final isDue = !card.nextReviewAt.toUtc().isAfter(now);
        final nextReviewLabel = formatNextReview(card.nextReviewAt, now: now);

        return Container(
          padding: AppSpacing.compactCardPadding,
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: AppRadius.smAll,
                    ),
                    child: Text(
                      '#${index + 1}',
                      style: AppTypography.mono(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _StatBadge(
                    label: nextReviewLabel,
                    color: isDue
                        ? AppColors.ratingGood
                        : AppColors.textSecondary,
                    background: isDue
                        ? AppColors.ratingGoodBg
                        : AppColors.surfaceElevated,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _StatBadge(
                    label: 'EF ${card.easeFactor.toStringAsFixed(2)}',
                    color: AppColors.textTertiary,
                    background: AppColors.surfaceElevated,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _StatBadge(
                    label: '${card.intervalDays}d · ${card.repetitions} reps',
                    color: AppColors.textTertiary,
                    background: AppColors.surfaceElevated,
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Edit card',
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    color: AppColors.textSecondary,
                    onPressed: () => _editCard(card),
                  ),
                  IconButton(
                    tooltip: 'Delete card',
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    color: AppColors.ratingAgain,
                    onPressed: () => _deleteCard(card),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 680;
                  final frontBlock = _CardFieldBlock(
                    label: 'FRONT',
                    content: card.front,
                  );
                  final backBlock = _CardFieldBlock(
                    label: 'BACK',
                    content: card.back,
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: frontBlock),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: backBlock),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      frontBlock,
                      const SizedBox(height: AppSpacing.md),
                      backBlock,
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CardFieldBlock extends StatelessWidget {
  const _CardFieldBlock({
    required this.label,
    required this.content,
  });

  final String label;
  final String content;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textTertiary,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            content,
            style: textTheme.bodyLarge?.copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pillAll,
      ),
      child: Text(
        label,
        style: AppTypography.mono(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
