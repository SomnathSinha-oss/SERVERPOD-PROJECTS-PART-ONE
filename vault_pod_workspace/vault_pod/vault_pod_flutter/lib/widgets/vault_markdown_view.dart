// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;

import '../theme/vault_theme.dart';

/// Custom `markdown` inline syntax that parses `[[Note Title]]` and
/// `[[Note Title|Alias]]` into `<wikilink>` elements.
class WikilinkSyntax extends md.InlineSyntax {
  WikilinkSyntax() : super(r'\[\[([^\[\]|\n]+)(?:\|([^\[\]\n]+))?\]\]');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final target = (match.group(1) ?? '').trim();
    if (target.isEmpty) return false;
    final alias = match.group(2)?.trim();
    final label = (alias != null && alias.isNotEmpty) ? alias : target;

    final element = md.Element.text('wikilink', label)
      ..attributes['target'] = target;
    parser.addNode(element);
    return true;
  }
}

/// Renders `<wikilink>` elements as crisp interactive pills inside
/// [Markdown] / [MarkdownBody].
class WikilinkElementBuilder extends MarkdownElementBuilder {
  WikilinkElementBuilder({
    required this.isNoteResolved,
    required this.onWikilinkTap,
  });

  final bool Function(String targetTitle) isNoteResolved;
  final void Function(String targetTitle) onWikilinkTap;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final v = context.vault;
    final target = (element.attributes['target'] ?? element.textContent).trim();
    final label = element.textContent.trim().isEmpty
        ? target
        : element.textContent.trim();
    final resolved = isNoteResolved(target);

    final fg = resolved ? v.wikilink : v.syncOffline;
    final bg = resolved ? v.wikilinkBg : v.syncOfflineBg;
    final border = resolved
        ? v.wikilink.withValues(alpha: 0.42)
        : v.syncOffline.withValues(alpha: 0.45);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Tooltip(
        message: resolved
            ? 'Open "$target"'
            : 'Unresolved link • Click to create "$target"',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => onWikilinkTap(target),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: VaultRadii.smAll,
                border: Border.all(color: border, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    resolved
                        ? Icons.link_rounded
                        : Icons.add_circle_outline_rounded,
                    size: 12,
                    color: fg,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: v.wikilinkStyle.copyWith(
                      fontSize: (parentStyle?.fontSize ?? 14.5) * 0.92,
                      color: fg,
                      decoration: TextDecoration.none,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders fenced `<pre><code>` blocks inside recessed obsidian wells with
/// JetBrains Mono typography and crisp 1px borders.
class VaultCodeBlockBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final v = context.vault;
    String? language;
    String rawCode = element.textContent;
    if (element.children != null && element.children!.isNotEmpty) {
      final first = element.children!.first;
      if (first is md.Element && first.tag == 'code') {
        final cls = first.attributes['class'] ?? '';
        if (cls.startsWith('language-')) {
          language = cls.substring('language-'.length).trim();
        }
        rawCode = first.textContent;
      }
    }
    if (rawCode.endsWith('\n')) {
      rawCode = rawCode.substring(0, rawCode.length - 1);
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: v.codeBlockDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (language != null && language.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: v.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(VaultRadii.md - 1),
                ),
                border: Border(
                  bottom: BorderSide(color: v.border, width: 1),
                ),
              ),
              child: Text(
                language,
                style: v.tagStyle.copyWith(
                  color: v.textMuted,
                  fontSize: 11,
                ),
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(14),
            child: SelectableText(
              rawCode,
              style: v.codeBlockStyle,
            ),
          ),
        ],
      ),
    );
  }
}

/// Live dark-mode Markdown viewer supporting GFM tables, checklists, code
/// blocks, and interactive `[[wikilink]]` pills.
class VaultMarkdownView extends StatelessWidget {
  const VaultMarkdownView({
    super.key,
    required this.content,
    required this.isNoteResolved,
    required this.onWikilinkTap,
    this.onToggleCheckbox,
    this.padding = const EdgeInsets.fromLTRB(28, 20, 28, 64),
  });

  final String content;
  final bool Function(String targetTitle) isNoteResolved;
  final void Function(String targetTitle) onWikilinkTap;

  /// Optional callback invoked when a user clicks a task-list checkbox in
  /// Preview/Split mode. Receives the 0-based index of the task checkbox.
  final void Function(int checkboxIndex, bool newValue)? onToggleCheckbox;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final textTheme = Theme.of(context).textTheme;

