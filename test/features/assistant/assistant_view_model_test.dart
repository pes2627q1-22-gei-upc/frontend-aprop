import 'dart:async';

import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/assistant/models/assistant_message.dart';
import 'package:aprop/features/assistant/presentation/view_models/assistant_view_model.dart';
import 'package:aprop/features/assistant/repositories/speech_recognizer.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import 'fake_assistant_repository.dart';
import 'fake_speech_recognizer.dart';

void main() {
  late FakeAssistantRepository repository;
  late AssistantViewModel viewModel;
  late FakeSpeechRecognizer speechRecognizer;

  setUp(() {
    repository = FakeAssistantRepository();
    speechRecognizer = FakeSpeechRecognizer();
    viewModel = AssistantViewModel(
      repository: repository,
      speechRecognizer: speechRecognizer,
      clock: () => DateTime(2026, 9, 26, 12),
    );
  });

  tearDown(() {
    viewModel.dispose();
  });

  test('Starts with welcome message from assistant', () {
    expect(viewModel.messages.length, 1);
    expect(viewModel.messages.first.sender, AssistantMessageSender.assistant);
    expect(viewModel.messages.first.text, AssistantViewModel.welcomeText);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
  });

  test(
    'Welcome follows the language and suggestions reload on change',
    () async {
      addTearDown(
        () => LocaleController.active = LocaleController.defaultLocale,
      );
      final catalan = viewModel.messages.first.text;
      repository.suggestions = ['ca'];
      await viewModel.loadSuggestions();
      expect(viewModel.suggestions, ['ca']);

      LocaleController.active = const Locale('es');
      repository.suggestions = ['es'];
      viewModel.onLanguageChanged();
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.messages.first.id, 'assistant-welcome');
      expect(viewModel.messages.first.text, isNot(catalan));
      expect(viewModel.messages.first.text, currentL10n.assistantWelcome);
      expect(viewModel.suggestions, ['es']);
    },
  );

  test('Ignores empty or whitespace-only queries', () async {
    await viewModel.sendMessage('   ');
    expect(repository.receivedQueries, isEmpty);
    expect(viewModel.messages.length, 1);
  });

  test(
    'Dictates in Catalan and sends the reviewed transcript as voice',
    () async {
      await viewModel.startListening();
      expect(viewModel.isListening, isTrue);
      expect(speechRecognizer.requestedLocale, 'ca_ES');

      speechRecognizer.recognize('Concerts a Girona');
      await viewModel.stopListening();
      expect(viewModel.voiceTranscript, 'Concerts a Girona');
      expect(speechRecognizer.stopped, isTrue);

      await viewModel.sendVoiceTranscript();
      expect(repository.receivedQueries, ['Concerts a Girona']);
      expect(repository.receivedByVoice, [true]);
      expect(viewModel.messages[1].isVoice, isTrue);
      expect(viewModel.voiceTranscript, isEmpty);
    },
  );

  test('Sends a rewritten transcript as typed text, not as voice', () async {
    await viewModel.startListening();
    speechRecognizer.recognize('Concerts a Girona');
    await viewModel.stopListening();

    await viewModel.sendVoiceTranscript('Concerts a Lleida');

    expect(repository.receivedQueries, ['Concerts a Lleida']);
    expect(repository.receivedByVoice, [false]);
    expect(viewModel.messages[1].isVoice, isFalse);
  });

  test('Cancels active listening when sending a message', () async {
    await viewModel.startListening();
    speechRecognizer.recognize('Concerts a Girona');

    await viewModel.sendVoiceTranscript('Concerts a Girona');

    expect(speechRecognizer.cancelled, isTrue);
    expect(viewModel.isListening, isFalse);
    expect(repository.receivedQueries, ['Concerts a Girona']);
    expect(repository.receivedByVoice, [true]);
  });

  test('Retry preserves by-voice flag after a failed voice message', () async {
    var shouldFail = true;
    repository.onSendMessage = (query) async {
      if (shouldFail) throw Exception('network error');
      return AssistantMessage.assistant(
        id: 'reply-voice-retry',
        text: 'OK: $query',
        sentAt: DateTime(2026, 9, 26, 12, 1),
      );
    };

    await viewModel.startListening();
    speechRecognizer.recognize('Concerts a Girona');
    await viewModel.stopListening();
    await viewModel.sendVoiceTranscript();
    expect(viewModel.canRetry, isTrue);

    shouldFail = false;
    await viewModel.retryLastMessage();
    expect(repository.receivedQueries, [
      'Concerts a Girona',
      'Concerts a Girona',
    ]);
    expect(repository.receivedByVoice, [true, true]);
  });

  test('Prefers the active language, including a regional locale', () async {
    final previous = LocaleController.active;
    addTearDown(() => LocaleController.active = previous);
    LocaleController.active = const Locale('es');
    speechRecognizer.locales = const ['en_US', 'es_MX', 'ca_ES'];

    await viewModel.startListening();

    expect(speechRecognizer.requestedLocale, 'es_MX');
  });

  test('Falls back to Catalan and then device default', () async {
    final previous = LocaleController.active;
    addTearDown(() => LocaleController.active = previous);
    LocaleController.active = const Locale('es');
    speechRecognizer.locales = const ['ca-ES', 'en_US'];
    await viewModel.startListening();
    expect(speechRecognizer.requestedLocale, 'ca-ES');

    speechRecognizer.locales = const ['en_US'];
    await viewModel.cancelListening();
    await viewModel.startListening();
    expect(speechRecognizer.requestedLocale, isNull);
  });

  test('Cancels dictation and discards its partial transcript', () async {
    await viewModel.startListening();
    speechRecognizer.recognize('consulta incompleta');

    await viewModel.cancelListening();

    expect(speechRecognizer.cancelled, isTrue);
    expect(viewModel.isListening, isFalse);
    expect(viewModel.voiceTranscript, isEmpty);
  });

  test(
    'Reports denied microphone permission without starting recognition',
    () async {
      speechRecognizer.available = false;
      speechRecognizer.permissionGranted = false;
      await viewModel.startListening();
      expect(viewModel.microphoneDenied, isTrue);
      expect(viewModel.voiceError, SpeechRecognitionFailure.permissionDenied);
      expect(viewModel.isListening, isFalse);
    },
  );

  test(
    'Reports unavailable recognition separately from denied permission',
    () async {
      speechRecognizer.available = false;
      await viewModel.startListening();
      expect(viewModel.microphoneDenied, isFalse);
      expect(viewModel.voiceError, SpeechRecognitionFailure.unavailable);
    },
  );

  test('Reports no-match recognition errors separately', () async {
    await viewModel.startListening();
    speechRecognizer.fail(SpeechRecognitionFailure.noMatch);
    expect(viewModel.isListening, isFalse);
    expect(viewModel.voiceError, SpeechRecognitionFailure.noMatch);
  });

  test(
    'Keeps a partial transcript when the recognizer emits an empty result',
    () async {
      await viewModel.startListening();
      speechRecognizer.recognize('Concerts a Girona');
      speechRecognizer.recognize('   ');
      expect(viewModel.voiceTranscript, 'Concerts a Girona');
      expect(viewModel.isListening, isTrue);
    },
  );

  test('Cancels speech recognition when the view model is disposed', () async {
    final localRecognizer = FakeSpeechRecognizer();
    final localViewModel = AssistantViewModel(
      repository: repository,
      speechRecognizer: localRecognizer,
    );
    await localViewModel.startListening();

    localViewModel.dispose();

    expect(localRecognizer.cancelled, isTrue);
  });

  test(
    'Appends user message, sets loading, and appends assistant reply',
    () async {
      final completer = Completer<AssistantMessage>();
      repository.onSendMessage = (_) => completer.future;

      final future = viewModel.sendMessage('  Jazz a Barcelona  ');
      expect(viewModel.isLoading, isTrue);
      expect(viewModel.messages.length, 2);
      expect(viewModel.messages[1].sender, AssistantMessageSender.user);
      expect(viewModel.messages[1].text, 'Jazz a Barcelona');

      // Duplicate calls while loading are ignored.
      await viewModel.sendMessage('Una altra consulta');
      expect(repository.receivedQueries, ['Jazz a Barcelona']);

      completer.complete(
        AssistantMessage.assistant(
          id: 'reply-1',
          text: 'He trobat 1 activitat:',
          sentAt: DateTime(2026, 9, 26, 12, 1),
        ),
      );
      await future;

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.messages.length, 3);
      expect(viewModel.messages[2].sender, AssistantMessageSender.assistant);
      expect(viewModel.messages[2].text, 'He trobat 1 activitat:');
    },
  );

  test(
    'Records error on failure and retries without duplicating user message',
    () async {
      var shouldFail = true;
      repository.onSendMessage = (query) async {
        if (shouldFail) throw Exception('network error');
        return AssistantMessage.assistant(
          id: 'reply-recovered',
          text: 'Resposta recuperada per a $query',
          sentAt: DateTime(2026, 9, 26, 12, 2),
        );
      };

      await viewModel.sendMessage('Exposicions a Girona');
      expect(viewModel.isLoading, isFalse);
      expect(
        viewModel.errorMessage,
        'No hem pogut obtenir les recomanacions de l’assistent. Torna-ho a provar.',
      );
      expect(viewModel.canRetry, isTrue);
      expect(viewModel.messages.length, 2);

      shouldFail = false;
      await viewModel.retryLastMessage();
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.canRetry, isFalse);
      expect(viewModel.messages.length, 3);
      expect(
        viewModel.messages[2].text,
        'Resposta recuperada per a Exposicions a Girona',
      );
      expect(repository.receivedQueries, [
        'Exposicions a Girona',
        'Exposicions a Girona',
      ]);
    },
  );

  test('Ignores late responses after dispose', () async {
    final completer = Completer<AssistantMessage>();
    repository.onSendMessage = (_) => completer.future;

    final localViewModel = AssistantViewModel(
      repository: repository,
      speechRecognizer: FakeSpeechRecognizer(),
    );
    var notifications = 0;
    localViewModel.addListener(() => notifications++);

    final future = localViewModel.sendMessage('Teatre');
    expect(notifications, 1);

    localViewModel.dispose();
    completer.complete(
      AssistantMessage.assistant(
        id: 'late',
        text: 'Massa tard',
        sentAt: DateTime(2026, 9, 26, 12),
      ),
    );
    await future;

    expect(notifications, 1);
  });
}
