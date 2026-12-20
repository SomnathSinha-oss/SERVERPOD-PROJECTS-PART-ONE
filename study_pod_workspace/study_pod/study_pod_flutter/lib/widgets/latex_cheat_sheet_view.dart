// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../theme/study_theme.dart';

class _CheatItem {
  const _CheatItem({
    required this.name,
    required this.tex,
    required this.copyValue,
  });

  final String name;
  final String tex;
  final String copyValue;
}

class _CheatSection {
  const _CheatSection({required this.title, required this.items});

  final String title;
  final List<_CheatItem> items;
}

const List<_CheatSection> _sections = [
  _CheatSection(
    title: 'Core Syntax & Formatting',
    items: [
      _CheatItem(
        name: 'Fraction',
        tex: r'\frac{a}{b}',
        copyValue: r'$\frac{a}{b}$',
      ),
      _CheatItem(
        name: 'Square Root',
        tex: r'\sqrt{x^2 + y^2}',
        copyValue: r'$\sqrt{x^2 + y^2}$',
      ),
      _CheatItem(
        name: 'Definite Integral',
        tex: r'\int_{a}^{b} f(x)\,dx',
        copyValue: r'$$\int_{a}^{b} f(x)\,dx$$',
      ),
      _CheatItem(
        name: 'Summation',
        tex: r'\sum_{n=0}^{\infty} x_n',
        copyValue: r'$$\sum_{n=0}^{\infty} x_n$$',
      ),
    ],
  ),
  _CheatSection(
    title: 'Analog Electronics & Signals',
    items: [
      _CheatItem(
        name: 'Output Voltage Gain',
        tex: r'V_{out} = -g_m R_o V_{in}',
        copyValue: r'$V_{out} = -g_m R_o V_{in}$',
      ),
      _CheatItem(
        name: 'RC Low-Pass Transfer',
        tex: r'H(s) = \frac{1}{1 + sRC}',
        copyValue: r'$$H(s) = \frac{1}{1 + sRC}$$',
      ),
      _CheatItem(
        name: 'Laplace Transform',
        tex: r'X(s) = \int_{-\infty}^{\infty} x(t)e^{-st}\,dt',
        copyValue: r'$$X(s) = \int_{-\infty}^{\infty} x(t)e^{-st}\,dt$$',
      ),
      _CheatItem(
        name: 'Fourier Phasor',
        tex: r'e^{j\omega t} = \cos(\omega t) + j\sin(\omega t)',
        copyValue: r'$e^{j\omega t} = \cos(\omega t) + j\sin(\omega t)$',
      ),
    ],
  ),
  _CheatSection(
    title: 'Linear Algebra & Algorithms',
    items: [
      _CheatItem(
        name: 'Quadratic Form',
        tex: r'x^T (A^T A) x = \|Ax\|_2^2',
        copyValue: r'$$x^T (A^T A) x = \|Ax\|_2^2$$',
      ),
      _CheatItem(
        name: '2x2 Matrix',
        tex: r'\begin{bmatrix} a & b \\ c & d \end{bmatrix}',
        copyValue: r'$$\begin{bmatrix} a & b \\ c & d \end{bmatrix}$$',
      ),
      _CheatItem(
        name: 'Big-O Bound',
        tex: r'T(n) = O(|E| + |V|\log|V|)',
        copyValue: r'$T(n) = O(|E| + |V|\log|V|)$',
      ),
      _CheatItem(
        name: 'Master Theorem',
        tex: r'T(n) = aT\!\left(\frac{n}{b}\right) + f(n)',
        copyValue: r'$$T(n) = aT\!\left(\frac{n}{b}\right) + f(n)$$',
      ),
    ],
  ),
];

/// Interactive quick-reference sheet with live rendered LaTeX equations and
/// one-click copy-to-clipboard snippets.
class LatexCheatSheetView extends StatelessWidget {
  const LatexCheatSheetView({super.key});

  Future<void> _copy(BuildContext context, _CheatItem item) async {
    await Clipboard.setData(ClipboardData(text: item.copyValue));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${item.name}: ${item.copyValue}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'LaTeX Cheat Sheet',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                r'Wrap inline math in $...$ and display equations in $$...$$. Click any card to copy.',
                style: StudyTypography.meta(color: StudyColors.textSecondary),
              ),
              const SizedBox(height: 18),
              for (final section in _sections) ...[
                Text(
                  section.title.toUpperCase(),
                  style: StudyTypography.badge(
                    color: StudyColors.cyan,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 780 ? 2 : 1;
                    final spacing = 12.0;
                    final cardWidth =
                        (constraints.maxWidth - (spacing * (columns - 1))) /
                        columns;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final item in section.items)
                          SizedBox(
                            width: cardWidth,
                            child: InkWell(
                              onTap: () => _copy(context, item),
                              borderRadius: StudyRadii.mdAll,
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: StudyDecorations.panel(
                                  color: StudyColors.surface,
                                  borderColor: StudyColors.border,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            color: StudyColors.textPrimary,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const Spacer(),
                                        const Icon(
                                          Icons.copy_rounded,
                                          size: 14,
                                          color: StudyColors.textMuted,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                      decoration: StudyDecorations.latexBlock(),
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Math.tex(
                                          item.tex,
                                          mathStyle: MathStyle.display,
                                          textStyle: const TextStyle(
                                            color: StudyColors.textPrimary,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.copyValue,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: StudyTypography.monoCode(
                                        color: StudyColors.cyan,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
