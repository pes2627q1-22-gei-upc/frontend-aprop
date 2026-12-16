import 'dart:convert';
import 'dart:typed_data';

import 'package:aprop/features/activities/data/gallery_activity_cover_source.dart';
import 'package:aprop/features/activities/models/activity_cover_photo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Sense triar cap foto no canvia res', () async {
    final source = GalleryActivityCoverSource(picker: _FakePicker(null));

    expect(await source.pickFromGallery(), isNull);
  });

  test('La foto triada es fa servir amb el seu nom', () async {
    final source = GalleryActivityCoverSource(
      picker: _FakePicker(
        XFile.fromData(_tinyPng, name: 'platja.png', path: 'platja.png'),
      ),
    );

    final photo = await source.pickFromGallery();

    expect(photo!.filename, 'platja.png');
    expect(photo.bytes, _tinyPng);
  });

  test('Una foto de més de 5 MB no es carrega', () async {
    final source = GalleryActivityCoverSource(
      picker: _FakePicker(
        XFile.fromData(
          Uint8List(ActivityCoverPhoto.maxBytes + 1),
          name: 'gran.jpg',
          path: 'gran.jpg',
        ),
      ),
    );

    await expectLater(
      source.pickFromGallery(),
      throwsA(
        isA<ActivityCoverException>().having(
          (error) => error.problem,
          'problem',
          ActivityCoverProblem.tooBig,
        ),
      ),
    );
  });

  test('Les plantilles es carreguen de l’app', () async {
    final source = GalleryActivityCoverSource(picker: _FakePicker(null));

    final photo = await source.loadTemplate('assets/images/jazz_al_parc.jpg');

    expect(photo.filename, 'jazz_al_parc.jpg');
    expect(photo.bytes, isNotEmpty);
  });
}

final _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

class _FakePicker extends Fake implements ImagePicker {
  _FakePicker(this.file);

  final XFile? file;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #pickImage
      ? Future<XFile?>.value(file)
      : super.noSuchMethod(invocation);
}
