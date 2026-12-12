import 'dart:convert';

import 'package:aprop/features/profile/data/gallery_profile_image_picker.dart';
import 'package:aprop/features/profile/models/profile_avatar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  test('Requests resized and compressed image from gallery', () async {
    final fakePicker = _FakeImagePicker(
      file: XFile.fromData(_tinyJpeg, name: 'avatar.jpg', path: 'avatar.jpg'),
    );
    final picker = GalleryProfileImagePicker(picker: fakePicker);

    final avatar = await picker.pickAvatar();

    expect(fakePicker.lastSource, ImageSource.gallery);
    expect(fakePicker.lastMaxWidth, GalleryProfileImagePicker.maxDimension);
    expect(fakePicker.lastMaxHeight, GalleryProfileImagePicker.maxDimension);
    expect(fakePicker.lastImageQuality, GalleryProfileImagePicker.imageQuality);
    expect(fakePicker.lastRequestFullMetadata, isFalse);
    expect(avatar, isNotNull);
    expect(avatar!.filename, 'avatar.jpg');
    expect(avatar.bytes, _tinyJpeg);
  });

  test('Cancelling gallery selection returns null', () async {
    final picker = GalleryProfileImagePicker(picker: _FakeImagePicker());

    expect(await picker.pickAvatar(), isNull);
  });

  test(
    'Normalizes .heic/.heif filename to .jpg when resized bytes are JPEG',
    () async {
      for (final rawName in const [
        'scaled_IMG_0001.heic',
        'scaled_IMG_0002.HEIF',
        'scaled_1000012345',
        '.heic',
      ]) {
        final picker = GalleryProfileImagePicker(
          picker: _FakeImagePicker(
            file: XFile.fromData(_tinyJpeg, name: rawName, path: rawName),
          ),
        );

        final avatar = await picker.pickAvatar();

        expect(avatar, isNotNull);
        expect(avatar!.filename, endsWith('.jpg'));
        expect(avatar.bytes, _tinyJpeg);
      }
    },
  );

  test(
    'Normalizes .heic filename to .png when resized bytes are PNG',
    () async {
      final picker = GalleryProfileImagePicker(
        picker: _FakeImagePicker(
          file: XFile.fromData(
            _tinyPng,
            name: 'scaled_photo.heic',
            path: 'scaled_photo.heic',
          ),
        ),
      );

      final avatar = await picker.pickAvatar();

      expect(avatar, isNotNull);
      expect(avatar!.filename, 'scaled_photo.png');
      expect(avatar.bytes, _tinyPng);
    },
  );

  test(
    'Preserves valid matching extensions including .jpeg and .webp',
    () async {
      final jpegPicker = GalleryProfileImagePicker(
        picker: _FakeImagePicker(
          file: XFile.fromData(
            _tinyJpeg,
            name: 'portrait.JPEG',
            path: 'portrait.JPEG',
          ),
        ),
      );
      final webpPicker = GalleryProfileImagePicker(
        picker: _FakeImagePicker(
          file: XFile.fromData(
            _tinyWebp,
            name: 'portrait.webp',
            path: 'portrait.webp',
          ),
        ),
      );

      expect((await jpegPicker.pickAvatar())!.filename, 'portrait.JPEG');
      expect((await webpPicker.pickAvatar())!.filename, 'portrait.webp');
    },
  );

  test('Aligns mismatched .webp extension when re-encoded to JPEG', () async {
    final picker = GalleryProfileImagePicker(
      picker: _FakeImagePicker(
        file: XFile.fromData(
          _tinyJpeg,
          name: 'scaled_photo.webp',
          path: 'scaled_photo.webp',
        ),
      ),
    );

    final avatar = await picker.pickAvatar();

    expect(avatar, isNotNull);
    expect(avatar!.filename, 'scaled_photo.jpg');
  });

  test('Rejects unconverted HEIC bytes with wrongFormat', () async {
    final picker = GalleryProfileImagePicker(
      picker: _FakeImagePicker(
        file: XFile.fromData(
          _rawHeicHeader,
          name: 'IMG_0001.heic',
          path: 'IMG_0001.heic',
        ),
      ),
    );

    await expectLater(
      picker.pickAvatar(),
      throwsA(
        isA<AvatarSelectionException>().having(
          (error) => error.problem,
          'problem',
          AvatarProblem.wrongFormat,
        ),
      ),
    );
  });

  test('Rejects files larger than 5 MB with tooBig', () async {
    final picker = GalleryProfileImagePicker(
      picker: _FakeImagePicker(
        file: XFile.fromData(
          Uint8List(ProfileAvatar.maxBytes + 1),
          name: 'huge.jpg',
          path: 'huge.jpg',
        ),
      ),
    );

    await expectLater(
      picker.pickAvatar(),
      throwsA(
        isA<AvatarSelectionException>().having(
          (error) => error.problem,
          'problem',
          AvatarProblem.tooBig,
        ),
      ),
    );
  });

  test(
    'Rejects empty or path-containing filenames as unreadableName',
    () async {
      for (final badName in const [
        '',
        'nested/avatar.jpg',
        r'nested\avatar.jpg',
      ]) {
        final picker = GalleryProfileImagePicker(
          picker: _FakeImagePicker(
            file: _FakeXFile(name: badName, bytes: _tinyJpeg),
          ),
        );

        await expectLater(
          picker.pickAvatar(),
          throwsA(
            isA<AvatarSelectionException>().having(
              (error) => error.problem,
              'problem',
              AvatarProblem.unreadableName,
            ),
          ),
        );
      }
    },
  );

  test(
    'Reports interrupted selection only on Android with lost data',
    () async {
      final withLostData = GalleryProfileImagePicker(
        picker: _FakeImagePicker(
          lostData: LostDataResponse(
            file: XFile.fromData(_tinyJpeg, name: 'old.jpg', path: 'old.jpg'),
          ),
        ),
      );
      final withoutLostData = GalleryProfileImagePicker(
        picker: _FakeImagePicker(lostData: LostDataResponse.empty()),
      );

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        expect(await withLostData.hadInterruptedSelection(), isTrue);
        expect(await withoutLostData.hadInterruptedSelection(), isFalse);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        expect(await withLostData.hadInterruptedSelection(), isFalse);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}

final _tinyJpeg = Uint8List.fromList(const [
  0xFF,
  0xD8,
  0xFF,
  0xE0,
  0x00,
  0x10,
]);

final _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

final _tinyWebp = Uint8List.fromList(const [
  0x52, 0x49, 0x46, 0x46, // RIFF
  0x04, 0x00, 0x00, 0x00,
  0x57, 0x45, 0x42, 0x50, // WEBP
]);

final _rawHeicHeader = Uint8List.fromList(const [
  0x00, 0x00, 0x00, 0x18,
  0x66, 0x74, 0x79, 0x70, // ftyp
  0x68, 0x65, 0x69, 0x63, // heic
]);

class _FakeImagePicker extends Fake implements ImagePicker {
  _FakeImagePicker({this.file, LostDataResponse? lostData})
    : _lostData = lostData ?? LostDataResponse.empty();

  final XFile? file;
  final LostDataResponse _lostData;

  ImageSource? lastSource;
  double? lastMaxWidth;
  double? lastMaxHeight;
  int? lastImageQuality;
  bool? lastRequestFullMetadata;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    lastSource = source;
    lastMaxWidth = maxWidth;
    lastMaxHeight = maxHeight;
    lastImageQuality = imageQuality;
    lastRequestFullMetadata = requestFullMetadata;
    return file;
  }

  @override
  Future<LostDataResponse> retrieveLostData() async => _lostData;
}

class _FakeXFile extends Fake implements XFile {
  _FakeXFile({required this.name, required this.bytes});

  @override
  final String name;

  final Uint8List bytes;

  @override
  Future<int> length() async => bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => bytes;
}
