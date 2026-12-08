import 'dart:convert';
import 'dart:js_interop';

import '../models/admin_image_scan.dart';
import '../repositories/admin_image_analyzer.dart';

@JS('apropImageScanner')
external JSObject? get _scanner;
@JS('apropImageScanner.startScan')
external _Handle _start(JSString imageUrl);

extension type _Handle(JSObject _) implements JSObject {
  external JSPromise<JSString> get result;
  external void cancel();
}

AdminImageAnalyzer createAnalyzer() => _WebAnalyzer();

class _WebAnalyzer implements AdminImageAnalyzer {
  @override
  AdminImageAnalysis start(String imageUrl) {
    if (_scanner == null) throw AdminImageAnalysisFailure.unsupported;
    return _Analysis(_start(imageUrl.toJS));
  }
}

class _Analysis implements AdminImageAnalysis {
  _Analysis(this._handle) {
    result = _read();
  }
  final _Handle _handle;
  @override
  late final Future<List<AdminImagePrediction>> result;
  @override
  void cancel() => _handle.cancel();
  Future<List<AdminImagePrediction>> _read() async {
    try {
      final raw = jsonDecode((await _handle.result.toDart).toDart);
      if (raw is! Map<String, dynamic>) throw const FormatException();
      if (raw['ok'] != true) {
        throw switch (raw['error']) {
          'image_unavailable' => AdminImageAnalysisFailure.imageUnavailable,
          'model_unavailable' => AdminImageAnalysisFailure.modelUnavailable,
          'timeout' => AdminImageAnalysisFailure.timeout,
          'cancelled' => AdminImageAnalysisFailure.cancelled,
          _ => AdminImageAnalysisFailure.invalidResult,
        };
      }
      final list = raw['predictions'] as List<dynamic>;
      final values = list
          .map(
            (p) => AdminImagePrediction(
              p['className'] as String,
              (p['probability'] as num).toDouble(),
            ),
          )
          .toList();
      if (!AdminImagePrediction.valid(values)) throw const FormatException();
      return List.unmodifiable(values);
    } on AdminImageAnalysisFailure {
      rethrow;
    } catch (_) {
      throw AdminImageAnalysisFailure.invalidResult;
    }
  }
}
