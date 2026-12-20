// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pantry_pod_client/pantry_pod_client.dart';

import '../models/pantry_controller.dart';
import '../services/csv_exporter.dart';
import '../theme/pantry_theme.dart';
import '../widgets/grocery_list_view.dart';
import '../widgets/pantry_inventory_view.dart';
import '../widgets/recipe_modals.dart';
import '../widgets/recipe_vault_view.dart';
import '../widgets/telemetry_widgets.dart';

/// Responsive, keyboard-driven Flutter Web workspace shell for PantryPod.
class PantryShell extends StatefulWidget {
  const PantryShell({
    super.key,
    required this.controller,
    this.onExportCsv,
    this.onSignOut,
  });

  final PantryController controller;

  /// Optional custom export hook (defaults to copying CSV to clipboard).
  final Future<void> Function(PantryTab tab, String csv)? onExportCsv;

  /// Optional sign-out action displayed in the sidebar footer.
  final Future<void> Function()? onSignOut;

  @override
  State<PantryShell> createState() => _PantryShellState();
}

class _PantryShellState extends State<PantryShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  PantryTab _activeTab = PantryTab.recipes;
  RecipeQuickFilter _quickFilter = RecipeQuickFilter.all;
  String? _selectedCategory;
  String _searchQuery = '';
  UuidValue? _selectedRecipeId;
  bool _recipeModalOpen = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    _searchCtrl.addListener(_onSearchChanged);
    HardwareKeyboard.instance.addHandler(_handleGlobalKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
    widget.controller.removeListener(_onControllerChanged);
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    // Clear selection if the selected recipe was deleted.
    if (_selectedRecipeId != null &&
        !widget.controller.recipes.any((r) => r.id == _selectedRecipeId)) {
      _selectedRecipeId = null;
    }
    setState(() {});
  }

  void _onSearchChanged() {
    final next = _searchCtrl.text.trim();
    if (next != _searchQuery) {
      setState(() => _searchQuery = next);
    }
  }

  bool _isTypingInTextField() {
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null) return false;
    final ctx = primary.context;
    if (ctx == null) return false;
    if (ctx.widget is EditableText) return true;
    return ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool _handleGlobalKey(KeyEvent event) {
    if (!mounted || event is! KeyDownEvent) return false;

    final key = event.logicalKey;
    final pressed = HardwareKeyboard.instance;
    final isCtrlOrMeta = pressed.isControlPressed || pressed.isMetaPressed;

    // Ctrl+K / Cmd+K -> Focus search bar (only when no modal/drawer is blocking).
    if (isCtrlOrMeta &&
        key == LogicalKeyboardKey.keyK &&
        !Navigator.of(context).canPop()) {
      _searchFocus.requestFocus();
      _searchCtrl.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _searchCtrl.text.length,
      );
      return true;
    }

    // Ctrl+N / Cmd+N -> Open New Recipe modal.
    if (isCtrlOrMeta &&
        key == LogicalKeyboardKey.keyN &&
        !_recipeModalOpen &&
        !Navigator.of(context).canPop()) {
      _openNewRecipeModal();
      return true;
    }

    // Bare `N` when not typing in a text field -> Open New Recipe modal.
    if (!isCtrlOrMeta &&
        !pressed.isAltPressed &&
        key == LogicalKeyboardKey.keyN &&
        !_isTypingInTextField() &&
        !_recipeModalOpen &&
        !Navigator.of(context).canPop()) {
      _openNewRecipeModal();
      return true;
    }

    // Escape -> Close modal if open, else close inspector drawer, else unfocus search.
    if (key == LogicalKeyboardKey.escape) {
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.maybePop();
        return true;
      }
      if (_selectedRecipeId != null) {
        setState(() => _selectedRecipeId = null);
        return true;
      }
      if (_searchFocus.hasFocus) {
        _searchFocus.unfocus();
        return true;
      }
    }

    return false;
  }

  Future<void> _openNewRecipeModal({Recipe? existing}) async {
    if (_recipeModalOpen) return;
    _recipeModalOpen = true;
    try {
      final saved = await showRecipeEditorModal(
        context,
        controller: widget.controller,
        existingRecipe: existing,
      );
      if (saved != null && mounted) {
        setState(() {
          _activeTab = PantryTab.recipes;
          _selectedRecipeId = saved.id;
        });
        _showToast(
          existing == null
              ? 'Created "${saved.title}".'
              : 'Updated "${saved.title}".',
        );
      }
    } finally {
      _recipeModalOpen = false;
    }
  }

  Future<void> _exportCsv() async {
    final csv = widget.controller.buildCombinedCsv();
    if (widget.onExportCsv != null) {
      await widget.onExportCsv!(_activeTab, csv);
      return;
    }
    final dateStamp = DateTime.now().toIso8601String().split('T').first;
    final filename = 'pantry_pod_inventory_$dateStamp.csv';
    final downloaded = await triggerCsvDownload(
      filename: filename,
      content: csv,
    );
    if (downloaded) {
      _showToast('Downloaded $filename (UTF-8 BOM CSV).');
      return;
    }
    await Clipboard.setData(ClipboardData(text: csv));
    _showToast('Copied Grocery & Pantry CSV (UTF-8 BOM) to clipboard.');
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 16,
                color: PantryColors.emerald,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  List<Recipe> _filteredRecipes() {
    final q = _searchQuery.toLowerCase();
    return widget.controller.recipes.where((recipe) {
      if (_selectedCategory != null && recipe.category != _selectedCategory) {
        return false;
      }
      if (_quickFilter == RecipeQuickFilter.favorites && !recipe.isFavorite) {
        return false;
      }
      if (_quickFilter == RecipeQuickFilter.canCookNow) {
        if (!widget.controller.evaluateRecipe(recipe).canCookNow) {
          return false;
        }
      }
      if (q.isEmpty) return true;
      if (recipe.title.toLowerCase().contains(q)) return true;
      if ((recipe.tags ?? '').toLowerCase().contains(q)) return true;
      if (recipe.category.toLowerCase().contains(q)) return true;
      final id = recipe.id;
      if (id != null) {
        final ingMatch = widget.controller
            .ingredientsFor(id)
            .any((ing) => ing.name.toLowerCase().contains(q));
        if (ingMatch) return true;
      }
      return false;
    }).toList();
  }

  List<GroceryItem> _filteredGroceryItems() {
    final q = _searchQuery.toLowerCase();
    if (q.isEmpty) return widget.controller.groceryItems;
    return widget.controller.groceryItems
        .where(
          (g) =>
              g.name.toLowerCase().contains(q) ||
              g.aisle.toLowerCase().contains(q),
        )
        .toList();
  }

  List<PantryItem> _filteredPantryItems() {
    final q = _searchQuery.toLowerCase();
    if (q.isEmpty) return widget.controller.pantryItems;
    return widget.controller.pantryItems
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.aisle.toLowerCase().contains(q),
        )
        .toList();
  }

  Recipe? _findSelectedRecipe() {
    final id = _selectedRecipeId;
    if (id == null) return null;
    for (final r in widget.controller.recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth >= 1040;
    final selectedRecipe = _findSelectedRecipe();
    final showInspector =
        _activeTab == PantryTab.recipes && selectedRecipe != null;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: PantryColors.canvas,
      drawer: isWide
          ? null
          : Drawer(
              width: 268,
              backgroundColor: PantryColors.surface,
              child: _buildSidebar(isDrawer: true),
            ),
      body: SafeArea(
        child: Row(
          children: [
            if (isWide)
              SizedBox(
                width: 260,
                child: _buildSidebar(isDrawer: false),
              ),
            Expanded(
              child: Stack(
                children: [
                  Column(
                    children: [
                      _buildTopToolbar(showMenuButton: !isWide),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(child: _buildActiveView()),
                            if (isWide && showInspector)
                              SizedBox(
                                width: 420,
                                child: RecipeDetailInspector(
                                  controller: widget.controller,
                                  recipe: selectedRecipe,
                                  onClose: () =>
                                      setState(() => _selectedRecipeId = null),
                                  onEdit: () => _openNewRecipeModal(
                                    existing: selectedRecipe,
                                  ),
                                  onDelete: () async {
                                    final id = selectedRecipe.id;
                                    if (id != null) {
                                      await widget.controller.deleteRecipe(id);
                                      if (mounted) {
                                        setState(
                                          () => _selectedRecipeId = null,
                                        );
                                        _showToast(
                                          'Deleted "${selectedRecipe.title}".',
                                        );
                                      }
                                    }
                                  },
                                  onNotify: _showToast,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // Narrow-screen slide-over inspector overlay.
                  if (!isWide && showInspector)
                    Positioned.fill(
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.6),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: screenWidth < 460 ? screenWidth : 420,
                            ),
                            child: RecipeDetailInspector(
                              controller: widget.controller,
                              recipe: selectedRecipe,
                              onClose: () =>
                                  setState(() => _selectedRecipeId = null),
                              onEdit: () => _openNewRecipeModal(
                                existing: selectedRecipe,
                              ),
                              onDelete: () async {
                                final id = selectedRecipe.id;
                                if (id != null) {
                                  await widget.controller.deleteRecipe(id);
                                  if (mounted) {
                                    setState(() => _selectedRecipeId = null);
                                    _showToast(
                                      'Deleted "${selectedRecipe.title}".',
                                    );
                                  }
                                }
                              },
                              onNotify: _showToast,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveView() {
    return switch (_activeTab) {
      PantryTab.recipes => RecipeVaultView(
        controller: widget.controller,
        recipes: _filteredRecipes(),
        selectedRecipeId: _selectedRecipeId,
        onSelectRecipe: (recipe) {
          setState(() => _selectedRecipeId = recipe.id);
        },
        onCreateRecipe: _openNewRecipeModal,
      ),
      PantryTab.grocery => GroceryListView(
        controller: widget.controller,
        items: _filteredGroceryItems(),
        onNotify: _showToast,
      ),
      PantryTab.pantry => PantryInventoryView(
        controller: widget.controller,
        items: _filteredPantryItems(),
        onNotify: _showToast,
      ),
    };
  }

  Widget _buildSidebar({required bool isDrawer}) {
    final c = widget.controller;

    void closeDrawerIfNeeded() {
      if (isDrawer && (_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
        Navigator.of(context).pop();
      }
    }

    return Container(
      decoration: const BoxDecoration(
        color: PantryColors.surface,
        border: Border(right: PantryColors.hairlineBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand header.
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: PantryColors.emeraldContainer,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: PantryColors.emerald.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    size: 18,
                    color: PantryColors.emerald,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PantryPod',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                      ),
                      Text(
                        'LOCAL-FIRST VAULT',
                        style: PantryTypography.badge(
                          fontSize: 9,
                          color: PantryColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Live Sync Status Pill.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SyncStatusPill(
                state: c.syncState,
                onTap: c.triggerSync,
              ),
            ),
          ),

          // Prominent + New Recipe CTA.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: FilledButton(
              onPressed: () {
                closeDrawerIfNeeded();
                _openNewRecipeModal();
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, size: 17),
                  const SizedBox(width: 6),
                  const Text('New Recipe'),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'N',
                      style: PantryTypography.mono(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: PantryColors.inkOnAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 1),

          // Scrollable nav + filters.
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                  child: Text(
                    'WORKSPACE',
                    style: PantryTypography.badge(
                      fontSize: 9.5,
                      color: PantryColors.textMuted,
                    ),
                  ),
                ),
                _SidebarNavItem(
                  icon: Icons.menu_book_outlined,
                  label: 'Recipe Vault',
                  selected: _activeTab == PantryTab.recipes,
                  onTap: () {
                    setState(() => _activeTab = PantryTab.recipes);
                    closeDrawerIfNeeded();
                  },
                ),
                _SidebarNavItem(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Smart Grocery List',
                  selected: _activeTab == PantryTab.grocery,
                  badgeCount: c.uncheckedGroceryCount,
                  badgeColor: PantryColors.cyan,
                  badgeBg: PantryColors.cyanContainer,
                  onTap: () {
                    setState(() => _activeTab = PantryTab.grocery);
                    closeDrawerIfNeeded();
                  },
                ),
                _SidebarNavItem(
                  icon: Icons.kitchen_outlined,
                  label: 'Pantry Inventory',
                  selected: _activeTab == PantryTab.pantry,
                  badgeCount: c.pantryAlertCount,
                  badgeColor: PantryColors.amber,
                  badgeBg: PantryColors.amberContainer,
                  onTap: () {
                    setState(() => _activeTab = PantryTab.pantry);
                    closeDrawerIfNeeded();
                  },
                ),

                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                  child: Text(
                    'QUICK FILTERS',
                    style: PantryTypography.badge(
                      fontSize: 9.5,
                      color: PantryColors.textMuted,
                    ),
                  ),
                ),
                _SidebarFilterItem(
                  icon: Icons.grid_view_rounded,
                  label: 'All Recipes',
                  active:
                      _activeTab == PantryTab.recipes &&
                      _quickFilter == RecipeQuickFilter.all,
                  onTap: () {
                    setState(() {
                      _activeTab = PantryTab.recipes;
                      _quickFilter = RecipeQuickFilter.all;
                    });
                    closeDrawerIfNeeded();
                  },
                ),
                _SidebarFilterItem(
                  icon: Icons.star_outline,
                  label: 'Favorites',
                  active:
                      _activeTab == PantryTab.recipes &&
                      _quickFilter == RecipeQuickFilter.favorites,
                  accent: PantryColors.amber,
                  onTap: () {
                    setState(() {
                      _activeTab = PantryTab.recipes;
                      _quickFilter = RecipeQuickFilter.favorites;
                    });
                    closeDrawerIfNeeded();
                  },
                ),
                _SidebarFilterItem(
                  icon: Icons.check_circle_outline,
                  label: 'Can Cook Now',
                  active:
                      _activeTab == PantryTab.recipes &&
                      _quickFilter == RecipeQuickFilter.canCookNow,
                  accent: PantryColors.emerald,
                  onTap: () {
                    setState(() {
                      _activeTab = PantryTab.recipes;
                      _quickFilter = RecipeQuickFilter.canCookNow;
                    });
                    closeDrawerIfNeeded();
                  },
                ),

                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Row(
                    children: [
                      Text(
                        'CATEGORIES',
                        style: PantryTypography.badge(
                          fontSize: 9.5,
                          color: PantryColors.textMuted,
                        ),
                      ),
                      const Spacer(),
                      if (_selectedCategory != null)
                        GestureDetector(
                          onTap: () => setState(() => _selectedCategory = null),
                          child: Text(
                            'CLEAR',
                            style: PantryTypography.badge(
                              fontSize: 9,
                              color: PantryColors.cyan,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final category in PantryConstants.categories)
                        _CategoryChip(
                          label: category,
                          selected: _selectedCategory == category,
                          onTap: () {
                            setState(() {
                              _activeTab = PantryTab.recipes;
                              _selectedCategory = _selectedCategory == category
                                  ? null
                                  : category;
                            });
                            closeDrawerIfNeeded();
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Shortcut footer legend + optional Sign Out.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: PantryColors.canvas,
              border: Border(top: PantryColors.hairlineBorder),
            ),
            child: Row(
              children: [
                Text(
                  'Ctrl+K • Esc',
                  style: PantryTypography.mono(
                    fontSize: 10,
                    color: PantryColors.textMuted,
                  ),
                ),
                const Spacer(),
                if (widget.onSignOut != null)
                  TextButton.icon(
                    onPressed: () {
                      closeDrawerIfNeeded();
                      widget.onSignOut!();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: PantryColors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.logout, size: 13),
                    label: Text(
                      'Sign Out',
                      style: PantryTypography.mono(
                        fontSize: 10.5,
                        color: PantryColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopToolbar({required bool showMenuButton}) {
    final c = widget.controller;
    final hint = switch (_activeTab) {
      PantryTab.recipes => 'Search recipes, tags, or ingredients...',
      PantryTab.grocery => 'Filter grocery items by name or aisle...',
      PantryTab.pantry => 'Filter pantry inventory by name or aisle...',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: const BoxDecoration(
        color: PantryColors.surface,
        border: Border(bottom: PantryColors.hairlineBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showSummaryPill = constraints.maxWidth >= 700;

          return Row(
            children: [
              if (showMenuButton) ...[
                TelemetryIconButton(
                  icon: Icons.menu,
                  tooltip: 'Open Navigation',
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: TextField(
                    controller: _searchCtrl,
                    focusNode: _searchFocus,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PantryColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: hint,
                      prefixIcon: const Icon(
                        Icons.search,
                        size: 17,
                        color: PantryColors.textMuted,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 15),
                              color: PantryColors.textMuted,
                              onPressed: () => _searchCtrl.clear(),
                            )
                          : Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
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
                                      'Ctrl+K',
                                      style: PantryTypography.mono(
                                        fontSize: 10,
                                        color: PantryColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (showSummaryPill) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: PantryColors.canvas,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.fromBorderSide(PantryColors.hairlineBorder),
                  ),
                  child: Text(
                    '${c.totalRecipeCount} recipes • ${c.totalPantryCount} pantry items • ${c.uncheckedGroceryCount} to buy',
                    style: PantryTypography.mono(
                      fontSize: 11.5,
                      color: PantryColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              OutlinedButton.icon(
                onPressed: _exportCsv,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                icon: const Icon(Icons.download_outlined, size: 15),
                label: const Text('Export CSV'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
    this.badgeColor = PantryColors.emerald,
    this.badgeBg = PantryColors.emeraldContainer,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;
  final Color badgeColor;
  final Color badgeBg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: selected ? PantryColors.emeraldContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
              border: Border.all(
                color: selected
                    ? PantryColors.emerald.withValues(alpha: 0.35)
                    : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected
                      ? PantryColors.emerald
                      : PantryColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? PantryColors.textPrimary
                          : PantryColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (badgeCount > 0)
                  TelemetryBadge(
                    label: '$badgeCount',
                    foreground: badgeColor,
                    background: badgeBg,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarFilterItem extends StatelessWidget {
  const _SidebarFilterItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.accent = PantryColors.cyan,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: active ? PantryColors.surfaceElevated : Colors.transparent,
        borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: active ? accent : PantryColors.textMuted,
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    color: active
                        ? PantryColors.textPrimary
                        : PantryColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? PantryColors.cyanContainer
          : PantryColors.surfaceElevated,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: selected ? PantryColors.cyan : PantryColors.border,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: PantryTypography.mono(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? PantryColors.cyan : PantryColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
