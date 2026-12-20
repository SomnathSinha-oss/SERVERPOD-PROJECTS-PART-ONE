// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/vault_controller.dart';
import '../theme/vault_theme.dart';
import '../widgets/quick_switcher_dialog.dart';
import '../widgets/vault_editor_pane.dart';
import '../widgets/vault_inspector.dart';
import '../widgets/vault_sidebar.dart';

/// Responsive 3-pane desktop/web workspace for VaultPod with keyboard-first
/// navigation (`Ctrl/Cmd+K`, `Ctrl/Cmd+N`, `Ctrl/Cmd+Shift+P`).
class VaultShell extends StatefulWidget {
  const VaultShell({
    super.key,
    required this.controller,
    this.onRequestSignIn,
    this.onSignOut,
  });

  final VaultController controller;
  final VoidCallback? onRequestSignIn;
  final VoidCallback? onSignOut;

  @override
  State<VaultShell> createState() => _VaultShellState();
}

class _VaultShellState extends State<VaultShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FocusNode _titleFocusNode = FocusNode();

  static const double _wideBreakpoint = 1120;
  static const double _mediumBreakpoint = 780;

  void _handleNewNote() {
    widget.controller.createNote();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _titleFocusNode.requestFocus();
    });
  }

  void _openQuickSwitcher() {
    showQuickSwitcherDialog(
      context,
      controller: widget.controller,
      onNewNote: _handleNewNote,
    );
  }

  @override
  void dispose() {
    _titleFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        // Quick Switcher (Ctrl+K / Cmd+K)
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _openQuickSwitcher,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _openQuickSwitcher,

        // New Note (Ctrl+N / Cmd+N)
        const SingleActivator(LogicalKeyboardKey.keyN, control: true):
            _handleNewNote,
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true):
            _handleNewNote,

        // Toggle Split / Preview (Ctrl+Shift+P / Cmd+Shift+P)
        const SingleActivator(
          LogicalKeyboardKey.keyP,
          control: true,
          shift: true,
        ): c.toggleSplitPreview,
        const SingleActivator(
          LogicalKeyboardKey.keyP,
          meta: true,
          shift: true,
        ): c.toggleSplitPreview,

        // Toggle Left Vault Explorer (Ctrl+\ / Cmd+\)
        const SingleActivator(LogicalKeyboardKey.backslash, control: true):
            c.toggleSidebar,
        const SingleActivator(LogicalKeyboardKey.backslash, meta: true):
            c.toggleSidebar,

        // Toggle Right Context Inspector (Ctrl+Shift+I / Cmd+Shift+I)
        const SingleActivator(
          LogicalKeyboardKey.keyI,
          control: true,
          shift: true,
        ): c.toggleInspector,
        const SingleActivator(
          LogicalKeyboardKey.keyI,
          meta: true,
          shift: true,
        ): c.toggleInspector,
      },
      child: Focus(
        autofocus: true,
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final isWide = width >= _wideBreakpoint;
                final isMedium = width >= _mediumBreakpoint;

                final showInlineSidebar = isMedium && c.isSidebarOpen;
                final showInlineInspector = isWide && c.isInspectorOpen;

                void toggleSidebar() {
                  if (isMedium) {
                    c.toggleSidebar();
                  } else {
                    _scaffoldKey.currentState?.openDrawer();
                  }
                }

                void toggleInspector() {
                  if (isWide) {
                    c.toggleInspector();
                  } else {
                    _scaffoldKey.currentState?.openEndDrawer();
                  }
                }

                return Scaffold(
                  key: _scaffoldKey,
                  backgroundColor: context.vault.canvas,
                  drawer: isMedium
                      ? null
                      : Drawer(
                          backgroundColor: context.vault.surfaceWell,
                          width: 286,
                          child: SafeArea(
                            child: VaultSidebar(
                              controller: c,
                              onCollapse: () => Navigator.of(context).pop(),
                              onNewNote: () {
                                Navigator.of(context).pop();
                                _handleNewNote();
                              },
                              onOpenQuickSwitcher: () {
                                Navigator.of(context).pop();
                                _openQuickSwitcher();
                              },
                              onNoteSelected: () => Navigator.of(context).pop(),
                              onRequestSignIn: widget.onRequestSignIn != null
                                  ? () {
                                      Navigator.of(context).pop();
                                      widget.onRequestSignIn!();
                                    }
                                  : null,
                              onSignOut: widget.onSignOut != null
                                  ? () {
                                      Navigator.of(context).pop();
                                      widget.onSignOut!();
                                    }
                                  : null,
                            ),
                          ),
                        ),
                  endDrawer: isWide
                      ? null
                      : Drawer(
                          backgroundColor: context.vault.surfaceWell,
                          width: 280,
                          child: SafeArea(
                            child: VaultInspector(
                              controller: c,
                              onCollapse: () => Navigator.of(context).pop(),
                              onNavigate: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ),
                  body: SafeArea(
                    child: Row(
                      children: [
                        if (showInlineSidebar)
                          VaultSidebar(
                            controller: c,
                            onCollapse: c.toggleSidebar,
                            onNewNote: _handleNewNote,
                            onOpenQuickSwitcher: _openQuickSwitcher,
                            onRequestSignIn: widget.onRequestSignIn,
                            onSignOut: widget.onSignOut,
                          ),
                        Expanded(
                          child: VaultEditorPane(
                            controller: c,
                            titleFocusNode: _titleFocusNode,
                            showSidebarToggle: !showInlineSidebar,
                            showInspectorToggle: !showInlineInspector,
                            onToggleSidebar: toggleSidebar,
                            onToggleInspector: toggleInspector,
                            onOpenQuickSwitcher: _openQuickSwitcher,
                          ),
                        ),
                        if (showInlineInspector)
                          VaultInspector(
                            controller: c,
                            onCollapse: c.toggleInspector,
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
