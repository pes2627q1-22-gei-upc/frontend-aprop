import 'dart:async';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/activity_chat/presentation/screens/activity_chat_screen.dart';
import 'package:aprop/features/activity_chat/repositories/activity_chat_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_activity_chat_repository.dart';

void main() {
  late FakeActivityChatRepository repository;

  Future<void> pumpChat(WidgetTester tester, {ThemeData? theme}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light,
        home: ActivityChatScreen(
          activityId: '1282',
          activityTitle: 'Jazz al parc',
          userId: 'me',
          repository: repository,
          // Que el refresc no s'executi durant la prova.
          pollInterval: const Duration(hours: 1),
          now: () => DateTime(2026, 11, 20, 20),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => repository = FakeActivityChatRepository());

  testWidgets('Mostra l’historial amb l’autor i l’hora', (tester) async {
    repository.messages = [
      chatMessage('Hi anirem en bici!', sentAt: DateTime(2026, 11, 19, 9, 5)),
      chatMessage('Jo també', sentAt: DateTime(2026, 11, 20, 18, 30)),
    ];
    await pumpChat(tester);

    expect(find.text('Jazz al parc'), findsOneWidget);
    expect(find.text('Hi anirem en bici!'), findsOneWidget);
    expect(find.text('Jo també'), findsOneWidget);
    // El nom només surt una vegada per als missatges seguits.
    expect(find.text('Laia Soler'), findsOneWidget);
    expect(find.text('Ahir · 09.05 h'), findsOneWidget);
    expect(find.text('18.30 h'), findsOneWidget);
    // En ordre cronològic: el més antic, a dalt.
    expect(
      tester.getTopLeft(find.text('Hi anirem en bici!')).dy,
      lessThan(tester.getTopLeft(find.text('Jo també')).dy),
    );
  });

  for (final (name, theme) in [
    ('clar', AppTheme.light),
    ('fosc', AppTheme.dark),
  ]) {
    testWidgets('Tema $name: el camp no perd el contorn en tocar-lo '
        '(Issue #383)', (tester) async {
      await pumpChat(tester, theme: theme);
      final decorator = find.descendant(
        of: find.byType(TextField),
        matching: find.byType(InputDecorator),
      );
      final idle = tester.widget<InputDecorator>(decorator).decoration;

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      final focused = tester.widget<InputDecorator>(decorator);
      expect(focused.isFocused, isTrue);
      final border = focused.decoration.focusedBorder! as OutlineInputBorder;
      final enabled = idle.enabledBorder! as OutlineInputBorder;
      expect(border.borderSide.style, BorderStyle.solid);
      expect(border.borderSide.width, greaterThan(0));
      expect(border.borderSide.color, theme.colorScheme.primary);
      // Same pill shape before and after focusing.
      expect(border.borderRadius, enabled.borderRadius);
      expect(enabled.borderSide.style, BorderStyle.solid);
    });
  }

  testWidgets('Un xat buit convida a començar', (tester) async {
    await pumpChat(tester);

    expect(
      find.text(
        'Encara no hi ha missatges. Saluda les persones que hi aniran!',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Si no s’hi està apuntat, ho diu i no deixa escriure', (
    tester,
  ) async {
    repository.loadError = const NotEnrolledInChatException();
    await pumpChat(tester);

    expect(
      find.text(
        'Només les persones apuntades a l’activitat poden fer servir el xat.',
      ),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });

  testWidgets('Envia un missatge i buida el camp', (tester) async {
    await pumpChat(tester);
    final send = find.byTooltip('Enviar');
    IconButton sendButton() =>
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send));
    // Amb el camp buit no es pot enviar.
    expect(sendButton().onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Ens veiem a les 7!');
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(repository.sent, ['Ens veiem a les 7!']);
    expect(find.text('Ens veiem a les 7!'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('Si no s’envia, conserva el text i ho explica', (tester) async {
    repository.sendError = Exception('sense xarxa');
    await pumpChat(tester);

    await tester.enterText(find.byType(TextField), 'Hola!');
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pumpAndSettle();

    expect(
      find.text('No s’ha pogut enviar el missatge. Torna-ho a provar.'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Hola!',
    );
  });

  testWidgets('Mentre carrega, mostra la roda', (tester) async {
    repository.pendingLoad = Completer<void>();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ActivityChatScreen(
          activityId: '1282',
          activityTitle: 'Jazz al parc',
          userId: 'me',
          repository: repository,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.pendingLoad!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Si falla la càrrega, «Tornar-ho a provar» la recupera', (
    tester,
  ) async {
    repository
      ..messages = [chatMessage('Hola', sentAt: DateTime(2026, 11, 20, 10))]
      ..loadError = Exception('sense connexió');
    await pumpChat(tester);
    expect(find.text('Hola'), findsNothing);

    repository.loadError = null;
    await tester.tap(find.widgetWithText(FilledButton, 'Tornar-ho a provar'));
    await tester.pumpAndSettle();

    expect(find.text('Hola'), findsOneWidget);
  });

  testWidgets('Sense inscripció no ofereix reintent sinó tornar a la fitxa', (
    tester,
  ) async {
    repository.loadError = const NotEnrolledInChatException();
    await pumpChat(tester);

    expect(find.text('Tornar-ho a provar'), findsNothing);
    expect(find.text('Tornar a la fitxa'), findsOneWidget);
  });

  testWidgets('«Veure missatges anteriors» els carrega, i si falla ho diu', (
    tester,
  ) async {
    repository.messages = [
      for (var i = 0; i < activityMessagePageSize + 2; i++)
        chatMessage(
          'Missatge $i',
          sentAt: DateTime(2026, 11, 20).add(Duration(minutes: i)),
        ),
    ];
    await pumpChat(tester);
    final older = find.widgetWithText(TextButton, 'Veure missatges anteriors');
    final list = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(older, 400, scrollable: list);

    repository.loadError = Exception('sense connexió');
    await tester.tap(older);
    await tester.pumpAndSettle();
    expect(
      find.text('No hem pogut carregar els missatges. Torna-ho a provar.'),
      findsOneWidget,
    );

    repository.loadError = null;
    await tester.tap(older);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Missatge 0'),
      400,
      scrollable: list,
    );
    expect(find.text('Missatge 0'), findsOneWidget);
  });

  testWidgets('El camp talla el text a 1.000 runes sense partir cap emoji', (
    tester,
  ) async {
    await pumpChat(tester);

    // 501 × 👍🏽 són 1.002 runes: en cap 500.
    await tester.enterText(
      find.byType(TextField),
      '👍🏽' * (maxActivityMessageLength ~/ 2 + 1),
    );
    await tester.pump();

    final text = tester
        .widget<TextField>(find.byType(TextField))
        .controller!
        .text;
    expect(text.runes.length, maxActivityMessageLength);
    expect(text, '👍🏽' * (maxActivityMessageLength ~/ 2));
    expect(find.text('1000/1000'), findsOneWidget);
  });

  testWidgets(
    'La tecla del teclat amaga si el camp és buit i envia si hi ha text',
    (tester) async {
      await pumpChat(tester);
      final field = find.byType(TextField);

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
      expect(repository.sent, isEmpty);

      await tester.enterText(field, '   ');
      await tester.pump();
      expect(textField().textInputAction, TextInputAction.done);
      expect(editable().widget.focusNode.hasFocus, isTrue);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(repository.sent, isEmpty);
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
      expect(repository.sent, ['Hola']);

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
      expect(repository.sent, ['Hola']);
    },
  );
}
