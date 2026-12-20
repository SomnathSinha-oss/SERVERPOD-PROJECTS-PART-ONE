// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../services/study_engine.dart';
import '../theme/study_theme.dart';

enum _BlockKind { text, mathBlock, codeBlock }

class _ContentBlock {
  const _ContentBlock(this.kind, this.content);

  final _BlockKind kind;
  final String content;
}

enum _InlineKind { text, bold, code, math }

class _InlineToken {
  const _InlineToken(this.kind, this.content);

  final _InlineKind kind;
  final String content;
}

/// Splits Markdown/LaTeX input into prose, `$$...$$` math blocks, and fenced
/// code blocks while delegating LaTeX segmentation to [parseLatexSegments].
List<_ContentBlock> _parseBlocks(String input) {
  final blocks = <_ContentBlock>[];
  final length = input.length;
  var cursor = 0;
  var textStart = 0;

  void flushProseAndMath(int end) {
    if (end <= textStart) return;
    final slice = input.substring(textStart, end);
    for (final segment in parseLatexSegments(slice)) {
      if (segment.type == LatexSegmentType.blockMath) {
        blocks.add(_ContentBlock(_BlockKind.mathBlock, segment.content));
      } else if (segment.type == LatexSegmentType.inlineMath) {
        final raw = '\$${segment.content}\$';
        if (blocks.isNotEmpty && blocks.last.kind == _BlockKind.text) {
          final prev = blocks.removeLast().content;
          blocks.add(_ContentBlock(_BlockKind.text, '$prev$raw'));
        } else {
          blocks.add(_ContentBlock(_BlockKind.text, raw));
        }
      } else if (segment.content.isNotEmpty) {
        if (blocks.isNotEmpty && blocks.last.kind == _BlockKind.text) {
          final prev = blocks.removeLast().content;
          blocks.add(_ContentBlock(_BlockKind.text, '$prev${segment.content}'));
        } else {
          blocks.add(_ContentBlock(_BlockKind.text, segment.content));
        }
      }
    }
  }

  while (cursor < length) {
    // Fenced code block ```...``` (bypass LaTeX parsing inside code fences)
    if (input.startsWith('```', cursor)) {
      final closeIdx = input.indexOf('```', cursor + 3);
      if (closeIdx != -1) {
        flushProseAndMath(cursor);
        var inner = input.substring(cursor + 3, closeIdx);
        final firstNewline = inner.indexOf('\n');
        if (firstNewline != -1 &&
            !inner.substring(0, firstNewline).contains(' ')) {
          inner = inner.substring(firstNewline + 1);
        }
        blocks.add(_ContentBlock(_BlockKind.codeBlock, inner.trimRight()));
        cursor = closeIdx + 3;
        textStart = cursor;
        continue;
      }
    }
    cursor++;
  }

  flushProseAndMath(length);
  return blocks
      .where(
        (b) => b.kind != _BlockKind.text || b.content.trim().isNotEmpty,
      )
      .map(
        (b) => b.kind == _BlockKind.text
            ? _ContentBlock(_BlockKind.text, b.content.trim())
            : b,
      )
      .toList(growable: false);
}

/// Tokenizes a single line or paragraph into plain text, `**bold**`, `` `code` ``,
/// and inline `$...$` LaTeX math spans via [parseLatexSegments].
List<_InlineToken> _parseInline(String input) {
  final tokens = <_InlineToken>[];
  for (final segment in parseLatexSegments(input)) {
    if (segment.isMath) {
      tokens.add(_InlineToken(_InlineKind.math, segment.content));
      continue;
    }
    tokens.addAll(_parseProseInline(segment.content));
  }
  return tokens;
}

List<_InlineToken> _parseProseInline(String input) {
  final tokens = <_InlineToken>[];
  final buffer = StringBuffer();
  var i = 0;

  void flushText() {
    if (buffer.isEmpty) return;
    tokens.add(_InlineToken(_InlineKind.text, buffer.toString()));
    buffer.clear();
  }

  while (i < input.length) {
    // Inline code `...`
    if (input[i] == '`') {
      final end = input.indexOf('`', i + 1);
      if (end != -1) {
        flushText();
        tokens.add(_InlineToken(_InlineKind.code, input.substring(i + 1, end)));
        i = end + 1;
        continue;
      }
    }

    // Bold **...**
    if (input.startsWith('**', i)) {
      final end = input.indexOf('**', i + 2);
      if (end != -1 && end > i + 2) {
        flushText();
        tokens.add(_InlineToken(_InlineKind.bold, input.substring(i + 2, end)));
        i = end + 2;
        continue;
      }
    }

    buffer.write(input[i]);
    i++;
  }

  flushText();
  return tokens;
}

