/// Canonical NSFWJS output; probabilities are evidence, not a local verdict.
class AdminImagePrediction {
  const AdminImagePrediction(this.className, this.probability);
  final String className;
  final double probability;
  static const classes = {'Drawing', 'Hentai', 'Neutral', 'Porn', 'Sexy'};

  static bool valid(List<AdminImagePrediction> values) =>
      values.length == classes.length &&
      values.map((p) => p.className).toSet().containsAll(classes) &&
      values.every(
        (p) =>
            p.probability.isFinite && p.probability >= 0 && p.probability <= 1,
      );
}

enum AdminImageAnalysisFailure implements Exception {
  unsupported,
  imageUnavailable,
  modelUnavailable,
  timeout,
  cancelled,
  invalidResult,
}
