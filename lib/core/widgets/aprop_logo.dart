import 'package:flutter/material.dart';

import '../l10n/locale_controller.dart';

/// Shared brand asset; dark mode uses its own light-on-dark variant.
class APropLogo extends StatelessWidget {
  const APropLogo({
    super.key,
    this.height = 80,
    this.alignment = Alignment.center,
  });

  final double height;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    // The dark-green logo would vanish on a dark background (#29, #358):
    // dark mode uses a cream-on-transparent variant instead of a light box.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      // TODO(DP-047): Confirm the transparent brand asset with the team.
      isDark
          ? 'assets/branding/aprop_logo_dark.png'
          : 'assets/branding/aprop_logo_transparent.png',
      height: height,
      fit: BoxFit.contain,
      alignment: alignment,
      filterQuality: FilterQuality.high,
      semanticLabel: currentL10n.appTitle,
    );
  }
}