/// Renders mixed Markdown prose, inline `$...$`, and display `$$...$$` LaTeX
/// equations using `flutter_math_fork`, with graceful fallback on syntax errors.
class LatexContentView extends StatelessWidget {
  const LatexContentView({
    super.key,
    required this.content,
    this.textStyle,
    this.mathFontSize = 15,
    this.blockMathFontSize = 17,
    this.selectable = true,
  });

  final String content;
  final TextStyle? textStyle;
  final double mathFontSize;
  final double blockMathFontSize;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    if (content.trim().isEmpty) {
      return Text(
        'Nothing to preview yet.',
        style: StudyTypography.meta(color: StudyColors.textMuted),
      );
    }

    final baseStyle =
        textStyle ??
        Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: StudyColors.textPrimary,
          height: 1.6,
        ) ??
        const TextStyle(color: StudyColors.textPrimary, fontSize: 14);

    final blocks = _parseBlocks(content);
    final children = <Widget>[];

    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      if (i > 0) children.add(const SizedBox(height: 12));

      switch (block.kind) {
        case _BlockKind.mathBlock:
          children.add(
            _MathBlockContainer(
              tex: block.content,
              fontSize: blockMathFontSize,
            ),
          );
        case _BlockKind.codeBlock:
          children.add(_CodeBlockContainer(code: block.content));
        case _BlockKind.text:
          final paragraphs = block.content.split(RegExp(r'\n\s*\n'));
          for (var p = 0; p < paragraphs.length; p++) {
            if (p > 0) children.add(const SizedBox(height: 10));
            final paragraph = paragraphs[p].trim();
            if (paragraph.isEmpty) continue;
            children.add(
              _MixedInlineText(
                text: paragraph,
                baseStyle: baseStyle,
                mathFontSize: mathFontSize,
                selectable: selectable,
              ),
            );
          }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

/// Compact mixed text + inline math widget for question titles and feed previews.
class LatexInlineText extends StatelessWidget {
  const LatexInlineText({
    super.key,
    required this.content,
    required this.style,
    this.mathFontSize,
    this.maxLines,
    this.overflow = TextOverflow.ellipsis,
  });

  final String content;
  final TextStyle style;
  final double? mathFontSize;
  final int? maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final normalized = content
        .replaceAll(RegExp(r'```[\s\S]*?```'), '[code]')
        .replaceAllMapped(
          RegExp(r'\$\$([\s\S]*?)\$\$'),
          (m) => '\$${m.group(1)!.replaceAll('\n', ' ').trim()}\$',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    final tokens = _parseInline(normalized);
    final effectiveMathSize = mathFontSize ?? ((style.fontSize ?? 14) * 1.04);

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final token in tokens)
            _buildInlineSpan(
              token,
              baseStyle: style,
              mathFontSize: effectiveMathSize,
            ),
        ],
      ),
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

class _MixedInlineText extends StatelessWidget {
  const _MixedInlineText({
    required this.text,
    required this.baseStyle,
    required this.mathFontSize,
    required this.selectable,
  });

  final String text;
  final TextStyle baseStyle;
  final double mathFontSize;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final tokens = _parseInline(text);
    final span = TextSpan(
      style: baseStyle,
      children: [
        for (final token in tokens)
          _buildInlineSpan(
            token,
            baseStyle: baseStyle,
            mathFontSize: mathFontSize,
          ),
      ],
    );
    return Text.rich(span);
  }
}

