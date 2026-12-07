import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/user_profile.dart';
import '../formatters/profile_level_formatter.dart';
import '../view_models/profile_view_model.dart';
import 'profile_level_arch.dart';
import 'profile_palette.dart';

/// «Decora» (#67): choose the badge, frame and title shown on the profile
/// among the levels already reached; higher levels stay locked.
class ProfileBadgeSheet extends StatelessWidget {
  const ProfileBadgeSheet({super.key, required this.viewModel});

  final ProfileViewModel viewModel;

  Future<void> _choose(BuildContext context, ProfileLevel? badge) async {
    final saved = await viewModel.selectBadge(badge);
    if (saved && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) {
      final theme = Theme.of(context);
      final progress = viewModel.profile?.progress;
      if (progress == null || progress.level == null) {
        return const SizedBox.shrink();
      }
      final chosen = progress.activeBadge;
      final enabled = !viewModel.isSaving;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.profileBadgeSheetTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(context.l10n.profileBadgeSheetHint),
              const SizedBox(height: 12),
              _BadgeOption(
                key: const ValueKey('profile-badge-automatic'),
                level: progress.level!,
                title: context.l10n.profileBadgeAutomatic,
                subtitle: context.l10n.profileBadgeAutomaticHint,
                selected: chosen == null,
                unlocked: true,
                onTap: enabled ? () => _choose(context, null) : null,
              ),
              const Divider(),
              for (final level in ProfileLevel.values)
                _BadgeOption(
                  key: ValueKey('profile-badge-${level.name}'),
                  level: level,
                  title: level.fullLabel,
                  subtitle: progress.isLevelReached(level)
                      ? level.frameLabel
                      : context.l10n.badgeLockedAt(level.fullLabel),
                  selected: chosen == level,
                  unlocked: progress.isLevelReached(level),
                  onTap: enabled ? () => _choose(context, level) : null,
                ),
              if (viewModel.isSavingBadge)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: LinearProgressIndicator(),
                ),
              if (viewModel.badgeError case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _BadgeOption extends StatelessWidget {
  const _BadgeOption({
    super.key,
    required this.level,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.unlocked,
    required this.onTap,
  });

  final ProfileLevel level;
  final String title;
  final String subtitle;
  final bool selected;
  final bool unlocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<ProfilePalette>()!;
    return ListTile(
      enabled: unlocked,
      selected: selected,
      onTap: unlocked && !selected ? onTap : null,
      minVerticalPadding: 12,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: unlocked ? palette.goldSoft : palette.lockedBackground,
          border: Border.all(
            color: unlocked
                ? profileFrameColor(context, level)
                : palette.lockedInk,
            width: 4,
          ),
        ),
        child: Icon(
          unlocked ? profileLevelIcon(level) : Icons.lock_outline,
          size: 20,
          color: unlocked ? palette.goldInk : palette.lockedInk,
        ),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: selected
          ? Icon(Icons.check, color: theme.colorScheme.primary)
          : null,
    );
  }
}
