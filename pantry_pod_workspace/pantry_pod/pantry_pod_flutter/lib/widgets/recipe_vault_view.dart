// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pantry_pod_client/pantry_pod_client.dart';

import '../models/pantry_controller.dart';
import '../theme/pantry_theme.dart';
import 'telemetry_widgets.dart';

/// Responsive grid displaying filtered recipe cards with live pantry readiness.
class RecipeVaultView extends StatelessWidget {
  const RecipeVaultView({
    super.key,
    required this.controller,
    required this.recipes,
    required this.selectedRecipeId,
    required this.onSelectRecipe,
    required this.onCreateRecipe,
  });

  final PantryController controller;
  final List<Recipe> recipes;
  final UuidValue? selectedRecipeId;
  final ValueChanged<Recipe> onSelectRecipe;
  final VoidCallback onCreateRecipe;

  @override
  Widget build(BuildContext context) {
    if (recipes.isEmpty) {
      return EmptyStatePanel(
        icon: Icons.restaurant_menu_outlined,
        title: 'No matching recipes',
        subtitle:
            'Try adjusting your search or quick filters, or add a new recipe to your vault.',
        actionLabel: 'New Recipe',
        onAction: onCreateRecipe,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1180
            ? 3
            : width >= 660
            ? 2
            : 1;

        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            mainAxisExtent: 224,
          ),
          itemCount: recipes.length,
          itemBuilder: (context, index) {
            final recipe = recipes[index];
            final readiness = controller.evaluateRecipe(recipe);
            final isSelected =
                recipe.id != null && recipe.id == selectedRecipeId;
            return _RecipeCard(
              recipe: recipe,
              readiness: readiness,
              selected: isSelected,
              onTap: () => onSelectRecipe(recipe),
              onToggleFavorite: () {
                if (recipe.id != null) {
                  controller.toggleFavorite(recipe.id!);
                }
              },
            );
          },
        );
      },
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.readiness,
    required this.selected,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Recipe recipe;
  final RecipeReadiness readiness;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final totalMinutes = recipe.prepMinutes + recipe.cookMinutes;
    final tags = PantryConstants.parseTags(recipe.tags).take(3).toList();

