import '../models/activity.dart';
import '../models/activity_cover_photo.dart';
import '../models/activity_filters.dart';
import '../models/activity_page.dart';
import '../models/new_activity.dart';
import 'activity_details_repository.dart';

abstract interface class ActivityRepository
    implements ActivityDetailsRepository {
  Future<List<Activity>> getActivities();

  /// Loads one zero-based page, preserving the source's order. Throws on a
  /// request or decoding failure; an empty result is a valid catalogue end.
  Future<ActivityPage> getActivitiesPage({
    int page = 0,
    int pageSize = 50,
    ActivityFilters? filters,
  });

  /// Available category labels from the same source as the catalogue.
  /// Throws on a loading/decoding failure; an empty list is valid.
  Future<List<String>> getFilterCategories();

  /// Returns null when the activity does not exist.
  @override
  Future<Activity?> getActivityById(String id);

  /// Publica una activitat no oficial i la retorna amb el seu ID. Llança una
  /// excepció si no s'ha pogut crear.
  Future<Activity> createActivity(NewActivity activity);

  /// Desa els canvis d'una activitat no oficial de qui l'ha creada i la
  /// retorna actualitzada. Llança una excepció si no s'ha pogut desar (per
  /// exemple, si qui ho demana no n'és qui l'ha creada).
  Future<Activity> updateActivity(String id, NewActivity activity);

  /// Cancel·la una activitat no oficial de qui l'ha creada abans que comenci
  /// (#46); el servidor avisa les persones apuntades. Si ja estava
  /// cancel·lada, acaba bé. Llança [ActivityCancelFailure] si el servidor la
  /// rebutja, o una altra excepció si no s'ha pogut fer.
  Future<void> cancelActivity(String id);

  /// Si [uploadCover] desa la portada al servidor (#321). Sense servidor, el
  /// formulari no ofereix pujar fotos.
  bool get canUploadCover;

  /// Desa la portada d'una activitat no oficial de qui l'ha creada
  /// (`POST /events/{id}/image`). Llança una excepció si no s'ha pogut pujar.
  Future<void> uploadCover(String id, ActivityCoverPhoto photo);
}

/// Per què no es pot cancel·lar una activitat.
enum ActivityCancelFailure implements Exception {
  /// Ja ha acabat.
  finished,

  /// Qui ho demana no l'ha creada (o és oficial).
  notAllowed,
}
