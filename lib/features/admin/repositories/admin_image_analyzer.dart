import '../models/admin_image_scan.dart';

abstract interface class AdminImageAnalysis {
  Future<List<AdminImagePrediction>> get result;
  void cancel();
}

/// The implementation must not transmit images to an inference service.
abstract interface class AdminImageAnalyzer {
  AdminImageAnalysis start(String imageUrl);
}
