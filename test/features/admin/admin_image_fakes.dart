import 'dart:async';

import 'package:aprop/features/admin/data/admin_event_json_mapper.dart';
import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/models/admin_image_scan.dart';
import 'package:aprop/features/admin/repositories/admin_image_analyzer.dart';
import 'package:aprop/features/admin/repositories/admin_image_scans_repository.dart';

import 'admin_event_fakes.dart';

const scanPredictions = [
  AdminImagePrediction('Drawing', 0.01),
  AdminImagePrediction('Hentai', 0.01),
  AdminImagePrediction('Neutral', 0.92),
  AdminImagePrediction('Porn', 0.01),
  AdminImagePrediction('Sexy', 0.05),
];
Map<String, Object?> imageEventJson({
  int id = 42,
  bool? scanned = false,
  bool warning = false,
  String creator = creatorId,
  String image = 'https://images.example.test/cover.png',
}) => {
  ...adminEventJson(id: id, creator: creator),
  'images': image,
  'image-scanned': ?scanned,
  'image-warning': warning,
  'image-warning-label': scanned == true ? 'Sexy' : '',
  'image-risk-score': scanned == true ? (warning ? 0.85 : 0.05) : null,
  'image-scanned-at': scanned == true ? '2026-12-08T10:00:00Z' : null,
};
AdminEvent imageEvent({
  int id = 42,
  bool? scanned = false,
  bool warning = false,
  String creator = creatorId,
}) => adminEventFromJson(
  imageEventJson(id: id, scanned: scanned, warning: warning, creator: creator),
);

class FakeImageAnalysis implements AdminImageAnalysis {
  final completer = Completer<List<AdminImagePrediction>>();
  bool cancelled = false;
  @override
  Future<List<AdminImagePrediction>> get result => completer.future;
  @override
  void cancel() {
    cancelled = true;
  }
}

class FakeImageAnalyzer implements AdminImageAnalyzer {
  final tasks = <FakeImageAnalysis>[];
  Object? error;
  @override
  AdminImageAnalysis start(String url) {
    if (error != null) throw error!;
    final task = FakeImageAnalysis();
    tasks.add(task);
    return task;
  }
}

class FakeImageScans implements AdminImageScansRepository {
  int calls = 0;
  Future<AdminEvent> Function()? response;
  bool Function()? current;
  @override
  Future<AdminEvent> save(
    int id,
    String url,
    List<AdminImagePrediction> values, {
    bool Function()? isCurrent,
  }) async {
    calls++;
    current = isCurrent;
    return response == null ? imageEvent(scanned: true) : await response!();
  }
}
