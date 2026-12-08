// Standalone browser integration fixture, never imported by the application.
import 'dart:convert';
import 'dart:js_interop';

import 'package:aprop/features/admin/data/admin_image_analyzer.dart';

@JS('location.origin')
external JSString get _origin;
@JS('apropInteropSmoke')
external set _result(JSString value);

Future<void> main() async {
  try {
    final analyzer = createAdminImageAnalyzer();
    final predictions = await analyzer
        .start('${_origin.toDart}/neutral.png')
        .result;
    _result = jsonEncode({
      'ok': true,
      'classes': predictions.map((p) => p.className).toList(),
    }).toJS;
  } catch (_) {
    _result = jsonEncode({'ok': false}).toJS;
  }
}