    if (content.trim().isEmpty) {
      return Center(
        child: Text(
          'Start writing Markdown… Use [[Note Title]] to link notes.',
          style: textTheme.bodyMedium?.copyWith(color: v.textMuted),
        ),
      );
    }

    int checkboxCounter = 0;

    final styleSheet = MarkdownStyleSheet(
      p: textTheme.bodyLarge?.copyWith(
        color: v.textPrimary.withValues(alpha: 0.94),
        height: 1.65,
        fontSize: 14.5,
      ),
      pPadding: const EdgeInsets.only(bottom: 10),
      h1: textTheme.displaySmall?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: v.textPrimary,
        letterSpacing: -0.5,
        height: 1.25,
      ),
      h1Padding: const EdgeInsets.only(top: 6, bottom: 12),
      h2: textTheme.headlineMedium?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: v.textPrimary,
        letterSpacing: -0.3,
        height: 1.32,
      ),
      h2Padding: const EdgeInsets.only(top: 20, bottom: 8),
      h3: textTheme.headlineSmall?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: v.textPrimary,
        height: 1.35,
      ),
      h3Padding: const EdgeInsets.only(top: 16, bottom: 6),
      h4: textTheme.titleMedium?.copyWith(color: v.textPrimary),
      strong: const TextStyle(fontWeight: FontWeight.w600),
      em: const TextStyle(fontStyle: FontStyle.italic),
      a: v.wikilinkStyle,
      code: v.inlineCodeStyle.copyWith(
        fontSize: 12.8,
        backgroundColor: v.surfaceElevated,
        color: const Color(0xFF93C5FD),
      ),
      codeblockDecoration: v.codeBlockDecoration,
      codeblockPadding: EdgeInsets.zero,
      blockquote: textTheme.bodyLarge?.copyWith(
        color: v.textSecondary,
        fontStyle: FontStyle.italic,
        height: 1.6,
        fontSize: 14.2,
      ),
      blockquotePadding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      blockquoteDecoration: BoxDecoration(
        color: v.surface.withValues(alpha: 0.7),
        borderRadius: const BorderRadius.horizontal(
          right: Radius.circular(VaultRadii.sm),
        ),
        border: Border(
          left: BorderSide(color: v.accent, width: 3),
        ),
      ),
      listBullet: textTheme.bodyLarge?.copyWith(
        color: v.accent,
        fontWeight: FontWeight.w600,
      ),
      listIndent: 22,
      blockSpacing: 10,
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: v.border, width: 1)),
      ),
      tableBorder: TableBorder.all(color: v.border, width: 1),
      tableHead: textTheme.labelLarge?.copyWith(
        color: v.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      tableBody: textTheme.bodyMedium?.copyWith(
        color: v.textPrimary.withValues(alpha: 0.9),
      ),
      tableHeadAlign: TextAlign.left,
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      tableCellsDecoration: BoxDecoration(color: v.surfaceWell),
      checkbox: textTheme.bodyLarge?.copyWith(color: v.accent),
    );

    return SelectionArea(
      child: Markdown(
        data: content,
        padding: padding,
        selectable: false,
        extensionSet: md.ExtensionSet.gitHubFlavored,
        inlineSyntaxes: [WikilinkSyntax()],
        styleSheet: styleSheet,
        builders: {
          'wikilink': WikilinkElementBuilder(
            isNoteResolved: isNoteResolved,
            onWikilinkTap: onWikilinkTap,
          ),
          'pre': VaultCodeBlockBuilder(),
        },
        checkboxBuilder: (checked) {
          final index = checkboxCounter++;
          return Padding(
            padding: const EdgeInsets.only(right: 6, top: 2),
            child: InkWell(
              onTap: onToggleCheckbox != null
                  ? () => onToggleCheckbox!(index, !checked)
                  : null,
              borderRadius: BorderRadius.circular(4),
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: checked ? v.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: checked ? v.accent : v.borderStrong,
                    width: 1.4,
                  ),
                ),
                child: checked
                    ? const Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: Color(0xFF0A0F1F),
                      )
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Utility to flip the N-th Markdown task-list checkbox (`- [ ]` ↔ `- [x]`)
/// outside fenced code blocks.
String toggleMarkdownCheckboxAt(String markdown, int targetIndex, bool value) {
  final checkboxPattern = RegExp(
    r'^(\s*[-*+]\s+\[)([ xX])(\])',
    multiLine: true,
  );
  int current = 0;
  return markdown.replaceAllMapped(checkboxPattern, (match) {
    if (current++ == targetIndex) {
      return '${match.group(1)}${value ? 'x' : ' '}${match.group(3)}';
    }
    return match.group(0)!;
  });
}
