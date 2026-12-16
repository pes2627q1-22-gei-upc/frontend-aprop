import 'dart:async';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/activities/data/demo_activity_repository.dart';
import 'package:aprop/features/assistant/models/assistant_message.dart';
import 'package:aprop/features/assistant/presentation/screens/assistant_screen.dart';
import 'package:aprop/features/assistant/presentation/view_models/assistant_view_model.dart';
import 'package:aprop/features/assistant/repositories/speech_recognizer.dart';
import 'package:flutter/material.dart';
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
    );
  });

  tearDown(() {
    viewModel.dispose();
  });

  Widget buildSubject({ValueChanged<String>? onActivitySelected}) {
    return MaterialApp(
      theme: AppTheme.light,
      home: AssistantScreen(
        viewModel: viewModel,
        onActivitySelected: onActivitySelected ?? (_) {},
      ),
    );
  }

  testWidgets(
    'Disables Enviar when input is empty and enables it when text is entered',
    (tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.text(AssistantViewModel.welcomeText), findsOneWidget);
      expect(find.byTooltip('Dictar consulta'), findsOneWidget);

      final sendButtonFinder = find.widgetWithText(FilledButton, 'Enviar');
      expect(tester.widget<FilledButton>(sendButtonFinder).onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('assistant-query-field')),
        '   ',
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(sendButtonFinder).onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('assistant-query-field')),
        'Música a Barcelona',
      );
      await tester.pump();
      expect(
        tester.widget<FilledButton>(sendButtonFinder).onPressed,
        isNotNull,
      );

      await tester.tap(sendButtonFinder);
      await tester.pumpAndSettle();

      expect(find.text('Música a Barcelona'), findsOneWidget);
      expect(find.text('Resposta per a: Música a Barcelona'), findsOneWidget);
      expect(tester.widget<FilledButton>(sendButtonFinder).onPressed, isNull);
    },
  );

  testWidgets('A dictated query that is rewritten is sent as typed text', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();
    expect(find.text("T'estic escoltant…"), findsOneWidget);

    speechRecognizer.recognize('Concerts a Girona');
    await tester.pump();
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('assistant-query-field')),
          )
          .controller!
          .text,
      'Concerts a Girona',
    );
    await tester.tap(find.byTooltip('Aturar dictat'));
    await tester.pump();
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('assistant-query-field')),
          )
          .controller!
          .text,
      'Concerts a Girona',
    );

    await tester.enterText(
      find.byKey(const ValueKey('assistant-query-field')),
      'Teatre a Girona',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Enviar'));
    await tester.pumpAndSettle();
    expect(repository.receivedQueries, ['Teatre a Girona']);
    expect(repository.receivedByVoice, [false]);
  });

  testWidgets('Dictates, reviews, and sends a voice query', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();
    speechRecognizer.recognize('Concerts a Girona');
    await tester.pump();
    await tester.tap(find.byTooltip('Aturar dictat'));
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Enviar'));
    await tester.pumpAndSettle();

    expect(repository.receivedQueries, ['Concerts a Girona']);
    expect(repository.receivedByVoice, [true]);
  });

  testWidgets('Cancel dictation clears the partial transcript', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();
    speechRecognizer.recognize('consulta incompleta');
    await tester.pump();

    await tester.tap(find.byTooltip('Cancel·lar dictat'));
    await tester.pump();

    expect(viewModel.voiceTranscript, isEmpty);
    expect(viewModel.isListening, isFalse);
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('assistant-query-field')),
          )
          .controller!
          .text,
      isEmpty,
    );
    expect(repository.receivedQueries, isEmpty);
  });

  testWidgets('Preserves typed text when dictation ends with no-match error', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    final field = find.byKey(const ValueKey('assistant-query-field'));
    await tester.enterText(field, 'Text previ');
    await tester.pump();

    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();
    speechRecognizer.fail(SpeechRecognitionFailure.noMatch);
    await tester.pump();

    expect(tester.widget<TextField>(field).controller!.text, 'Text previ');
    expect(find.text("No t'hem entès. Torna-ho a provar."), findsOneWidget);
  });

  testWidgets('Shows a localized microphone permission message', (
    tester,
  ) async {
    speechRecognizer
      ..available = false
      ..permissionGranted = false;
    await tester.pumpWidget(buildSubject());

    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();

    expect(
      find.text("Cal permetre l'accés al micròfon per dictar."),
      findsOneWidget,
    );
    expect(find.byTooltip('Permís de micròfon denegat'), findsOneWidget);
  });

  testWidgets('Shows no-match and permanent-permission guidance', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();
    speechRecognizer.fail(SpeechRecognitionFailure.noMatch);
    await tester.pump();
    expect(find.text("No t'hem entès. Torna-ho a provar."), findsOneWidget);

    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();
    speechRecognizer.fail(SpeechRecognitionFailure.permanentlyDenied);
    await tester.pump();

    expect(
      find.text(
        "El permís del micròfon està bloquejat. Activa'l a la configuració de l'app.",
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'Preserves manually typed text after dictation and sends it as typed',
    (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byTooltip('Dictar consulta'));
      await tester.pump();
      speechRecognizer.recognize('Concerts a Girona');
      await tester.pump();
      await tester.tap(find.byTooltip('Aturar dictat'));
      await tester.pump();

      final field = find.byKey(const ValueKey('assistant-query-field'));
      await tester.enterText(field, 'Text escrit després del dictat');
      await viewModel.cancelListening();
      await tester.pump();
      expect(
        tester.widget<TextField>(field).controller!.text,
        'Text escrit després del dictat',
      );

      // Clearing the voice draft resets its source before a new typed query.
      await tester.enterText(field, '');
      await tester.enterText(field, 'Consulta escrita');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Enviar'));
      await tester.pumpAndSettle();

      expect(repository.receivedQueries, ['Consulta escrita']);
      expect(repository.receivedByVoice, [false]);
    },
  );

  testWidgets('Announces the voice status as a live region', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();

    final semantics = tester.getSemantics(find.text("T'estic escoltant…"));
    expect(semantics.flagsCollection.isLiveRegion, isTrue);
  });

  testWidgets('Cancels dictation when the app is backgrounded', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();
    expect(viewModel.isListening, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();

    expect(speechRecognizer.cancelled, isTrue);
    expect(viewModel.isListening, isFalse);
  });

  testWidgets('Cancels dictation when its tab becomes hidden', (tester) async {
    var visible = true;
    late StateSetter updateVisibility;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            updateVisibility = setState;
            return TickerMode(
              enabled: visible,
              child: AssistantScreen(
                viewModel: viewModel,
                onActivitySelected: (_) {},
              ),
            );
          },
        ),
      ),
    );
    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();
    expect(viewModel.isListening, isTrue);

    updateVisibility(() => visible = false);
    await tester.pump();

    expect(speechRecognizer.cancelled, isTrue);
    expect(viewModel.isListening, isFalse);
  });

  testWidgets('Cancels dictation when the assistant screen is disposed', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.tap(find.byTooltip('Dictar consulta'));
    await tester.pump();
    expect(viewModel.isListening, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());

    expect(speechRecognizer.cancelled, isTrue);
    expect(viewModel.isListening, isFalse);
  });

  testWidgets(
    'Shows loading state, interpreted criteria chips, and standard ActivityCard',
    (tester) async {
      final activities = await DemoActivityRepository().getActivities();
      final completer = Completer<AssistantMessage>();
      repository.onSendMessage = (_) => completer.future;

      String? selectedId;
      await tester.pumpWidget(
        buildSubject(onActivitySelected: (id) => selectedId = id),
      );

      await tester.enterText(
        find.byKey(const ValueKey('assistant-query-field')),
        'Jazz a Barcelona el 26 de setembre',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Enviar'));
      await tester.pump();

      expect(find.byKey(const ValueKey('assistant-typing')), findsOneWidget);

      completer.complete(
        AssistantMessage.assistant(
          id: 'reply-jazz',
          text: 'He trobat 1 activitat:',
          sentAt: DateTime(2026, 9, 26, 12),
          interpretation: const AssistantInterpretation(
            category: 'Música',
            municipality: 'Barcelona',
            dateRange: '26 set. 2026',
          ),
          recommendedActivities: [activities.first],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tipus: Música'), findsOneWidget);
      expect(find.text('Municipi: Barcelona'), findsOneWidget);
      expect(find.text('Dates: 26 set. 2026'), findsOneWidget);
      expect(find.text('Jazz al parc'), findsOneWidget);

      await tester.ensureVisible(find.text('Jazz al parc'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jazz al parc'));
      await tester.pump();
      expect(selectedId, 'demo-jazz');
    },
  );

  testWidgets(
    'Shows error banner and retries when Tornar-ho a provar is tapped',
    (tester) async {
      var fail = true;
      repository.onSendMessage = (query) async {
        if (fail) throw Exception('boom');
        return AssistantMessage.assistant(
          id: 'ok',
          text: 'Ara sí: $query',
          sentAt: DateTime(2026, 9, 26, 12),
        );
      };

      await tester.pumpWidget(buildSubject());
      await tester.enterText(
        find.byKey(const ValueKey('assistant-query-field')),
        'Exposicions',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Enviar'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No hem pogut obtenir les recomanacions de l’assistent. Torna-ho a provar.',
        ),
        findsOneWidget,
      );

      fail = false;
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Tornar-ho a provar'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Tornar-ho a provar'));
      await tester.pumpAndSettle();

      expect(find.text('Ara sí: Exposicions'), findsOneWidget);
    },
  );

  testWidgets('Renders without overflow at 320px width and 2.0x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final activities = await DemoActivityRepository().getActivities();
    repository.onSendMessage = (_) async => AssistantMessage.assistant(
      id: 'reply-a11y',
      text: 'Resultat accessible',
      sentAt: DateTime(2026, 9, 26, 12),
      interpretation: const AssistantInterpretation(
        category: 'Teatre',
        municipality: 'Tarragona',
        dateRange: '27 set. 2026',
      ),
      recommendedActivities: [activities[2]],
    );

    await tester.pumpWidget(buildSubject());
    await tester.enterText(
      find.byKey(const ValueKey('assistant-query-field')),
      'Teatre a Tarragona',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Enviar'));
    await tester.pumpAndSettle();

    final listScrollable = find.descendant(
      of: find.byKey(const PageStorageKey<String>('assistant-messages')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Teatre sota les estrelles'),
      200,
      scrollable: listScrollable,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Resultat accessible'), findsOneWidget);
    expect(find.text('Teatre sota les estrelles'), findsOneWidget);
  });

  testWidgets(
    'Keyboard action is done when empty and send when the field has text',
    (tester) async {
      await tester.pumpWidget(buildSubject());
      final field = find.byKey(const ValueKey('assistant-query-field'));

      TextField textField() => tester.widget<TextField>(field);
      EditableTextState editable() => tester.state<EditableTextState>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );

      expect(textField().textInputAction, TextInputAction.done);

      await tester.showKeyboard(field);
      expect(editable().widget.focusNode.hasFocus, isTrue);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(editable().widget.focusNode.hasFocus, isFalse);
      expect(repository.receivedQueries, isEmpty);

      await tester.enterText(field, '   ');
      await tester.pump();
      expect(textField().textInputAction, TextInputAction.done);
      expect(editable().widget.focusNode.hasFocus, isTrue);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(repository.receivedQueries, isEmpty);
      expect(editable().widget.focusNode.hasFocus, isFalse);

      await tester.showKeyboard(field);
      textField().controller!.value = const TextEditingValue(
        text: 'Hola',
        selection: TextSelection(baseOffset: 1, extentOffset: 3),
      );
      await tester.pump();
      expect(textField().textInputAction, TextInputAction.send);
      expect(editable().widget.focusNode.hasFocus, isTrue);
      expect(
        textField().controller!.selection,
        const TextSelection(baseOffset: 1, extentOffset: 3),
      );

      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(repository.receivedQueries, ['Hola']);
      expect(textField().textInputAction, TextInputAction.done);

      await tester.showKeyboard(field);
      await tester.enterText(field, 'A');
      await tester.pump();
      expect(textField().textInputAction, TextInputAction.send);
      textField().controller!.value = const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
      await tester.pump();
      expect(textField().textInputAction, TextInputAction.done);
      expect(editable().widget.focusNode.hasFocus, isTrue);
      expect(repository.receivedQueries, ['Hola']);
    },
  );
}
