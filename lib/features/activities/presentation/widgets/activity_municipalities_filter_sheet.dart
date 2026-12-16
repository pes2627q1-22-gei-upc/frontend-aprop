import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/activity_filters.dart';
import 'activity_filter_sheet.dart';

/// Panell per triar municipis. Les opcions són les de la zona carregada del
/// mapa, amb les que tenen més activitats primer. Se'n mostren
/// [ActivityMunicipalitiesFilterSheet.initialVisible] i la resta, amb
/// «Mostra'n més» o amb el camp de cerca de dalt.
// TODO(DP-104): sense mockup ni filtre al backend; la llista surt de la zona.
class ActivityMunicipalitiesFilterSheet extends StatefulWidget {
  const ActivityMunicipalitiesFilterSheet({
    super.key,
    required this.initialMunicipalities,
    required this.municipalities,
  });

  final Set<String> initialMunicipalities;

  /// Sense repetits i amb més activitats primer (vegeu
  /// [activityMunicipalityOptions]).
  final List<ActivityMunicipalityOption> municipalities;

  /// Quants se'n mostren abans de «Mostra'n més».
  static const initialVisible = 8;

  @override
  State<ActivityMunicipalitiesFilterSheet> createState() =>
      _ActivityMunicipalitiesFilterSheetState();
}

class _ActivityMunicipalitiesFilterSheetState
    extends State<ActivityMunicipalitiesFilterSheet> {
  late final Set<String> _selectedKeys = {
    for (final name in widget.initialMunicipalities)
      activityMunicipalityKey(name),
  };
  final _search = TextEditingController();
  bool _showAll = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggle(String key, bool selected) => setState(() {
    if (selected) {
      _selectedKeys.add(key);
    } else {
      _selectedKeys.remove(key);
    }
  });

  Set<String> get _selectedNames => Set.unmodifiable(
    widget.municipalities
        .map((option) => option.name)
        .where((name) => _selectedKeys.contains(activityMunicipalityKey(name))),
  );

  /// Amb cerca, tots els que hi coincideixen. Sense, els primers i els triats.
  List<ActivityMunicipalityOption> _visible(String query) {
    final all = widget.municipalities;
    if (query.isNotEmpty) {
      return [
        for (final option in all)
          if (activityMunicipalityKey(option.name).contains(query)) option,
      ];
    }
    if (_showAll) return all;
    return [
      for (final (index, option) in all.indexed)
        if (index < ActivityMunicipalitiesFilterSheet.initialVisible ||
            _selectedKeys.contains(activityMunicipalityKey(option.name)))
          option,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final query = activityMunicipalityKey(_search.text);
    final visible = _visible(query);
    final hidden = query.isEmpty
        ? widget.municipalities.length - visible.length
        : 0;
    return ActivityFilterSheet(
      title: l10n.actMunicipalitiesTitle,
      subtitle: l10n.actMunicipalitiesSubtitle,
      summary: Text(switch (_selectedKeys.length) {
        0 => l10n.municipalitiesAll,
        final count => l10n.municipalitiesSelected(count),
      }),
      onClear: () => setState(_selectedKeys.clear),
      onApply: () {
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop(_selectedNames);
        }
      },
      content: Column(
        children: [
          if (widget.municipalities.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(l10n.actMunicipalitiesEmpty),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                key: const ValueKey('activity-filter-municipality-search'),
                controller: _search,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: l10n.actMunicipalitiesSearch,
                ),
              ),
            ),
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(l10n.actMunicipalitiesNoMatch),
                ),
              ),
          ],
          for (final option in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Builder(
                  builder: (context) {
                    final key = activityMunicipalityKey(option.name);
                    final selected = _selectedKeys.contains(key);
                    return CheckboxListTile(
                      key: ValueKey(
                        'activity-filter-municipality-${option.name}',
                      ),
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      checkboxShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      title: Text(
                        option.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        l10n.actMunicipalityActivityCount(option.count),
                      ),
                      selected: selected,
                      selectedTileColor: theme.colorScheme.primary.withValues(
                        alpha: .06,
                      ),
                      activeColor: theme.colorScheme.primary,
                      checkColor: theme.colorScheme.onPrimary,
                      value: selected,
                      onChanged: (value) => _toggle(key, value == true),
                    );
                  },
                ),
              ),
            ),
          if (hidden > 0)
            TextButton(
              key: const ValueKey('activity-filter-municipality-more'),
              onPressed: () => setState(() => _showAll = true),
              child: Text(l10n.actMunicipalitiesShowMore(hidden)),
            ),
        ],
      ),
    );
  }
}