    return TelemetryCard(
      selected: selected,
      onTap: onTap,
      accentColor: PantryColors.cyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: category badge + favorite toggle.
          Row(
            children: [
              TelemetryBadge(
                label: recipe.category.toUpperCase(),
                foreground: PantryColors.cyan,
                background: PantryColors.cyanContainer,
                borderColor: PantryColors.cyan.withValues(alpha: 0.3),
              ),
              const Spacer(),
              IconButton(
                onPressed: onToggleFavorite,
                tooltip: recipe.isFavorite ? 'Unfavorite' : 'Favorite',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                icon: Icon(
                  recipe.isFavorite ? Icons.star : Icons.star_border,
                  size: 18,
                  color: recipe.isFavorite
                      ? PantryColors.amber
                      : PantryColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Title.
          Text(
            recipe.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 15.5,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),

          // Telemetry meta row (time + base servings).
          Row(
            children: [
              const Icon(
                Icons.schedule_outlined,
                size: 13.5,
                color: PantryColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                '${totalMinutes}m',
                style: PantryTypography.mono(
                  fontSize: 11.5,
                  color: PantryColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.people_outline,
                size: 13.5,
                color: PantryColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                '${recipe.baseServings} srv',
                style: PantryTypography.mono(
                  fontSize: 11.5,
                  color: PantryColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '${recipe.prepMinutes}p + ${recipe.cookMinutes}c',
                style: PantryTypography.mono(
                  fontSize: 10.5,
                  color: PantryColors.textMuted,
                ),
              ),
            ],
          ),

          if (tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final tag in tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: PantryColors.canvas,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.fromBorderSide(
                        PantryColors.hairlineBorder,
                      ),
                    ),
                    child: Text(
                      '#$tag',
                      style: PantryTypography.mono(
                        fontSize: 10,
                        color: PantryColors.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ],

          const Spacer(),
          PantryReadinessBar(readiness: readiness, compact: true),
        ],
      ),
    );
  }
}

/// Slide-over Recipe Detail & Interactive Serving-Scaler Inspector panel.
class RecipeDetailInspector extends StatefulWidget {
  const RecipeDetailInspector({
    super.key,
    required this.controller,
    required this.recipe,
    required this.onClose,
    required this.onEdit,
    required this.onDelete,
    required this.onNotify,
  });

  final PantryController controller;
  final Recipe recipe;
  final VoidCallback onClose;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onNotify;

  @override
  State<RecipeDetailInspector> createState() => _RecipeDetailInspectorState();
}

class _RecipeDetailInspectorState extends State<RecipeDetailInspector> {
  late int _targetServings;

  @override
  void initState() {
    super.initState();
    _targetServings = widget.recipe.baseServings.clamp(1, 99);
  }

  @override
  void didUpdateWidget(covariant RecipeDetailInspector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recipe.id != widget.recipe.id) {
      _targetServings = widget.recipe.baseServings.clamp(1, 99);
    }
  }

  void _setServings(int next) {
    setState(() {
      _targetServings = next.clamp(1, 99);
    });
  }

  void _applyMultiplier(double multiplier) {
    final base = widget.recipe.baseServings <= 0
        ? 1
        : widget.recipe.baseServings;
    final scaled = (base * multiplier).round().clamp(1, 99);
    _setServings(scaled);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Recipe?'),
        content: Text(
          'Remove "${widget.recipe.title}" and its ingredients from your vault?',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: PantryColors.crimson,
              foregroundColor: PantryColors.textPrimary,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final base = recipe.baseServings <= 0 ? 1 : recipe.baseServings;
    final multiplier = _targetServings / base;
    final readiness = widget.controller.evaluateRecipe(
      recipe,
      targetServings: _targetServings,
    );
    final totalMinutes = recipe.prepMinutes + recipe.cookMinutes;
    final instructionLines = recipe.instructions
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    return Container(
      decoration: const BoxDecoration(
        color: PantryColors.surface,
        border: Border(left: PantryColors.hairlineBorder),
      ),
      child: Column(
        children: [
          // Inspector top bar.
          Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
            decoration: const BoxDecoration(
              color: PantryColors.surfaceElevated,
              border: Border(bottom: PantryColors.hairlineBorder),
            ),
            child: Row(
              children: [
                TelemetryBadge(
                  label: recipe.category.toUpperCase(),
                  foreground: PantryColors.cyan,
                  background: PantryColors.cyanContainer,
                ),
                const Spacer(),
                TelemetryIconButton(
                  icon: recipe.isFavorite ? Icons.star : Icons.star_border,
                  tooltip: recipe.isFavorite ? 'Unfavorite' : 'Favorite',
                  color: recipe.isFavorite
                      ? PantryColors.amber
                      : PantryColors.textSecondary,
                  onPressed: () {
                    if (recipe.id != null) {
                      widget.controller.toggleFavorite(recipe.id!);
                    }
                  },
                ),
                const SizedBox(width: 6),
                TelemetryIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit Recipe',
                  onPressed: widget.onEdit,
                ),
                const SizedBox(width: 6),
                TelemetryIconButton(
                  icon: Icons.delete_outline,
                  tooltip: 'Delete Recipe',
                  color: PantryColors.crimson,
                  backgroundColor: PantryColors.crimsonContainer,
                  borderColor: PantryColors.crimson.withValues(alpha: 0.35),
                  onPressed: _confirmDelete,
                ),
                const SizedBox(width: 6),
                TelemetryIconButton(
                  icon: Icons.close,
                  tooltip: 'Close Inspector (Esc)',
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ),

          // Scrollable content.
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _MetaChip(
                        icon: Icons.timer_outlined,
                        label: '${totalMinutes}m total',
                      ),
                      _MetaChip(
                        icon: Icons.kitchen_outlined,
                        label: '${recipe.prepMinutes}m prep',
                      ),
                      _MetaChip(
                        icon: Icons.local_fire_department_outlined,
                        label: '${recipe.cookMinutes}m cook',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Interactive Serving-Scaler Panel.
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: PantryColors.canvas,
                      borderRadius: BorderRadius.circular(PantryTheme.radiusMd),
                      border: Border.all(
                        color: PantryColors.cyan.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.tune,
                              size: 14,
                              color: PantryColors.cyan,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'SERVING SCALER',
                              style: PantryTypography.badge(
                                color: PantryColors.cyan,
                                fontSize: 10.5,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${PantryConstants.formatQty(multiplier)}x base',
                              style: PantryTypography.mono(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: PantryColors.cyan,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            TelemetryIconButton(
                              icon: Icons.remove,
                              color: PantryColors.cyan,
                              borderColor: PantryColors.cyan.withValues(
                                alpha: 0.4,
                              ),
                              backgroundColor: PantryColors.cyanContainer,
                              onPressed: _targetServings > 1
                                  ? () => _setServings(_targetServings - 1)
                                  : null,
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  '$_targetServings servings',
                                  style: PantryTypography.metric(
                                    fontSize: 20,
                                    color: PantryColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            TelemetryIconButton(
                              icon: Icons.add,
                              color: PantryColors.cyan,
                              borderColor: PantryColors.cyan.withValues(
                                alpha: 0.4,
                              ),
                              backgroundColor: PantryColors.cyanContainer,
                              onPressed: () =>
                                  _setServings(_targetServings + 1),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (final m in const [0.5, 1.0, 2.0, 4.0]) ...[
                              Expanded(
                                child: _ScalePresetChip(
                                  label: '${PantryConstants.formatQty(m)}x',
                                  active: (multiplier - m).abs() < 0.01,
                                  onTap: () => _applyMultiplier(m),
                                ),
                              ),
                              if (m != 4.0) const SizedBox(width: 6),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Pantry Readiness Bar.
                  PantryReadinessBar(readiness: readiness),
                  const SizedBox(height: 14),

                  // Primary action buttons.
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: readiness.missingCount == 0
                              ? null
                              : () async {
                                  final count = await widget.controller
                                      .addMissingToGrocery(
                                        recipe,
                                        _targetServings,
                                      );
                                  widget.onNotify(
                                    count == 0
                                        ? 'All scaled ingredients are stocked!'
                                        : 'Added $count missing item${count == 1 ? '' : 's'} to Grocery List.',
                                  );
                                },
                          icon: const Icon(
                            Icons.add_shopping_cart_outlined,
                            size: 16,
                          ),
                          label: Text(
                            readiness.missingCount == 0
                                ? 'All Stocked'
                                : 'Add Missing (${readiness.missingCount})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: PantryColors.cyan,
                            side: BorderSide(
                              color: PantryColors.cyan.withValues(alpha: 0.5),
                            ),
                          ),
                          onPressed: () async {
                            final updated = await widget.controller
                                .cookAndDeduct(recipe, _targetServings);
                            widget.onNotify(
                              'Cooked! Deducted $updated ingredient${updated == 1 ? '' : 's'} from Pantry.',
                            );
                          },
                          icon: const Icon(
                            Icons.outdoor_grill_outlined,
                            size: 16,
                          ),
                          label: const Text(
                            'Cook & Deduct',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Ingredients section.
                  Row(
                    children: [
                      Text(
                        'SCALED INGREDIENTS',
                        style: PantryTypography.badge(
                          color: PantryColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${readiness.totalCount} items',
                        style: PantryTypography.mono(
                          fontSize: 11,
                          color: PantryColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: PantryColors.canvas,
                      borderRadius: BorderRadius.circular(PantryTheme.radiusMd),
                      border: Border.fromBorderSide(
                        PantryColors.hairlineBorder,
                      ),
                    ),
                    child: readiness.matches.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              'No ingredients yet — click Edit to add ingredient rows.',
                              style: PantryTypography.mono(
                                fontSize: 11.5,
                                color: PantryColors.textMuted,
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < readiness.matches.length; i++)
                                _ScaledIngredientRow(
                                  match: readiness.matches[i],
                                  isLast: i == readiness.matches.length - 1,
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 22),

                  // Instructions section.
                  Text(
                    'INSTRUCTIONS',
                    style: PantryTypography.badge(
                      color: PantryColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < instructionLines.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            margin: const EdgeInsets.only(top: 1, right: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: PantryColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.fromBorderSide(
                                PantryColors.hairlineBorder,
                              ),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: PantryTypography.mono(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: PantryColors.cyan,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              instructionLines[i].replaceFirst(
                                RegExp(r'^\d+[.)]\s*'),
                                '',
                              ),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: PantryColors.textPrimary,
                                    height: 1.5,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.5, color: PantryColors.textMuted),
        const SizedBox(width: 4),
        Text(
          label,
          style: PantryTypography.mono(
            fontSize: 11.5,
            color: PantryColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ScalePresetChip extends StatelessWidget {
  const _ScalePresetChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? PantryColors.cyanContainer : PantryColors.surfaceElevated,
      borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
            border: Border.all(
              color: active ? PantryColors.cyan : PantryColors.border,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: PantryTypography.mono(
              fontSize: 12,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? PantryColors.cyan : PantryColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScaledIngredientRow extends StatelessWidget {
  const _ScaledIngredientRow({
    required this.match,
    required this.isLast,
  });

  final IngredientMatch match;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ing = match.ingredient;
    final reqLabel = PantryConstants.formatQtyWithUnit(
      match.requiredQuantity,
      ing.unit,
    );

    final stockSub = switch (match.status) {
      PantryMatchStatus.inStock =>
        'Have ${PantryConstants.formatQtyWithUnit(match.availableQuantity, ing.unit)}',
      PantryMatchStatus.low =>
        'Need ${PantryConstants.formatQtyWithUnit(match.deficitQuantity, ing.unit)} more',
      PantryMatchStatus.missing => 'Not in pantry',
    };

    final subColor = switch (match.status) {
      PantryMatchStatus.inStock => PantryColors.textMuted,
      PantryMatchStatus.low => PantryColors.amber,
      PantryMatchStatus.missing => PantryColors.crimson,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: PantryColors.hairlineBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 78,
            child: Text(
              reqLabel,
              style: PantryTypography.mono(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: PantryColors.cyan,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ing.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: PantryColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ing.notes == null ? stockSub : '$stockSub • ${ing.notes}',
                  style: PantryTypography.mono(
                    fontSize: 10.5,
                    color: subColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PantryMatchPill(match: match),
        ],
      ),
    );
  }
}
