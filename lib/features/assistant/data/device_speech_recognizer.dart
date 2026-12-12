import 'package:speech_to_text/speech_recognition_error.dart' as stt;
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../repositories/speech_recognizer.dart';

/// Device implementation. Platform permissions are requested by the plugin
/// when initializing; a false result means recognition is unavailable or
/// permission was denied.
class DeviceSpeechRecognizer implements SpeechRecognizer {
  DeviceSpeechRecognizer({stt.SpeechToText? speech})
    : _speech = speech ?? stt.SpeechToText();

  final stt.SpeechToText _speech;
  void Function(String status)? _onStatus;
  void Function(SpeechRecognitionFailure error)? _onError;

  @override
  Future<bool> get hasPermission => _speech.hasPermission;

  @override
  Future<bool> initialize({
    required void Function(String status) onStatus,
    required void Function(SpeechRecognitionFailure error) onError,
  }) async {
    _onStatus = onStatus;
    _onError = onError;
    // Android 12+ otherwise requests BLUETOOTH_CONNECT together with the
    // microphone. That permission is not declared, so the whole request
    // fails and dictation never starts. The assistant only needs the mic.
    final initialized = await _speech.initialize(
      onStatus: _handleStatus,
      onError: _handleError,
      options: [stt.SpeechToText.androidNoBluetooth],
    );
    // SpeechToText() is a process-wide singleton: if it was already
    // initialized by an earlier session/shell, initialize() returns early
    // without replacing listeners. Rebind them explicitly so status and error
    // callbacks always reach the active recognizer instance.
    if (initialized) {
      _speech
        ..statusListener = _handleStatus
        ..errorListener = _handleError;
    }
    return initialized;
  }

  void _handleStatus(String status) => _onStatus?.call(status);

  void _handleError(stt.SpeechRecognitionError error) => _onError?.call(
    mapError(error.errorMsg, permanentlyDenied: error.permanent),
  );

  @override
  Future<List<String>> availableLocales() async => [
    for (final locale in await _speech.locales()) locale.localeId,
  ];

  @override
  Future<void> listen({
    String? localeId,
    required void Function(String text) onResult,
  }) async {
    await _speech.listen(
      onResult: (result) => onResult(result.recognizedWords),
      listenOptions: stt.SpeechListenOptions(
        localeId: localeId,
        cancelOnError: true,
        partialResults: true,
      ),
    );
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();

  static SpeechRecognitionFailure mapError(
    String message, {
    required bool permanentlyDenied,
  }) {
    final normalized = message.toLowerCase();
    if (normalized.contains('permission') ||
        normalized.contains('denied') ||
        normalized.contains('not_authorized') ||
        normalized.contains('not-allowed')) {
      return permanentlyDenied
          ? SpeechRecognitionFailure.permanentlyDenied
          : SpeechRecognitionFailure.permissionDenied;
    }
    if (normalized.contains('no_match') || normalized.contains('no-speech')) {
      return SpeechRecognitionFailure.noMatch;
    }
    if (normalized.contains('speech_timeout')) {
      return SpeechRecognitionFailure.speechTimeout;
    }
    return SpeechRecognitionFailure.unavailable;
  }
}
