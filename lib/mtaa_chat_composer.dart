import 'package:flutter/material.dart';

/// One composer layout shared by private and group conversations.
class MtaaChatComposer extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool sending, disabled, hasDraft, editing;
  final String hintText;
  final VoidCallback onSend, onVoice, onAttachment, onCamera, onEmoji;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;

  const MtaaChatComposer({
    super.key,
    required this.controller,
    this.focusNode,
    required this.sending,
    this.disabled = false,
    required this.hasDraft,
    this.editing = false,
    required this.hintText,
    required this.onSend,
    required this.onVoice,
    required this.onAttachment,
    required this.onCamera,
    required this.onEmoji,
    this.onChanged,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final blocked = disabled || sending;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Theme.of(context).colorScheme.onSurfaceVariant
                    .withValues(alpha: .16),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Emoji',
                  visualDensity: VisualDensity.compact,
                  onPressed: blocked ? null : onEmoji,
                  icon: Icon(
                    Icons.emoji_emotions_outlined,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 19,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    minLines: 1,
                    maxLines: 5,
                    enabled: !disabled,
                    onTap: onTap,
                    onChanged: onChanged,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 16,
                    ),
                    cursorColor: Theme.of(context).colorScheme.primary,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant
                            .withValues(alpha: .48),
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 11,
                        horizontal: 2,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Attach media or file',
                  visualDensity: VisualDensity.compact,
                  onPressed: blocked ? null : onAttachment,
                  icon: Icon(
                    Icons.attach_file_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 19,
                  ),
                ),
                IconButton(
                  tooltip: 'Take a photo',
                  visualDensity: VisualDensity.compact,
                  onPressed: blocked ? null : onCamera,
                  icon: Icon(
                    Icons.camera_alt_outlined,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
        ),
        const SizedBox(width: 9),
        SizedBox(
          width: 44,
          height: 44,
          child: Material(
            color: Theme.of(context).colorScheme.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: blocked ? null : (hasDraft || editing ? onSend : onVoice),
              child: Center(
                child: Icon(
                  editing
                      ? Icons.check_rounded
                      : (hasDraft ? Icons.send_rounded : Icons.mic_rounded),
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
