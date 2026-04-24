import 'package:flutter/material.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:characters/characters.dart';
import 'package:image_picker/image_picker.dart';

class MessageInput extends StatefulWidget {
  final void Function(String) onSend;
  final void Function(String imagePath)? onSendImage;
  const MessageInput({super.key, required this.onSend, this.onSendImage});

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _showEmoji = false;
  final _picker = ImagePicker();

  void _handleSend() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    widget.onSend(text.trim());
    _controller.clear();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 85);
      if (file != null && widget.onSendImage != null) {
        widget.onSendImage!(file.path);
      }
    } catch (_) {
      // ignore errors for now
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sendColor = Theme.of(context).colorScheme.primary;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.attach_file),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1)),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _showEmoji = !_showEmoji;
                          });
                          if (_showEmoji) {
                            FocusScope.of(context).unfocus();
                          } else {
                            _focusNode.requestFocus();
                          }
                        },
                        icon: const Icon(Icons.emoji_emotions_outlined),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          decoration: const InputDecoration(
                            hintText: 'Type a message',
                            border: InputBorder.none,
                          ),
                          minLines: 1,
                          maxLines: 5,
                          textInputAction: TextInputAction.newline,
                          onSubmitted: (_) => _handleSend(),
                          onTap: () {
                            if (_showEmoji) setState(() => _showEmoji = false);
                          },
                        ),
                      ),
                      IconButton(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                      ),
                      IconButton(onPressed: () {}, icon: const Icon(Icons.mic_none)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _handleSend,
                borderRadius: BorderRadius.circular(24),
                child: Ink(
                  decoration: BoxDecoration(color: sendColor, shape: BoxShape.circle),
                  width: 44,
                  height: 44,
                  child: const Icon(Icons.send, color: Colors.blue),
                ),
              ),
            ],
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _showEmoji
                ? SizedBox(
                    key: const ValueKey('emoji'),
                    height: 260,
                    child: EmojiPicker(
                      onEmojiSelected: (category, emoji) {
                        final text = _controller.text;
                        final selection = _controller.selection;
                        final newText = text.replaceRange(
                          selection.start == -1 ? text.length : selection.start,
                          selection.end == -1 ? text.length : selection.end,
                          emoji.emoji,
                        );
                        _controller.text = newText;
                        _controller.selection = TextSelection.fromPosition(
                          TextPosition(offset: (selection.start == -1 ? text.length : selection.start) + emoji.emoji.length),
                        );
                      },
                      onBackspacePressed: () {
                        // Delete last grapheme (handles emoji properly)
                        final text = _controller.text.characters;
                        if (text.isNotEmpty) {
                          final updated = text.skipLast(1).toString();
                          _controller.text = updated;
                          _controller.selection = TextSelection.fromPosition(TextPosition(offset: updated.length));
                        }
                      },
                      config: const Config(
                        emojiViewConfig: EmojiViewConfig(
                          columns: 7,
                          recentsLimit: 28,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}