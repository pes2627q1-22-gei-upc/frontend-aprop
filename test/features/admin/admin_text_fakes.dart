import 'package:aprop/features/admin/data/admin_event_json_mapper.dart';
import 'package:aprop/features/admin/models/admin_event.dart';

import 'admin_event_fakes.dart';

Map<String, Object?> textEventJson({
  int id = 42,
  bool? warning = true,
  bool checked = true,
  String? reason = 'Motiu de prova: contingut que requereix revisió.',
  double? score = 0.8,
}) => {
  ...adminEventJson(id: id),
  if (warning == null) 'text-warning': null else 'text-warning': warning,
  'text-warning-reason': reason,
  'text-risk-score': score,
  'text-checked-at': checked ? '2026-12-08T10:00:00Z' : null,
};
AdminEvent textEvent({
  int id = 42,
  bool warning = true,
  bool checked = true,
  String? reason = 'Motiu de prova: contingut que requereix revisió.',
  double? score = 0.8,
}) => adminEventFromJson(
  textEventJson(
    id: id,
    warning: warning,
    checked: checked,
    reason: reason,
    score: score,
  ),
);
