import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/profile_avatar.dart';
import '../repositories/profile_image_picker.dart';

class GalleryProfileImagePicker implements ProfileImagePicker {
  GalleryProfileImagePicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  static const double maxDimension = 1024;
  static const int imageQuality = 85;

  final ImagePicker _picker;

  @override
  Future<ProfileAvatar?> pickAvatar() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxDimension,
      maxHeight: maxDimension,
      imageQuality: imageQuality,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    if (await file.length() > ProfileAvatar.maxBytes) {
      throw const AvatarSelectionException(AvatarProblem.tooBig);
    }
    final bytes = await file.readAsBytes();
    return ProfileAvatar(
      bytes: bytes,
      filename: _normalizeFilename(file.name, bytes),
    );
  }

  @override
  Future<bool> hadInterruptedSelection() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    final recovered = await _picker.retrieveLostData();
    // A restarted process may have a different account. Never upload recovered
    // bytes automatically; invite the user to choose the image again.
    return !recovered.isEmpty;
  }

  // Android's image_picker ImageResizer compresses HEIC/HEIF/WebP bitmaps to
  // JPEG or PNG while keeping the original filename extension (`scaled_*.heic`).
  // Align the extension with the encoded bytes so validation and MIME detection
  // match the actual payload.
  static String _normalizeFilename(String name, List<int> bytes) {
    if (name.isEmpty || name.contains('/') || name.contains('\\')) {
      return name;
    }
    final detected = _detectImageExtension(bytes);
    if (detected == null || _matchesExtension(name, detected)) {
      return name;
    }
    final dot = name.lastIndexOf('.');
    if (dot == 0) return 'avatar$detected';
    final base = dot > 0 ? name.substring(0, dot) : name;
    return '$base$detected';
  }

  static String? _detectImageExtension(List<int> bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return '.jpg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return '.png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return '.webp';
    }
    return null;
  }

  static bool _matchesExtension(String name, String detected) {
    final lower = name.toLowerCase();
    if (detected == '.jpg') {
      return lower.endsWith('.jpg') || lower.endsWith('.jpeg');
    }
    return lower.endsWith(detected);
  }
}
