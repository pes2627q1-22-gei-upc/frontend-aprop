import '../models/admin_image_scan.dart';
import '../repositories/admin_image_analyzer.dart';

AdminImageAnalyzer createAnalyzer() => _UnsupportedAnalyzer();

class _UnsupportedAnalyzer implements AdminImageAnalyzer {
  @override
  AdminImageAnalysis start(String imageUrl) =>
      throw AdminImageAnalysisFailure.unsupported;
}
