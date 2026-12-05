import 'package:flutter/material.dart';

import '../l10n/locale_controller.dart';

/// Shared brand asset. In dark mode it sits on a light backdrop.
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
    final logo = Image.asset(
      // TODO(DP-047): Confirm the transparent brand asset with the team.
      'assets/branding/aprop_logo_transparent.png',
      height: height,
      fit: BoxFit.contain,
      alignment: alignment,
      filterQuality: FilterQuality.high,
      semanticLabel: currentL10n.appTitle,
    );
    final theme = Theme.of(context);
    if (theme.brightness != Brightness.dark) return logo;
    // The dark-green logo would vanish on a dark background (#29).
    return Align(
      alignment: alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.inverseSurface,
          borderRadius: BorderRadius.circular(height / 4),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: height / 5,
            vertical: height / 10,
          ),
          child: logo,
        ),
      ),
    );
  }
}