InlineSpan _buildInlineSpan(
  _InlineToken token, {
  required TextStyle baseStyle,
  required double mathFontSize,
}) {
  return switch (token.kind) {
    _InlineKind.text => TextSpan(text: token.content),
    _InlineKind.bold => TextSpan(
      text: token.content,
      style: baseStyle.copyWith(fontWeight: FontWeight.w700),
    ),
    _InlineKind.code => WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: StudyColors.surfaceElevated,
          borderRadius: BorderRadius.circular(StudyRadii.xs),
          border: Border.all(color: StudyColors.border, width: 1),
        ),
        child: Text(
          token.content,
          style: StudyTypography.monoCode(
            color: StudyColors.cyan,
            fontSize: (baseStyle.fontSize ?? 14) - 1,
            height: 1.3,
          ),
        ),
      ),
    ),
    _InlineKind.math => WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Math.tex(
          token.content,
          mathStyle: MathStyle.text,
          textStyle: TextStyle(
            color: StudyColors.cyan,
            fontSize: mathFontSize,
          ),
          onErrorFallback: (err) => Tooltip(
            message: 'Invalid LaTeX: ${err.message}',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: StudyDecorations.pill(
                backgroundColor: StudyColors.crimsonTint,
                borderColor: StudyColors.crimsonBorder,
              ),
              child: Text(
                '\$${token.content}\$',
                style: StudyTypography.monoCode(
                  color: StudyColors.crimson,
                  fontSize: mathFontSize - 1,
                  height: 1.25,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  };
}

class _MathBlockContainer extends StatelessWidget {
  const _MathBlockContainer({required this.tex, required this.fontSize});

  final String tex;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: StudyDecorations.latexBlock(),
      child: Stack(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(18, 16, 48, 16),
            child: Math.tex(
              tex,
              mathStyle: MathStyle.display,
              textStyle: TextStyle(
                color: StudyColors.textPrimary,
                fontSize: fontSize,
              ),
              onErrorFallback: (err) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '\$\$$tex\$\$',
                    style: StudyTypography.monoCode(
                      color: StudyColors.crimson,
                      fontSize: fontSize - 2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'LaTeX syntax fallback: ${err.message}',
                    style: StudyTypography.meta(
                      color: StudyColors.crimson,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: StudyDecorations.pill(
                backgroundColor: StudyColors.cyanTint,
                borderColor: StudyColors.cyanBorder,
              ),
              child: Text(
                'TeX',
                style: StudyTypography.badge(
                  color: StudyColors.cyan,
                  fontSize: 9.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeBlockContainer extends StatelessWidget {
  const _CodeBlockContainer({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: StudyDecorations.panel(
        color: StudyColors.canvas,
        borderColor: StudyColors.border,
        radius: StudyRadii.sm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(12),
        child: Text(
          code,
          style: StudyTypography.monoCode(
            color: StudyColors.textPrimary,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}

/// Quick-insert snippet definition for the LaTeX editor toolbar.
class LatexSnippet {
  const LatexSnippet({
    required this.label,
    required this.insertion,
    required this.tooltip,
  });

  final String label;
  final String insertion;
  final String tooltip;
}

/// Default math snippet chips displayed in StudyPod composers.
const List<LatexSnippet> defaultLatexSnippets = [
  LatexSnippet(
    label: r'\frac{a}{b}',
    insertion: r'$\frac{a}{b}$',
    tooltip: 'Insert fraction',
  ),
  LatexSnippet(
    label: r'\int',
    insertion: r'$$\int_{a}^{b} f(x) \, dx$$',
    tooltip: 'Insert definite integral block',
  ),
  LatexSnippet(
    label: r'\sum',
    insertion: r'$$\sum_{n=0}^{\infty} x_n$$',
    tooltip: 'Insert summation block',
  ),
  LatexSnippet(
    label: r'V_{out}',
    insertion: r'$V_{out}$',
    tooltip: 'Insert output voltage variable',
  ),
  LatexSnippet(
    label: r'e^{j\omega t}',
    insertion: r'$e^{j\omega t}$',
    tooltip: 'Insert complex exponential',
  ),
  LatexSnippet(
    label: r'\sqrt{x}',
    insertion: r'$\sqrt{x}$',
    tooltip: 'Insert square root',
  ),
];

enum _EditorMode { write, preview, split }

/// Reusable Markdown + LaTeX composer supporting `Write`, `Live LaTeX Preview`,
/// and wide-screen `Split` modes with cursor-aware snippet insertion.
class LatexEditorPane extends StatefulWidget {
  const LatexEditorPane({
    super.key,
    required this.controller,
    this.hintText =
        r'Explain your reasoning. Use $...$ for inline math or $$...$$ for display equations.',
    this.minLines = 6,
    this.maxLines = 12,
    this.focusNode,
    this.snippets = defaultLatexSnippets,
  });

  final TextEditingController controller;
  final String hintText;
  final int minLines;
  final int maxLines;
  final FocusNode? focusNode;
  final List<LatexSnippet> snippets;

  @override
  State<LatexEditorPane> createState() => _LatexEditorPaneState();
}

class _LatexEditorPaneState extends State<LatexEditorPane> {
  _EditorMode? _userMode;

  void _insertSnippet(String snippet) {
    final value = widget.controller.value;
    final selection = value.selection;
    final text = value.text;

    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final updated = text.replaceRange(start, end, snippet);
    final newOffset = start + snippet.length;

    widget.controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: newOffset),
    );
    widget.focusNode?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final canSplit = constraints.maxWidth >= 620;
        final mode =
            _userMode ?? (canSplit ? _EditorMode.split : _EditorMode.write);
        final effectiveMode = (!canSplit && mode == _EditorMode.split)
            ? _EditorMode.write
            : mode;

        return Container(
          decoration: StudyDecorations.panel(
            color: StudyColors.surface,
            borderColor: StudyColors.border,
            radius: StudyRadii.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Toolbar with mode toggles and quick math snippets
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  color: StudyColors.surfaceElevated,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(StudyRadii.md - 1),
                  ),
                  border: Border(
                    bottom: BorderSide(color: StudyColors.border, width: 1),
                  ),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ModeChip(
                          label: 'Write',
                          icon: Icons.edit_outlined,
                          selected: effectiveMode == _EditorMode.write,
                          onTap: () =>
                              setState(() => _userMode = _EditorMode.write),
                        ),
                        const SizedBox(width: 4),
                        _ModeChip(
                          label: 'Preview',
                          icon: Icons.functions_rounded,
                          selected: effectiveMode == _EditorMode.preview,
                          onTap: () =>
                              setState(() => _userMode = _EditorMode.preview),
                        ),
                        if (canSplit) ...[
                          const SizedBox(width: 4),
                          _ModeChip(
                            label: 'Split',
                            icon: Icons.vertical_split_outlined,
                            selected: effectiveMode == _EditorMode.split,
                            onTap: () =>
                                setState(() => _userMode = _EditorMode.split),
                          ),
                        ],
                      ],
                    ),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final snippet in widget.snippets)
                          Tooltip(
                            message: snippet.tooltip,
                            child: InkWell(
                              onTap: () => _insertSnippet(snippet.insertion),
                              borderRadius: BorderRadius.circular(
                                StudyRadii.xs,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 4,
                                ),
                                decoration: StudyDecorations.pill(
                                  backgroundColor: StudyColors.mathSurface,
                                  borderColor: StudyColors.cyanBorder,
                                ),
                                child: Text(
                                  snippet.label,
                                  style: StudyTypography.monoCode(
                                    color: StudyColors.cyan,
                                    fontSize: 11,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Editor / preview body
              Padding(
                padding: const EdgeInsets.all(10),
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: widget.controller,
                  builder: (context, value, _) {
                    final editor = TextField(
                      controller: widget.controller,
                      focusNode: widget.focusNode,
                      minLines: widget.minLines,
                      maxLines: widget.maxLines,
                      style: StudyTypography.monoCode(
                        color: StudyColors.textPrimary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                      decoration: InputDecoration(
                        hintText: widget.hintText,
                        fillColor: StudyColors.canvas,
                        border: OutlineInputBorder(
                          borderRadius: StudyRadii.smAll,
                          borderSide: const BorderSide(
                            color: StudyColors.border,
                          ),
                        ),
                      ),
                    );

                    final preview = Container(
                      constraints: BoxConstraints(
                        minHeight: (widget.minLines * 22.0).clamp(112, 260),
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: StudyDecorations.panel(
                        color: StudyColors.canvas,
                        borderColor: StudyColors.borderSubtle,
                        radius: StudyRadii.sm,
                      ),
                      child: LatexContentView(
                        content: value.text,
                        mathFontSize: 14,
                        blockMathFontSize: 15.5,
                        selectable: false,
                      ),
                    );

                    return switch (effectiveMode) {
                      _EditorMode.write => editor,
                      _EditorMode.preview => preview,
                      _EditorMode.split => Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: editor),
                          const SizedBox(width: 10),
                          Expanded(child: preview),
                        ],
                      ),
                    };
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? StudyColors.cyan : StudyColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(StudyRadii.xs),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? StudyColors.cyanTint : Colors.transparent,
          borderRadius: BorderRadius.circular(StudyRadii.xs),
          border: Border.all(
            color: selected ? StudyColors.cyanBorder : StudyColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
            Text(
              label,
              style: StudyTypography.badge(color: fg, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}
