/// Adapter boundary around the device speech-to-text service.
enum SpeechRecognitionFailure {
  permissionDenied,
  permanentlyDenied,
  noMatch,
  speechTimeout,
  unavailable,
}

abstract interface class SpeechRecognizer {
  Future<bool> get hasPermission;

  Future<bool> initialize({
    required void Function(String status) onStatus,
    required void Function(SpeechRecognitionFailure error) onError,
  });

  Future<List<String>> availableLocales();

  Future<void> listen({
    String? localeId,
    required void Function(String text) onResult,
  });

  Future<void> stop();

  Future<void> cancel();
}
