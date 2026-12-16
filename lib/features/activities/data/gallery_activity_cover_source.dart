import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/activity_cover_photo.dart';
import '../repositories/activity_cover_source.dart';

/// Galeria del mòbil (`image_picker`, el mateix paquet que la foto de perfil)
/// i plantilles de l'app.
class GalleryActivityCoverSource implements ActivityCoverSource {
  GalleryActivityCoverSource({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<ActivityCoverPhoto?> pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    if (await file.length() > ActivityCoverPhoto.maxBytes) {
      throw const ActivityCoverException(ActivityCoverProblem.tooBig);
    }
    return ActivityCoverPhoto(
      bytes: await file.readAsBytes(),
      filename: file.name,
    );
  }

  @override
  Future<ActivityCoverPhoto> loadTemplate(String asset) async {
    final data = await rootBundle.load(asset);
    return ActivityCoverPhoto(
      bytes: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      filename: asset.split('/').last,
    );
  }
}
