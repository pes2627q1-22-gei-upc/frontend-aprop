import '../../repositories/admin_reports_repository.dart';
import 'admin_reports_screen.dart';
import 'admin_alerts_screen.dart';
import '../../repositories/admin_image_analyzer.dart';
import '../../repositories/admin_image_scans_repository.dart';

import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/widgets/aprop_logo.dart';
import '../../models/admin_moderator.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_events_repository.dart';
import '../../repositories/admin_users_repository.dart';
import 'admin_backlog_screen.dart';
import 'admin_users_screen.dart';

enum AdminSection { alerts, backlog, users, reports }

/// Navigation for the admin application only; independent of MainShell.
class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({
    super.key,
    required this.moderator,
    required this.onSignOut,
    this.initialSection = AdminSection.alerts,
    this.onSectionChanged,
    this.eventsRepository,
    this.usersRepository,
    this.reportsRepository,
    this.imageAnalyzer,
    this.imageScansRepository,
    this.onAccessRejected,
    this.isSessionCurrent,
  });

  final AdminModerator moderator;
  final VoidCallback? onSignOut;
  final AdminSection initialSection;
  final ValueChanged<AdminSection>? onSectionChanged;
  final AdminEventsRepository? eventsRepository;
  final AdminUsersRepository? usersRepository;
  final AdminReportsRepository? reportsRepository;
  final AdminImageAnalyzer? imageAnalyzer;
  final AdminImageScansRepository? imageScansRepository;
  final ValueChanged<AdminModerationFailure>? onAccessRejected;
  final bool Function()? isSessionCurrent;

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  late AdminSection _section;
  bool _backlogVisited = false;
  bool _usersVisited = false;
  bool _alertsVisited = false;
  bool _reportsVisited = false;
  int _reportsRevision = 0;
  int _usersRevision = 0;
  int _alertsRevision = 0;
  int _backlogRevision = 0;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
    _alertsVisited = _section == AdminSection.alerts;
    _reportsVisited = _section == AdminSection.reports;
    _backlogVisited = _section == AdminSection.backlog;
    _usersVisited = _section == AdminSection.users;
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
                setState(() {
                  _section = section;
                  if (section == AdminSection.backlog) _backlogVisited = true;
                  if (section == AdminSection.users) _usersVisited = true;
                  if (section == AdminSection.alerts) _alertsVisited = true;
                  if (section == AdminSection.reports) _reportsVisited = true;
                });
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
              child: IndexedStack(
                index:
                    _section == AdminSection.backlog &&
                        widget.eventsRepository != null
                    ? 1
                    : _section == AdminSection.users &&
                          widget.usersRepository != null
                    ? 2
                    : _section == AdminSection.alerts &&
                          widget.imageScansRepository != null &&
                          widget.imageAnalyzer != null &&
                          widget.eventsRepository != null
                    ? 3
                    : _section == AdminSection.reports &&
                          widget.reportsRepository != null
                    ? 4
                    : 0,
                children: [
                  SingleChildScrollView(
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
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineLarge,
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
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                    const SizedBox(height: 12),
                                    // A missing injected service stays unavailable;
                                    // privileged data is never simulated.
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
                  if (_backlogVisited && widget.eventsRepository != null)
                    AdminBacklogScreen(
                      key: ValueKey((
                        widget.moderator.id,
                        widget.eventsRepository,
                      )),
                      refreshVersion: _backlogRevision,
                      onModerationChanged: () => setState(() {
                        _reportsRevision++;
                        _usersRevision++;
                        _alertsRevision++;
                      }),
                      repository: widget.eventsRepository!,
                      moderatorId: widget.moderator.id,
                      isActive: _section == AdminSection.backlog,
                      isSessionCurrent: widget.isSessionCurrent,
                      onAccessRejected: widget.onAccessRejected ?? (_) {},
                    )
                  else
                    const SizedBox.shrink(),
                  if (_usersVisited && widget.usersRepository != null)
                    AdminUsersScreen(
                      key: ValueKey((
                        widget.moderator.id,
                        widget.usersRepository,
                      )),
                      repository: widget.usersRepository!,
                      refreshVersion: _usersRevision,
                      eventsRepository: widget.eventsRepository,
                      moderatorId: widget.moderator.id,
                      isActive: _section == AdminSection.users,
                      isSessionCurrent: widget.isSessionCurrent,
                      onAccessRejected: widget.onAccessRejected ?? (_) {},
                      onModerationChanged: () => setState(() {
                        _backlogRevision++;
                        _alertsRevision++;
                        _reportsRevision++;
                      }),
                    )
                  else
                    const SizedBox.shrink(),
                  if (_alertsVisited &&
                      widget.eventsRepository != null &&
                      widget.imageScansRepository != null &&
                      widget.imageAnalyzer != null)
                    AdminAlertsScreen(
                      repository: widget.eventsRepository!,
                      scans: widget.imageScansRepository!,
                      analyzer: widget.imageAnalyzer!,
                      moderatorId: widget.moderator.id,
                      isActive: _section == AdminSection.alerts,
                      refreshVersion: _alertsRevision,
                      isSessionCurrent: widget.isSessionCurrent,
                      onAccessRejected: widget.onAccessRejected ?? (_) {},
                      onChanged: () => setState(() {
                        _backlogRevision++;
                        _reportsRevision++;
                        _usersRevision++;
                      }),
                    )
                  else
                    const SizedBox.shrink(),
                  if (_reportsVisited && widget.reportsRepository != null)
                    AdminReportsScreen(
                      key: ValueKey((
                        widget.moderator.id,
                        widget.reportsRepository,
                      )),
                      repository: widget.reportsRepository!,
                      moderatorId: widget.moderator.id,
                      eventsRepository: widget.eventsRepository,
                      usersRepository: widget.usersRepository,
                      isActive: _section == AdminSection.reports,
                      refreshVersion: _reportsRevision,
                      isSessionCurrent: widget.isSessionCurrent,
                      onAccessRejected: widget.onAccessRejected ?? (_) {},
                      onModerationChanged: () => setState(() {
                        _backlogRevision++;
                        _alertsRevision++;
                        _usersRevision++;
                      }),
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
