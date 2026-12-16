import 'package:aprop/features/assistant/repositories/speech_recognizer.dart';

class FakeSpeechRecognizer implements SpeechRecognizer {
  bool available = true;
  bool permissionGranted = true;
  List<String> locales = const ['ca_ES'];
  String? requestedLocale;
  void Function(String text)? _onResult;
  void Function(String status)? _onStatus;
  void Function(SpeechRecognitionFailure error)? _onError;
  bool stopped = false;
  bool cancelled = false;

  @override
  Future<bool> get hasPermission async => permissionGranted;

  @override
  Future<bool> initialize({
    required void Function(String status) onStatus,
    required void Function(SpeechRecognitionFailure error) onError,
  }) async {
    _onStatus = onStatus;
    _onError = onError;
    return available;
  }

  @override
  Future<List<String>> availableLocales() async => locales;

  @override
  Future<void> listen({
    String? localeId,
    required void Function(String text) onResult,
  }) async {
    requestedLocale = localeId;
    _onResult = onResult;
    _onStatus?.call('listening');
  }

  void recognize(String text) => _onResult?.call(text);

  void emitStatus(String status) => _onStatus?.call(status);

  void fail(SpeechRecognitionFailure error) => _onError?.call(error);

  @override
  Future<void> stop() async {
    stopped = true;
    _onStatus?.call('done');
  }

  @override
  Future<void> cancel() async {
    cancelled = true;
    _onStatus?.call('done');
  }
}
