import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/network/api_client.dart';
import '../../models/assistant_message.dart';
import '../../repositories/assistant_repository.dart';
import '../../repositories/speech_recognizer.dart';

class AssistantViewModel extends ChangeNotifier {
  AssistantViewModel({
    required this._repository,
    required this._speechRecognizer,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _welcomeSentAt = _clock();
  }

  static String get welcomeText => currentL10n.assistantWelcome;

  final AssistantRepository _repository;
  final SpeechRecognizer _speechRecognizer;
  final DateTime Function() _clock;

  late final DateTime _welcomeSentAt;
  List<AssistantMessage> _messages = const [];
  bool _isLoading = false;
  bool _isDisposed = false;
  String? _errorMessage;
  String? _failedQuery;
  bool _failedByVoice = false;
  bool _isListening = false;
  bool _microphoneDenied = false;
  bool _sessionEnded = false;
  String _voiceTranscript = '';
  SpeechRecognitionFailure? _voiceError;
  int _speechSession = 0;
  int _userMessageCounter = 0;
  List<String> _suggestions = const [];
  bool _suggestionsRequested = false;
  final Map<String, bool> _ratings = {};
  final Set<String> _unratable = {};
  final Set<String> _rating = {};
  String? _feedbackError;

  /// The welcome is built here so it follows the current language.
  List<AssistantMessage> get messages => [
    AssistantMessage.assistant(
      id: 'assistant-welcome',
      text: welcomeText,
      sentAt: _welcomeSentAt,
    ),
    ..._messages,
  ];
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isListening => _isListening;
  bool get microphoneDenied => _microphoneDenied;
  String get voiceTranscript => _voiceTranscript;
  SpeechRecognitionFailure? get voiceError => _voiceError;

  /// Quick replies, available during the whole conversation.
  List<String> get suggestions => _suggestions;
  String? get feedbackError => _feedbackError;

  /// Selected rating of [message]: true = useful, false = not useful.
  bool? ratingOf(AssistantMessage message) => _ratings[message.id];

  /// False when the message cannot be rated (local text or backend said 404).
  bool canRate(AssistantMessage message) =>
      message.canRate && !_unratable.contains(message.id);

  bool get canRetry => !_isLoading && _failedQuery != null;

  Future<void> sendMessage(String rawQuery, {bool isVoice = false}) async {
    final query = rawQuery.trim();
    if (query.isEmpty || _isLoading || _isDisposed) return;

    if (_isListening) {
      _speechSession++;
      _isListening = false;
      unawaited(_speechRecognizer.cancel().catchError((_) {}));
    }
    _voiceTranscript = '';
    _voiceError = null;

    _userMessageCounter += 1;
    final userMessage = AssistantMessage.user(
      id: 'user-message-$_userMessageCounter',
      text: query,
      sentAt: _clock(),
      isVoice: isVoice,
    );

    _messages = List.unmodifiable([..._messages, userMessage]);
    await _requestAssistantReply(query, isVoice: isVoice);
  }

  Future<void> startListening() async {
    if (_isListening || _isLoading || _isDisposed) return;
    final session = ++_speechSession;
    _sessionEnded = false;
    _voiceError = null;
    _microphoneDenied = false;
    _voiceTranscript = '';
    notifyListeners();
    try {
      final available = await _speechRecognizer.initialize(
        onStatus: (status) => _onSpeechStatus(status, session),
        onError: (error) => _onSpeechError(error, session),
      );
      if (_isDisposed || session != _speechSession) return;
      if (!available) {
        if (!await _speechRecognizer.hasPermission) {
          _microphoneDenied = true;
          _voiceError ??= SpeechRecognitionFailure.permissionDenied;
        } else {
          _voiceError ??= SpeechRecognitionFailure.unavailable;
        }
        notifyListeners();
        return;
      }
      final locales = await _speechRecognizer.availableLocales();
      if (_isDisposed || session != _speechSession) return;
      final localeId = _preferredLocaleId(locales);
      await _speechRecognizer.listen(
        localeId: localeId,
        onResult: (text) {
          if (_isDisposed || session != _speechSession) return;
          // The recognizer sometimes emits an empty partial before the
          // first words, or an empty final after a useful partial. Keep
          // the text the person can already review.
          if (text.trim().isEmpty) return;
          _voiceTranscript = text;
          notifyListeners();
        },
      );
      if (!_isDisposed &&
          session == _speechSession &&
          _voiceError == null &&
          !_sessionEnded) {
        _isListening = true;
        notifyListeners();
      }
    } catch (_) {
      if (_isDisposed || session != _speechSession) return;
      _isListening = false;
      _voiceError = SpeechRecognitionFailure.unavailable;
      notifyListeners();
    }
  }

  String? _preferredLocaleId(List<String> locales) {
    String? findLanguage(String languageCode) {
      for (final locale in locales) {
        final language = locale
            .trim()
            .replaceAll('-', '_')
            .split('_')
            .first
            .toLowerCase();
        if (language == languageCode.toLowerCase()) return locale;
      }
      return null;
    }

    return findLanguage(LocaleController.active.languageCode) ??
        findLanguage('ca');
  }

  Future<void> stopListening() async {
    if (!_isListening || _isDisposed) return;
    _isListening = false;
    notifyListeners();
    try {
      await _speechRecognizer.stop();
    } catch (_) {
      if (!_isDisposed) {
        _voiceError = SpeechRecognitionFailure.unavailable;
        notifyListeners();
      }
    }
  }

  Future<void> cancelListening() async {
    if (_isDisposed) return;
    _speechSession++;
    _isListening = false;
    _voiceTranscript = '';
    _voiceError = null;
    _microphoneDenied = false;
    notifyListeners();
    try {
      await _speechRecognizer.cancel();
    } catch (_) {}
  }

  Future<void> sendVoiceTranscript([String? editedTranscript]) async {
    final dictated = _voiceTranscript;
    final transcript = editedTranscript ?? dictated;
    if (transcript.trim().isEmpty) return;
    // A transcript the person rewrote is typed text, not voice input.
    final isVoice =
        dictated.trim().isNotEmpty && transcript.trim() == dictated.trim();
    _voiceTranscript = '';
    await sendMessage(transcript, isVoice: isVoice);
  }

  void _onSpeechStatus(String status, int session) {
    if (_isDisposed || session != _speechSession) return;
    if (status == 'notListening' || status == 'done') {
      _sessionEnded = true;
      _isListening = false;
      notifyListeners();
    } else if (status == 'listening') {
      _isListening = true;
      notifyListeners();
    }
  }

  void _onSpeechError(SpeechRecognitionFailure error, int session) {
    if (_isDisposed || session != _speechSession) return;
    _microphoneDenied =
        error == SpeechRecognitionFailure.permissionDenied ||
        error == SpeechRecognitionFailure.permanentlyDenied;
    _voiceError = error;
    _isListening = false;
    notifyListeners();
  }

  /// Loads the quick replies once; failure just means no chips.
  Future<void> loadSuggestions({String? lang}) async {
    lang ??= LocaleController.active.languageCode;
    if (_suggestionsRequested || _isDisposed) return;
    _suggestionsRequested = true;
    try {
      final loaded = await _repository.getSuggestions(lang);
      if (_isDisposed) return;
      _suggestions = List.unmodifiable(loaded);
      notifyListeners();
    } catch (_) {}
  }

  /// The chips are in the old language: ask for them again if they were shown.
  void onLanguageChanged() {
    if (!_suggestionsRequested) return;
    _suggestionsRequested = false;
    loadSuggestions();
  }

  Future<void> rate(AssistantMessage message, {required bool helpful}) async {
    if (!canRate(message) ||
        _rating.contains(message.id) ||
        _ratings[message.id] == helpful ||
        _isDisposed) {
      return;
    }
    _rating.add(message.id);
    _feedbackError = null;
    try {
      await _repository.sendFeedback(
        conversationStartedAt: message.conversationStartedAt!,
        sentAt: message.rawSentAt!,
        helpful: helpful,
      );
      _ratings[message.id] = helpful;
    } on ApiException catch (error) {
      if (error.statusCode == 404) {
        _unratable.add(message.id);
      } else {
        _feedbackError = currentL10n.assistantRateError;
      }
    } catch (_) {
      _feedbackError = currentL10n.assistantRateError;
    } finally {
      _rating.remove(message.id);
      if (!_isDisposed) notifyListeners();
    }
  }

  void clearFeedbackError() => _feedbackError = null;

  Future<void> retryLastMessage() async {
    final query = _failedQuery;
    if (query == null || _isLoading || _isDisposed) return;
    await _requestAssistantReply(query, isVoice: _failedByVoice);
  }

  Future<void> _requestAssistantReply(
    String query, {
    required bool isVoice,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final reply = await _repository.sendMessage(query, isVoice: isVoice);
      if (_isDisposed) return;
      _failedQuery = null;
      _failedByVoice = false;
      _messages = List.unmodifiable([..._messages, reply]);
    } catch (error) {
      if (_isDisposed) return;
      _failedQuery = query;
      _failedByVoice = isVoice;
      _errorMessage = error is ApiException && error.statusCode == 429
          ? currentL10n.assistantTooManyMessages
          : currentL10n.assistantReplyError;
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _speechSession++;
    if (_isListening) unawaited(_speechRecognizer.cancel().catchError((_) {}));
    super.dispose();
  }
}
