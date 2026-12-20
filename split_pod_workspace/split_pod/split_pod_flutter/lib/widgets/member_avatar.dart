// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/split_types.dart';
import '../theme/split_theme.dart';

/// Compact circular avatar rendered with member initials and obsidian-tuned hex ring.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.name,
    this.colorHex,
    this.size = 28,
    this.showBorder = true,
  });

  final String name;
  final String? colorHex;
  final double size;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final accent = parseHexColor(colorHex, fallback: SplitColors.info);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        shape: BoxShape.circle,
        border: showBorder
            ? Border.all(color: accent.withValues(alpha: 0.7), width: 1.2)
            : null,
      ),
      child: Text(
        initialsFor(name),
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: accent,
          letterSpacing: 0.2,
          height: 1,
        ),
      ),
    );
  }
}
