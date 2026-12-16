import '../widgets/admin_text_moderation_notice.dart';

import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../models/admin_event.dart';
import '../../models/admin_image_scan.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_events_repository.dart';
import '../../repositories/admin_image_analyzer.dart';
import '../../repositories/admin_image_scans_repository.dart';
import '../view_models/admin_backlog_view_model.dart';
import '../view_models/admin_image_scan_view_model.dart';
import '../widgets/admin_event_presentation.dart';
import 'admin_event_details_screen.dart';

class AdminAlertsScreen extends StatefulWidget {
  const AdminAlertsScreen({
    super.key,
    required this.repository,
    required this.scans,
    required this.analyzer,
    required this.moderatorId,
    required this.onAccessRejected,
    required this.onChanged,
    this.isSessionCurrent,
    this.isActive = true,
    this.refreshVersion = 0,
  });
  final AdminEventsRepository repository;
  final AdminImageScansRepository scans;
  final AdminImageAnalyzer analyzer;
  final String moderatorId;
  final ValueChanged<AdminModerationFailure> onAccessRejected;
  final VoidCallback onChanged;
  final bool Function()? isSessionCurrent;
  final bool isActive;
  final int refreshVersion;
  @override
  State<AdminAlertsScreen> createState() => _AdminAlertsScreenState();
}

class _AdminAlertsScreenState extends State<AdminAlertsScreen> {
  late final AdminBacklogViewModel _list;
  late final AdminImageScanViewModel _scan;
  final _navigator = GlobalKey<NavigatorState>();
  bool _pending = false;
  bool _accessReported = false;
  @override
  void initState() {
    super.initState();
    _list = AdminBacklogViewModel(
      repository: widget.repository,
      isSessionCurrent: widget.isSessionCurrent,
    );
    _scan = AdminImageScanViewModel(
      analyzer: widget.analyzer,
      repository: widget.scans,
      moderatorId: widget.moderatorId,
      isSessionCurrent: widget.isSessionCurrent,
    );
    _list.addListener(_checkAccess);
    _scan.addListener(_checkAccess);
    _apply();
  }

