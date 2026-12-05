import '../models/activity_cover_photo.dart';

/// D'on surten les portades que es pugen (#321).
abstract interface class ActivityCoverSource {
  /// Obre la galeria. Nul vol dir que la persona no n'ha triat cap. Llança
  /// [ActivityCoverException] si la foto no es pot fer servir.
  Future<ActivityCoverPhoto?> pickFromGallery();

  /// La foto d'una plantilla de l'app, per pujar-la com a portada.
  Future<ActivityCoverPhoto> loadTemplate(String asset);
}
