/// Foto de portada que es puja al servidor (#321): una de la galeria o una de
/// les plantilles.
class ActivityCoverPhoto {
  ActivityCoverPhoto({required Iterable<int> bytes, required this.filename})
    : bytes = List.unmodifiable(bytes) {
    if (this.bytes.isEmpty || this.bytes.length > maxBytes) {
      throw const ActivityCoverException(ActivityCoverProblem.tooBig);
    }
    if (!RegExp(
      r'\.(jpe?g|png|webp)$',
      caseSensitive: false,
    ).hasMatch(filename)) {
      throw const ActivityCoverException(ActivityCoverProblem.wrongFormat);
    }
  }

  /// El mateix límit que el backend (`maxImageBytes`, 5 MB).
  static const maxBytes = 5 * 1024 * 1024;

  final List<int> bytes;
  final String filename;
}

enum ActivityCoverProblem { tooBig, wrongFormat }

/// Per què no es pot fer servir la foto triada.
class ActivityCoverException implements Exception {
  const ActivityCoverException(this.problem);

  final ActivityCoverProblem problem;
}
