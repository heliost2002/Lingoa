import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';

class EnhancedChatInputWidget extends StatefulWidget {
  const EnhancedChatInputWidget({
    super.key,
    required this.textController,
    required this.onSendMessage,
    required this.nativeLanguage,
    this.enabled = true,
    this.isSending = false,
  });

  final TextEditingController textController;
  final VoidCallback onSendMessage;
  final String nativeLanguage;
  final bool enabled;
  final bool isSending;

  @override
  State<EnhancedChatInputWidget> createState() =>
      _EnhancedChatInputWidgetState();
}

class _EnhancedChatInputWidgetState extends State<EnhancedChatInputWidget> {
  bool _hasText = false;
  String uiT(String key) => AppStrings.of(widget.nativeLanguage, key);
  @override
  void initState() {
    super.initState();
    widget.textController.addListener(_onTextChanged);
    _onTextChanged();
  }

  @override
  void didUpdateWidget(covariant EnhancedChatInputWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.textController == widget.textController) {
      return;
    }
    oldWidget.textController.removeListener(_onTextChanged);
    widget.textController.addListener(_onTextChanged);
    _onTextChanged();
  }

  @override
  void dispose() {
    widget.textController.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final next = widget.textController.text.trim().isNotEmpty;
    if (_hasText == next) {
      return;
    }
    setState(() => _hasText = next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canSend = widget.enabled && !widget.isSending && _hasText;

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 8 + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: widget.textController,
              enabled: widget.enabled,
              style: const TextStyle(fontSize: 14, height: 1.4),
              decoration: InputDecoration(
                hintText: uiT('chat_placeholder'),
                isDense: true,
                hintStyle: const TextStyle(fontSize: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.55),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.newline,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            height: 40,
            child: ElevatedButton(
              onPressed: canSend ? widget.onSendMessage : null,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                elevation: 0,
                backgroundColor: canSend
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                foregroundColor: canSend
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: widget.isSending
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.onPrimary,
                      ),
                    )
                  : Text(
                      uiT('submit'),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          )
        ],
      ),
    );
  }
}
