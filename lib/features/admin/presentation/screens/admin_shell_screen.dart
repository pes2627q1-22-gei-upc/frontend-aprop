import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/widgets/aprop_logo.dart';
import '../../models/admin_moderator.dart';

enum AdminSection { alerts, backlog, users, reports }

/// Navigation for the admin application only; independent of MainShell.
class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({
    super.key,
    required this.moderator,
    required this.onSignOut,
    this.initialSection = AdminSection.alerts,
    this.onSectionChanged,
  });

  final AdminModerator moderator;
  final VoidCallback? onSignOut;
  final AdminSection initialSection;
  final ValueChanged<AdminSection>? onSectionChanged;

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  late AdminSection _section;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
  }

  String _label(AdminSection section) => switch (section) {
    AdminSection.alerts => context.l10n.adminAlerts,
    AdminSection.backlog => context.l10n.adminBacklog,
    AdminSection.users => context.l10n.adminUsers,
    AdminSection.reports => context.l10n.adminReports,
  };

  IconData _icon(AdminSection section) => switch (section) {
    AdminSection.alerts => Icons.flag_outlined,
    AdminSection.backlog => Icons.fact_check_outlined,
    AdminSection.users => Icons.people_outline,
    AdminSection.reports => Icons.report_outlined,
  };

  String get _description => switch (_section) {
    AdminSection.alerts => context.l10n.adminAlertsPending,
    AdminSection.backlog => context.l10n.adminBacklogPending,
    AdminSection.users => context.l10n.adminUsersPending,
    AdminSection.reports => context.l10n.adminReportsPending,
  };

  Widget _menu({required bool drawer}) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const APropLogo(height: 52, alignment: Alignment.centerLeft),
        const SizedBox(height: 20),
        Text(
          context.l10n.adminTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(widget.moderator.displayName),
        Text(
          '@${widget.moderator.username}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        for (final section in AdminSection.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              key: ValueKey('admin-nav-${section.name}'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              selected: section == _section,
              selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
              selectedColor: Theme.of(context).colorScheme.onPrimaryContainer,
              leading: Icon(_icon(section)),
              title: Text(_label(section)),
              minVerticalPadding: 16,
              onTap: () {
                setState(() => _section = section);
                widget.onSectionChanged?.call(section);
                if (drawer) Navigator.of(context).pop();
              },
            ),
          ),
        const Divider(),
        ListTile(
          key: const ValueKey('admin-sign-out'),
          minVerticalPadding: 16,
          leading: const Icon(Icons.logout),
          title: Text(context.l10n.authSignOutLink),
          onTap: widget.onSignOut,
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 1000;
      return Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.adminTitle),
          toolbarHeight: MediaQuery.textScalerOf(context)
              .scale(56)
              .clamp(56, 120),
        ),
        drawer: wide ? null : Drawer(child: _menu(drawer: true)),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide) ...[
              SizedBox(width: 300, child: _menu(drawer: false)),
              const VerticalDivider(width: 1),
            ],
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey('admin-section-${_section.name}'),
                padding: EdgeInsets.all(wide ? 40 : 24),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            _label(_section),
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(_icon(_section), size: 32),
                                const SizedBox(height: 16),
                                Text(
                                  context.l10n.adminSectionPending,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 12),
                                // TODO(DP-097): destination content belongs to
                                // #329/#331, #337, #340 and #324, not #334.
                                Text(_description),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
