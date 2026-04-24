import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import '../blocs/chats/chat_bloc.dart';
import '../blocs/chats/chat_event.dart';
import '../blocs/chats/chat_state.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';
import 'chat_info_page.dart';
import 'package:intl/intl.dart';

class ChatPage extends StatefulWidget {
  final String currentUserId;
  const ChatPage({super.key, required this.currentUserId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  List<Widget> _buildMessageList(BuildContext context, List messages) {
    final List<Widget> children = [];
    DateTime? lastDate;
    for (final m in messages) {
      final day = DateTime(m.timestamp.year, m.timestamp.month, m.timestamp.day);
      if (lastDate == null || day.isAfter(lastDate!)) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final yesterday = today.subtract(const Duration(days: 1));
        String label;
        if (day == today) {
          label = 'Today';
        } else if (day == yesterday) {
          label = 'Yesterday';
        } else {
          label = DateFormat('MMM d, y').format(day);
        }
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(label, style: Theme.of(context).textTheme.labelMedium),
                ),
                const Expanded(child: Divider()),
              ],
            ),
          ),
        );
        lastDate = day;
      }

      final isMe = m.senderId == widget.currentUserId;
      children.add(
        MessageBubble(
          message: m,
          isMe: isMe,
          onLongPress: () => _showMessageActions(context, m.id, m.text, isMe),
        ),
      );
    }
    return children;
  }

  void _showMessageActions(BuildContext context, String id, String text, bool isMe) async {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('React', style: TextStyle(fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        for (final emoji in ['👍', '❤️', '😂', '😮', '😢'])
                          IconButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              context.read<ChatBloc>().add(ReactToMessageEvent(messageId: id, emoji: emoji));
                            },
                            icon: Text(emoji, style: const TextStyle(fontSize: 20)),
                          ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.read<ChatBloc>().add(const ReactToMessageEvent(messageId: '', emoji: null));
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: const Text('Copy'),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: text));
                  Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied to clipboard')),
                    );
                  }
                },
              ),
              if (isMe)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  title: const Text('Delete'),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.read<ChatBloc>().add(DeleteMessageEvent(id));
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      titleSpacing: 0,
      title: Row(
        children: [
          const CircleAvatar(radius: 16, child: Text('CB')),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ConverseBot', style: TextStyle(fontWeight: FontWeight.w600)),
              BlocBuilder<ChatBloc, ChatState>(
                buildWhen: (p, n) => p.isTyping != n.isTyping,
                builder: (context, state) {
                  final subtitle = state.isTyping ? 'Typing…' : 'Online';
                  return Text(subtitle, style: const TextStyle(fontSize: 12));
                },
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.videocam_outlined)),
        IconButton(onPressed: () {}, icon: const Icon(Icons.call_outlined)),
        IconButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const ChatInfoPage(),
              ),
            );
          },
          icon: const Icon(Icons.info_outline),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF5F7FB), Color(0xFFEFF2F7)],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: BlocConsumer<ChatBloc, ChatState>(
                listener: (context, state) => _scrollToBottom(),
                builder: (context, state) {
                  if (state.status == ChatStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final messages = state.messages;
                  return ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    children: _buildMessageList(context, messages),
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(left: 8, right: 8, bottom: 6),
                child: MessageInput(
                  onSend: (text) {
                    if (text.trim().isEmpty) return;
                    context.read<ChatBloc>().add(SendMessageEvent(senderId: widget.currentUserId, text: text));
                  },
                  onSendImage: (path) {
                    context.read<ChatBloc>().add(SendImageEvent(senderId: widget.currentUserId, imagePath: path));
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}