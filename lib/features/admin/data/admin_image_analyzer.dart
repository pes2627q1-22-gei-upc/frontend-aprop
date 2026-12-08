import '../repositories/admin_image_analyzer.dart';
import 'admin_image_analyzer_stub.dart'
    if (dart.library.js_interop) 'admin_image_analyzer_web.dart'
    as platform;

AdminImageAnalyzer createAdminImageAnalyzer() => platform.createAnalyzer();
