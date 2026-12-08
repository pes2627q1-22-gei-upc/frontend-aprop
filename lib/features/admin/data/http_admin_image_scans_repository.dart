import '../../../core/network/api_client.dart';
import '../models/admin_event.dart';
import '../models/admin_image_scan.dart';
import '../models/admin_moderation_failure.dart';
import '../repositories/admin_image_scans_repository.dart';
import 'admin_event_json_mapper.dart';
import 'admin_moderation_api.dart';

class HttpAdminImageScansRepository implements AdminImageScansRepository {
  HttpAdminImageScansRepository({
    required ApiClient apiClient,
    required Future<String?> Function() idToken,
  }) : _api = AdminModerationApi(apiClient: apiClient, idToken: idToken);
  final AdminModerationApi _api;

  @override
  Future<AdminEvent> save(
    int eventId,
    String imageUrl,
    List<AdminImagePrediction> predictions, {
    bool Function()? isCurrent,
  }) {
    if (eventId <= 0 ||
        imageUrl.isEmpty ||
        !AdminImagePrediction.valid(predictions)) {
      return Future.error(AdminModerationFailure.invalidInput);
    }
    return _api.request((headers) async {
      final event = adminEventFromJson(
        await _api.client.postJson(
          'admin/events/$eventId/image-scan',
          headers: headers,
          body: {
            'image': imageUrl,
            'predictions': [
              for (final p in predictions)
                {'class-name': p.className, 'probability': p.probability},
            ],
          },
        ),
      );
      if (event.id != eventId ||
          event.image != imageUrl ||
          event.imageScanned != true ||
          event.imageWarning == null) {
        throw const FormatException('Image scan not confirmed');
      }
      return event;
    }, isCurrent: isCurrent);
  }
}
