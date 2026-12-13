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
    bool startsWith(List<int> magic) =>
        bytes.length >= magic.length &&
        Iterable<int>.generate(magic.length)
            .every((i) => magic[i] < 0 || bytes[i] == magic[i]);
    // -1 is a wildcard (the RIFF size field).
    if (startsWith(const [0xFF, 0xD8, 0xFF])) return '.jpg';
    if (startsWith(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
      return '.png';
    }
    if (startsWith(const [
      0x52, 0x49, 0x46, 0x46, -1, -1, -1, -1, 0x57, 0x45, 0x42, 0x50, //
    ])) {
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
