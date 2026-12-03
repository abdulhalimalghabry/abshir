import 'package:flutter/material.dart';

import '../theme/ab_theme.dart';
import '../tokens/ab_tokens.g.dart';

/// Placeholder brand mark until the logo exists (components.md §1).
/// A text wordmark, not an image: nothing borrowed, easy to swap.
class AbWordmark extends StatelessWidget {
  const AbWordmark({super.key, required this.name, this.slogan, this.onDark = false, this.size = 28});
  final String name;
  final String? slogan;
  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = onDark ? c.onDark : c.text;
    return Semantics(
      label: slogan == null ? name : '$name. $slogan',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: size * 0.42,
                  height: size * 0.42,
                  margin: EdgeInsets.only(right: size * 0.18),
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                ),
                Text(
                  name,
                  style: context.text.display.copyWith(color: fg, fontSize: size, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          if (slogan != null) ...[
            const SizedBox(height: AbSpace.xxs),
            Text(slogan!, style: context.text.caption.copyWith(color: onDark ? c.onDarkMuted : c.textMuted)),
          ],
        ],
      ),
    );
  }
}
