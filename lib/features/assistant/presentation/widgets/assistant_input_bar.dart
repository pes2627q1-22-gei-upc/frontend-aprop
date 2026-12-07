import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/locale_controller.dart';

class AssistantInputBar extends StatefulWidget {
  const AssistantInputBar({
    super.key,
    required this.isLoading,
    required this.onSend,
  });

  final bool isLoading;
  final ValueChanged<String> onSend;

  @override
  State<AssistantInputBar> createState() => _AssistantInputBarState();
}

class _AssistantInputBarState extends State<AssistantInputBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasNonEmptyText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = _controller.text.trim().isNotEmpty;
    if (hasText == _hasNonEmptyText) return;
    setState(() => _hasNonEmptyText = hasText);
    _scheduleKeyboardActionSync();
  }

  /// The engine keeps the previous keyboard action until the input connection
  /// is recreated. Push the new configuration so the key changes without
  /// dropping focus or the caret.
  void _scheduleKeyboardActionSync([int attempt = 0]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final editable = _editableTextIn(context);
      if (editable == null) return;
      final expected = _hasNonEmptyText
          ? TextInputAction.send
          : TextInputAction.done;
      if (editable.widget.textInputAction != expected) {
        if (attempt < 2) _scheduleKeyboardActionSync(attempt + 1);
        return;
      }
      if (!editable.widget.focusNode.hasFocus) return;
      unawaited(
        SystemChannels.textInput.invokeMethod<void>(
          'TextInput.updateConfig',
          editable.textInputConfiguration.toJson(),
        ),
      );
    });
  }

  void _onSubmitted(String _) {
    if (_controller.text.trim().isEmpty) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }
    _submit();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTextChanged)
      ..dispose();
    super.dispose();
  }

  void _submit() {
    final query = _controller.text.trim();
    if (query.isEmpty || widget.isLoading) return;
    _controller.clear();
    widget.onSend(query);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final canSend = _hasNonEmptyText && !widget.isLoading;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Tooltip(
              message: context.l10n.assistantVoiceSoon,
              child: IconButton(
                onPressed: null,
                icon: const Icon(Icons.mic_none_outlined),
                style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                key: const ValueKey('assistant-query-field'),
                controller: _controller,
                textInputAction: _hasNonEmptyText
                    ? TextInputAction.send
                    : TextInputAction.done,
                minLines: 1,
                maxLines: 3,
                onSubmitted: _onSubmitted,
                decoration: InputDecoration(
                  hintText: context.l10n.assistantInputHint,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: canSend ? _submit : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(context.l10n.assistantSend),
            ),
          ],
        ),
      ),
    );
  }
}

EditableTextState? _editableTextIn(BuildContext context) {
  EditableTextState? found;
  void visit(Element element) {
    if (found != null) return;
    if (element is StatefulElement && element.state is EditableTextState) {
      found = element.state as EditableTextState;
      return;
    }
    element.visitChildElements(visit);
  }

  context.visitChildElements(visit);
  return found;
}
