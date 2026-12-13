import 'package:aprop/features/assistant/data/device_speech_recognizer.dart';
import 'package:aprop/features/assistant/repositories/speech_recognizer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() {
  test('Maps Android, iOS, and Web speech errors to typed failures', () {
    expect(
      DeviceSpeechRecognizer.mapError(
        'error_permission',
        permanentlyDenied: false,
      ),
      SpeechRecognitionFailure.permissionDenied,
    );
    expect(
      DeviceSpeechRecognizer.mapError(
        'error_permission',
        permanentlyDenied: true,
      ),
      SpeechRecognitionFailure.permanentlyDenied,
    );
    expect(
      DeviceSpeechRecognizer.mapError(
        'error_speech_recognizer_request_not_authorized',
        permanentlyDenied: true,
      ),
      SpeechRecognitionFailure.permanentlyDenied,
    );
    expect(
      DeviceSpeechRecognizer.mapError('not-allowed', permanentlyDenied: false),
      SpeechRecognitionFailure.permissionDenied,
    );
    expect(
      DeviceSpeechRecognizer.mapError(
        'error_no_match',
        permanentlyDenied: false,
      ),
      SpeechRecognitionFailure.noMatch,
    );
    expect(
      DeviceSpeechRecognizer.mapError('no-speech', permanentlyDenied: false),
      SpeechRecognitionFailure.noMatch,
    );
    expect(
      DeviceSpeechRecognizer.mapError(
        'error_speech_timeout',
        permanentlyDenied: false,
      ),
      SpeechRecognitionFailure.speechTimeout,
    );
    expect(
      DeviceSpeechRecognizer.mapError(
        'error_network',
        permanentlyDenied: false,
      ),
      SpeechRecognitionFailure.unavailable,
    );
  });

  test('initialize asks only for the microphone, not Bluetooth', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('plugin.csdcorp.com/speech_to_text');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == 'initialize') return true;
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final recognizer = DeviceSpeechRecognizer(
      speech: SpeechToText.withMethodChannel(),
    );
    final available = await recognizer.initialize(
      onStatus: (_) {},
      onError: (_) {},
    );

    expect(available, isTrue);
    final initialize = calls.singleWhere((call) => call.method == 'initialize');
    final arguments = initialize.arguments as Map<Object?, Object?>;
    expect(arguments['noBluetooth'], isTrue);
  });
}