  void _apply() => _list.apply(
    AdminEventFilter(
      alerts: _pending ? AdminAlertFilter.all : AdminAlertFilter.flagged,
      imageScanned: _pending ? false : null,
    ),
  );
  void _checkAccess() {
    // An earlier page error must never mask rejection of a later write.
    final failure = _scan.failure?.rejectsAccess == true
        ? _scan.failure
        : _list.failure;
    if (failure?.rejectsAccess != true || _accessReported) return;
    _accessReported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onAccessRejected(failure!);
    });
  }

  @override
  void didUpdateWidget(covariant AdminAlertsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshVersion != oldWidget.refreshVersion ||
        (!oldWidget.isActive && widget.isActive)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _navigator.currentState?.popUntil((route) => route.isFirst);
        _scan.cancel();
        _list.refresh();
      });
    }
  }

  @override
  void dispose() {
    _list.removeListener(_checkAccess);
    _scan.removeListener(_checkAccess);
    _scan.dispose();
    _list.dispose();
    super.dispose();
  }

  void _refresh() {
    _scan.resetAfterRefresh();
    _list.refresh();
  }

  void _changed() {
    _list.refresh();
    widget.onChanged();
  }

  Future<void> _analyze(AdminEvent event) async {
    if (await _scan.scan(event) && mounted) _changed();
  }

  void _open(AdminEvent event) {
    _navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => AdminEventDetailsScreen(
          repository: widget.repository,
          eventId: event.id,
          moderatorId: widget.moderatorId,
          isActive: () => widget.isActive,
          onChanged: _changed,
          onAccessRejected: widget.onAccessRejected,
          isSessionCurrent: widget.isSessionCurrent,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => NavigatorPopHandler(
    enabled: widget.isActive,
    onPopWithResult: (_) => _navigator.currentState?.maybePop(),
    child: Navigator(
      key: _navigator,
      onGenerateRoute: (_) => MaterialPageRoute<void>(builder: _content),
    ),
  );
  Widget _content(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_list, _scan]),
    builder: (context, _) {
      final l10n = context.l10n;
      return Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.adminPriorityAlerts,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ChoiceChip(
                        key: const ValueKey('admin-alerts-priority'),
                        label: Text(l10n.adminWithAlerts),
                        selected: !_pending,
                        onSelected: _scan.isBusy
                            ? null
                            : (_) {
                                setState(() => _pending = false);
                                _apply();
                              },
                      ),
                      ChoiceChip(
                        key: const ValueKey('admin-alerts-unscanned'),
                        label: Text(l10n.adminPendingImages),
                        selected: _pending,
                        onSelected: _scan.isBusy
                            ? null
                            : (_) {
                                setState(() => _pending = true);
                                _apply();
                              },
                      ),
                      OutlinedButton.icon(
                        onPressed: _scan.isBusy || _list.isLoading
                            ? null
                            : _refresh,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.adminRefresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _pending
                        ? l10n.adminPendingImagesHelp
                        : l10n.adminPriorityHelp,
                  ),
                  const SizedBox(height: 16),
                  if (_scan.analysisFailure case final failure?)
                    Text(
                      imageAnalysisMessage(l10n, failure),
                      key: const ValueKey('admin-image-analysis-error'),
                    ),
                  if (_scan.failure case final failure?) ...[
                    Text(
                      failure == AdminModerationFailure.conflict
                          ? l10n.adminImageScanConflict
                          : adminModerationMessage(l10n, failure),
                    ),
                    if (!failure.rejectsAccess) Text(l10n.adminImageSaveError),
                  ],
                  if (_scan.confirmed != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(l10n.adminImageScanSaved),
                    ),
                  if (_list.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else ...[
                    if (_list.failure case final failure?) ...[
                      Text(adminModerationMessage(l10n, failure)),
                      TextButton(
                        onPressed: _list.loadMore,
                        child: Text(l10n.retry),
                      ),
                    ],
                    if (_list.events.isEmpty && _list.failure == null)
                      Text(l10n.adminAlertsEmpty),
                    for (final event in _list.events)
                      Card(
                        key: ValueKey('admin-alert-${event.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                event.title,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              AdminEventBadges(event: event),
                              AdminTextModerationNotice(event: event),
                              Text(
                                '${event.creator.displayName} · @${event.creator.username}',
                              ),
                              const SizedBox(height: 12),
                              AdminEventImage(
                                url: event.image,
                                version: (
                                  event.imageScanned,
                                  event.imageWarning,
                                  event.imageScannedAt,
                                ),
                                height: 180,
                                concealed:
                                    event.imageScanned != true ||
                                    event.imageWarning != false,
                              ),
                              const SizedBox(height: 12),
                              if (event.imageScanned != true)
                                Text(l10n.adminImageNotScanned)
                              else
                                Text(
                                  event.imageWarning == true
                                      ? l10n.adminImageAlert
                                      : l10n.adminImageNoWarning,
                                ),
                              if (event.imageScannedAt case final date?)
                                Text(adminDate(l10n, date)),
                              const SizedBox(height: 12),
                              if (_scan.eventId == event.id) ...[
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    _scan.isSaving
                                        ? l10n.adminImageSaving
                                        : l10n.adminImageAnalyzing,
                                  ),
                                ),
                                const LinearProgressIndicator(),
                                if (!_scan.isSaving)
                                  TextButton(
                                    onPressed: _scan.cancel,
                                    child: Text(l10n.cancel),
                                  ),
                              ] else
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 8,
                                  children: [
                                    FilledButton.icon(
                                      key: ValueKey('admin-scan-${event.id}'),
                                      onPressed:
                                          _scan.isBusy ||
                                              _scan.needsRefresh ||
                                              event.isOwn(widget.moderatorId) ||
                                              event.isWithdrawn ||
                                              event.image.isEmpty
                                          ? null
                                          : () => _analyze(event),
                                      icon: const Icon(Icons.image_search),
                                      label: Text(
                                        event.imageScanned == true
                                            ? l10n.adminImageRescan
                                            : l10n.adminImageScan,
                                      ),
                                    ),
                                    OutlinedButton(
                                      onPressed: _scan.isBusy
                                          ? null
                                          : () => _open(event),
                                      child: Text(l10n.adminViewEvent),
                                    ),
                                  ],
                                ),
                              if (event.isOwn(widget.moderatorId))
                                Text(l10n.adminOwnEvent),
                            ],
                          ),
                        ),
                      ),
                    if (_list.isLoadingMore)
                      const Center(child: CircularProgressIndicator())
                    else if (_list.hasMore && _list.failure == null)
                      OutlinedButton(
                        onPressed: _scan.isBusy ? null : _list.loadMore,
                        child: Text(l10n.adminLoadMore),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

String imageAnalysisMessage(
  AppLocalizations l10n,
  AdminImageAnalysisFailure failure,
) => switch (failure) {
  AdminImageAnalysisFailure.unsupported => l10n.adminImageScanUnsupported,
  AdminImageAnalysisFailure.imageUnavailable => l10n.adminImageScanUnavailable,
  AdminImageAnalysisFailure.modelUnavailable => l10n.adminImageModelUnavailable,
  AdminImageAnalysisFailure.timeout => l10n.adminImageScanTimeout,
  AdminImageAnalysisFailure.cancelled => l10n.cancel,
  AdminImageAnalysisFailure.invalidResult => l10n.adminImageScanInvalid,
};
