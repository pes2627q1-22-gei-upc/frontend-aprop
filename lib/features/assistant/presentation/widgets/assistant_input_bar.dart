import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../repositories/speech_recognizer.dart';

class AssistantInputBar extends StatefulWidget {
  const AssistantInputBar({
    super.key,
    required this.isLoading,
    required this.onSend,
    this.onVoiceSend,
    this.voiceTranscript = '',
    this.isListening = false,
    this.microphoneDenied = false,
    this.voiceError,
    this.onStartListening,
    this.onStopListening,
    this.onCancelListening,
  });

  final bool isLoading;
  final ValueChanged<String> onSend;
  final ValueChanged<String>? onVoiceSend;
  final String voiceTranscript;
  final bool isListening;
  final bool microphoneDenied;
  final SpeechRecognitionFailure? voiceError;
  final VoidCallback? onStartListening;
  final VoidCallback? onStopListening;
  final VoidCallback? onCancelListening;

  @override
  State<AssistantInputBar> createState() => _AssistantInputBarState();
}

class _AssistantInputBarState extends State<AssistantInputBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasNonEmptyText = false;
  bool _isVoiceDraft = false;
  bool _isSyncingTranscript = false;
  bool _userEditedDuringDictation = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(AssistantInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isListening && widget.isListening) {
      _userEditedDuringDictation = false;
    }
    final transcriptChanged =
        oldWidget.voiceTranscript != widget.voiceTranscript;
    final stopped = oldWidget.isListening && !widget.isListening;
    final unchangedDraft = !_userEditedDuringDictation;
    final updatedUneditedTranscript =
        transcriptChanged &&
        widget.voiceTranscript.isNotEmpty &&
        unchangedDraft;
    final clearedUneditedTranscript =
        transcriptChanged &&
        widget.voiceTranscript.isEmpty &&
        unchangedDraft &&
        (_isVoiceDraft || _controller.text == oldWidget.voiceTranscript);
    final stoppedWithVoiceDraft =
        stopped &&
        unchangedDraft &&
        (widget.voiceTranscript.isNotEmpty || _isVoiceDraft);
    if (updatedUneditedTranscript ||
        stoppedWithVoiceDraft ||
        clearedUneditedTranscript) {
      _applyVoiceTranscript(widget.voiceTranscript);
    }
  }

  void _onTextChanged() {
    final hasText = _controller.text.trim().isNotEmpty;
    if (!_isSyncingTranscript && (widget.isListening || _isVoiceDraft)) {
      _userEditedDuringDictation = true;
    }
    if (!hasText) _isVoiceDraft = false;
    if (hasText == _hasNonEmptyText) return;
    setState(() => _hasNonEmptyText = hasText);
  }

  void _applyVoiceTranscript(String transcript) {
    _isVoiceDraft = transcript.isNotEmpty;
    _isSyncingTranscript = true;
    _controller.value = TextEditingValue(
      text: transcript,
      selection: TextSelection.collapsed(offset: transcript.length),
    );
    _isSyncingTranscript = false;
    _hasNonEmptyText = transcript.trim().isNotEmpty;
    _userEditedDuringDictation = false;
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
    final send = _isVoiceDraft
        ? (widget.onVoiceSend ?? widget.onSend)
        : widget.onSend;
    _isVoiceDraft = false;
    _controller.clear();
    send(query);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final canSend = _hasNonEmptyText && !widget.isLoading;
    final voiceErrorMessage = switch (widget.voiceError) {
      SpeechRecognitionFailure.permissionDenied =>
        context.l10n.assistantVoicePermissionDenied,
      SpeechRecognitionFailure.permanentlyDenied =>
        context.l10n.assistantVoicePermanentPermissionDenied,
      SpeechRecognitionFailure.noMatch ||
      SpeechRecognitionFailure.speechTimeout =>
        context.l10n.assistantVoiceNoMatch,
      SpeechRecognitionFailure.unavailable =>
        context.l10n.assistantVoiceUnavailable,
      null => context.l10n.assistantVoiceRecognized,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: widget.isListening
                      ? context.l10n.assistantVoiceStop
                      : widget.microphoneDenied
                      ? context.l10n.assistantVoiceDenied
                      : context.l10n.assistantVoiceStart,
                  onPressed: widget.isLoading
                      ? null
                      : widget.isListening
                      ? widget.onStopListening
                      : widget.onStartListening,
                  icon: Icon(
                    widget.isListening
                        ? Icons.stop_circle_outlined
                        : widget.microphoneDenied
                        ? Icons.mic_off_outlined
                        : Icons.mic_none_outlined,
                    color: widget.isListening
                        ? colors.error
                        : widget.microphoneDenied
                        ? colors.onSurfaceVariant
                        : null,
                  ),
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const ValueKey('assistant-query-field'),
                    controller: _controller,
                    // TODO(DP-095): the key label only updates when the field regains focus.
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
            if (widget.isListening ||
                widget.voiceError != null ||
                widget.voiceTranscript.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 0, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          widget.isListening
                              ? context.l10n.assistantVoiceListening
                              : voiceErrorMessage,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: widget.voiceError == null
                                    ? colors.primary
                                    : colors.error,
                              ),
                        ),
                      ),
                    ),
                    if (widget.isListening || widget.voiceTranscript.isNotEmpty)
                      IconButton(
                        tooltip: context.l10n.assistantVoiceCancel,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: widget.onCancelListening,
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
