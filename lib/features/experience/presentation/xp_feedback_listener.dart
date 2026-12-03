import 'package:flutter/material.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../profile/presentation/formatters/profile_level_formatter.dart';
import '../xp_feedback.dart';

/// Shows the latest XP gain as a snackbar. One host for the whole session,
/// so each of the four actions only has to call [XpFeedback.afterAction].
class XpFeedbackListener extends StatefulWidget {
  const XpFeedbackListener({
    super.key,
    required this.feedback,
    required this.child,
  });

  final XpFeedback feedback;
  final Widget child;

  @override
  State<XpFeedbackListener> createState() => _XpFeedbackListenerState();
}

class _XpFeedbackListenerState extends State<XpFeedbackListener> {
  int _seen = 0;

  @override
  void initState() {
    super.initState();
    widget.feedback.addListener(_show);
    WidgetsBinding.instance.addPostFrameCallback((_) => _show());
  }

  @override
  void didUpdateWidget(covariant XpFeedbackListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feedback == widget.feedback) return;
    oldWidget.feedback.removeListener(_show);
    _seen = 0;
    widget.feedback.addListener(_show);
    _show();
  }

  @override
  void dispose() {
    widget.feedback.removeListener(_show);
    super.dispose();
  }

  void _show() {
    if (!mounted) return;
    final feedback = widget.feedback;
    if (feedback.revision == _seen) return;
    _seen = feedback.revision;
    final gain = feedback.pending;
    if (gain == null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final l10n = context.l10n;
    // DP-086 (resolta): level-up wording approved on 2026-12-03.
    final level = gain.newLevel;
    final text = level == null
        ? l10n.xpGained(gain.points)
        : l10n.xpLevelUp(gain.points, level.fullLabel);
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
