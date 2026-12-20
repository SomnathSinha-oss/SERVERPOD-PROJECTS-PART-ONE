import 'dart:convert';

import 'package:file_picker/file_picker.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:recall_pod_client/recall_pod_client.dart';

import '../client.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import '../utils/error_utils.dart';
import '../utils/web_download.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/deck_form_dialog.dart';
import 'deck_detail_screen.dart';
import 'study_screen.dart';

/// Deck Dashboard screen displaying all decks in a responsive grid with due
/// counts, study launch, card management, and local JSON import/export.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.onStreakUpdated,
    this.onRefreshStreakRequested,
  });

  final ValueChanged<UserStreak>? onStreakUpdated;
  final Future<void> Function()? onRefreshStreakRequested;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<DeckSummary> _decks = const [];
  bool _isLoading = true;
  bool _isImporting = false;
  bool _isMutating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDecks();
  }

  Future<void> _loadDecks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final summaries = await client.deck.getDecksWithDueCounts();
      if (!mounted) return;
      setState(() {
        _decks = summaries;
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

  Future<void> _createDeck() async {
    if (_isMutating) return;
    final values = await DeckFormDialog.show(context);
    if (values == null || !mounted) return;

    setState(() => _isMutating = true);
    try {
      await client.deck.createDeck(values.title, values.description);
      await _loadDecks();
      if (mounted) {
        showRecallSnackBar(context, 'Created deck "${values.title}".');
      }
    } catch (error) {
      if (mounted) {
        showRecallSnackBar(context, formatRecallError(error), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _editDeck(Deck deck) async {
    if (_isMutating) return;
    final values = await DeckFormDialog.show(
      context,
      initialTitle: deck.title,
      initialDescription: deck.description,
    );
    if (values == null || !mounted) return;

    setState(() => _isMutating = true);
    try {
      await client.deck.updateDeck(
        deck.id!,
        values.title,
        values.description,
      );
      await _loadDecks();
      if (mounted) {
        showRecallSnackBar(context, 'Updated deck "${values.title}".');
      }
    } catch (error) {
      if (mounted) {
        showRecallSnackBar(context, formatRecallError(error), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _deleteDeck(Deck deck) async {
    if (_isMutating) return;
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      title: 'Delete Deck',
      message:
          'Delete "${deck.title}" and all of its flashcards and review history? '
          'This action cannot be undone.',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isMutating = true);
    try {
      await client.deck.deleteDeck(deck.id!);
      await _loadDecks();
      if (mounted) {
        showRecallSnackBar(context, 'Deleted deck "${deck.title}".');
      }
    } catch (error) {
      if (mounted) {
        showRecallSnackBar(context, formatRecallError(error), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _importJsonDeck() async {
    if (_isImporting) return;
    setState(() => _isImporting = true);

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );

      if (file == null) {
        if (mounted) setState(() => _isImporting = false);
        return;
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        throw Exception('Selected file "${file.name}" is empty or unreadable.');
      }

      final jsonString = utf8.decode(bytes);
      final imported = await client.deck.importDeckFromJson(jsonString);
      await _loadDecks();
      if (mounted) {
        showRecallSnackBar(
          context,
          'Imported deck "${imported.title}" from ${file.name}.',
        );
      }
    } catch (error) {
      if (mounted) {
        showRecallSnackBar(context, formatRecallError(error), isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  Future<void> _exportJsonDeck(Deck deck) async {
    if (_isMutating) return;
    setState(() => _isMutating = true);
    try {
      final jsonString = await client.deck.exportDeckToJson(deck.id!);
      final filename = sanitizeJsonFilename(deck.title);
      downloadJsonFile(filename: filename, jsonContent: jsonString);
      if (mounted) {
        showRecallSnackBar(context, 'Downloaded $filename.');
      }
    } catch (error) {
      if (mounted) {
        showRecallSnackBar(context, formatRecallError(error), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _openCardManager(Deck deck) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeckDetailScreen(
          deck: deck,
          onDataChanged: _loadDecks,
          onStreakUpdated: widget.onStreakUpdated,
        ),
      ),
    );
    await _loadDecks();
  }

  Future<void> _startStudy(Deck deck) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudyScreen(
          deck: deck,
          onStreakUpdated: widget.onStreakUpdated,
        ),
      ),
    );
    await _loadDecks();
    await widget.onRefreshStreakRequested?.call();
  }

  @override
  Widget build(BuildContext context) {
    final totalCards = _decks.fold<int>(0, (sum, d) => sum + d.totalCards);
    final totalDue = _decks.fold<int>(0, (sum, d) => sum + d.dueCards);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildActionHeader(context, totalCards, totalDue),
              if (_isMutating) ...[
                const SizedBox(height: AppSpacing.md),
                const ClipRRect(
                  borderRadius: AppRadius.pillAll,
                  child: LinearProgressIndicator(minHeight: 3),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              Expanded(child: _buildContent(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionHeader(
    BuildContext context,
    int totalCards,
    int totalDue,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.md,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your Study Decks', style: textTheme.headlineLarge),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  '${_decks.length} ${_decks.length == 1 ? 'deck' : 'decks'} · $totalCards cards',
                  style: textTheme.bodyMedium,
                ),
                if (totalDue > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryMuted,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      '$totalDue due now',
                      style: AppTypography.mono(
                        fontSize: 12,
                        color: AppColors.primaryBright,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            IconButton(
              tooltip: 'Refresh decks',
              onPressed: _isLoading ? null : _loadDecks,
              icon: const Icon(Icons.refresh_rounded),
            ),
            OutlinedButton.icon(
              onPressed: _isImporting ? null : _importJsonDeck,
              icon: _isImporting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_file_rounded, size: 18),
              label: Text(_isImporting ? 'Importing...' : 'Import JSON'),
            ),
            FilledButton.icon(
              onPressed: _createDeck,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Create Deck'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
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
                Icons.cloud_off_rounded,
                size: 40,
                color: AppColors.ratingAgain,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Could not connect to RecallPod server',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _errorMessage!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: _loadDecks,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_decks.isEmpty) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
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
                Icons.layers_outlined,
                size: 44,
                color: AppColors.primaryBright,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No decks yet',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Create a flashcard deck or import an existing JSON deck file to begin.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _importJsonDeck,
                    icon: const Icon(Icons.upload_file_rounded, size: 18),
                    label: const Text('Import JSON'),
                  ),
                  FilledButton.icon(
                    onPressed: _createDeck,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Create Deck'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1060
            ? 3
            : width >= 660
            ? 2
            : 1;

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppSpacing.lg,
            mainAxisSpacing: AppSpacing.lg,
            mainAxisExtent: 252,
          ),
          itemCount: _decks.length,
          itemBuilder: (context, index) {
            final summary = _decks[index];
            return _DeckCard(
              summary: summary,
              onStudy: () => _startStudy(summary.deck),
              onManageCards: () => _openCardManager(summary.deck),
              onExport: () => _exportJsonDeck(summary.deck),
              onEdit: () => _editDeck(summary.deck),
              onDelete: () => _deleteDeck(summary.deck),
            );
          },
        );
      },
    );
  }
}

class _DeckCard extends StatefulWidget {
  const _DeckCard({
    required this.summary,
    required this.onStudy,
    required this.onManageCards,
    required this.onExport,
    required this.onEdit,
    required this.onDelete,
  });

  final DeckSummary summary;
  final VoidCallback onStudy;
  final VoidCallback onManageCards;
  final VoidCallback onExport;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_DeckCard> createState() => _DeckCardState();
}

class _DeckCardState extends State<_DeckCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final deck = widget.summary.deck;
    final dueCards = widget.summary.dueCards;
    final totalCards = widget.summary.totalCards;
    final hasDue = dueCards > 0;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: _isHovered ? AppColors.surfaceElevated : AppColors.cardSurface,
          borderRadius: AppRadius.lgAll,
          border: Border.all(
            color: _isHovered
                ? AppColors.cardBorderFocus
                : AppColors.cardBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    deck.title,
                    style: textTheme.headlineSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: hasDue
                        ? AppColors.primaryMuted
                        : AppColors.ratingGoodBg,
                    borderRadius: AppRadius.pillAll,
                    border: Border.all(
                      color:
                          (hasDue
                                  ? AppColors.primaryBright
                                  : AppColors.ratingGood)
                              .withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    hasDue ? '$dueCards Due Now' : 'Caught Up',
                    style: AppTypography.mono(
                      fontSize: 11,
                      color: hasDue
                          ? AppColors.primaryBright
                          : AppColors.ratingGood,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              deck.description ?? 'No description provided.',
              style: textTheme.bodyMedium?.copyWith(
                color: deck.description != null
                    ? AppColors.textSecondary
                    : AppColors.textTertiary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(
                  Icons.style_outlined,
                  size: 15,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '$totalCards ${totalCards == 1 ? 'card' : 'cards'}',
                  style: AppTypography.mono(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  '· ${formatShortDate(deck.createdAt)}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
            const Spacer(),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: hasDue
                      ? FilledButton.icon(
                          onPressed: widget.onStudy,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Study'),
                        )
                      : OutlinedButton.icon(
                          onPressed: widget.onStudy,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                          ),
                          icon: const Icon(Icons.done_all_rounded, size: 16),
                          label: const Text('Review'),
                        ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  tooltip: 'Manage Cards',
                  onPressed: widget.onManageCards,
                  icon: const Icon(Icons.style_outlined, size: 19),
                  color: AppColors.textSecondary,
                ),
                IconButton(
                  tooltip: 'Export JSON',
                  onPressed: widget.onExport,
                  icon: const Icon(Icons.download_rounded, size: 19),
                  color: AppColors.textSecondary,
                ),
                IconButton(
                  tooltip: 'Edit Deck',
                  onPressed: widget.onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 19),
                  color: AppColors.textSecondary,
                ),
                IconButton(
                  tooltip: 'Delete Deck',
                  onPressed: widget.onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 19),
                  color: AppColors.ratingAgain,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
