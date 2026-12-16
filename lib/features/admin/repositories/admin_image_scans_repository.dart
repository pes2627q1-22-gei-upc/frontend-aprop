import '../models/admin_event.dart';
import '../models/admin_image_scan.dart';

abstract interface class AdminImageScansRepository {
  /// Returns only the server-confirmed result for this exact image version.
  Future<AdminEvent> save(
    int eventId,
    String imageUrl,
    List<AdminImagePrediction> predictions, {
    bool Function()? isCurrent,
  });
}
