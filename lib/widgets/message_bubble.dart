import 'dart:io';
import 'package:flutter/material.dart';
import '../models/message.dart';
import 'package:intl/intl.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  final VoidCallback? onLongPress;
  const MessageBubble({super.key, required this.message, required this.isMe, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final radius = isMe
        ? const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(4),
          )
        : const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          );
    final bg = isMe ? Theme.of(context).colorScheme.primary.withOpacity(0.12) : Colors.grey.shade200;
    final txtStyle = Theme.of(context).textTheme.bodyMedium;
    final time = DateFormat('h:mm a').format(message.timestamp.toLocal());

    final Widget content;
    if (message.imagePath != null && message.imagePath!.isNotEmpty) {
      content = ClipRRect(
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.file(File(message.imagePath!), fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(time, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                  if (isMe) const SizedBox(width: 6),
                  if (isMe)
                    Icon(
                      message.status == MessageStatus.sending
                          ? Icons.access_time
                          : message.status == MessageStatus.failed
                              ? Icons.error_outline
                              : Icons.done_all,
                      size: 14,
                      color: message.status == MessageStatus.failed
                          ? Colors.redAccent
                          : (message.status == MessageStatus.read ? Colors.blue : Colors.black45),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      content = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message.text, style: txtStyle),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(time, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                if (isMe) const SizedBox(width: 6),
                if (isMe)
                  Icon(
                    message.status == MessageStatus.sending
                        ? Icons.access_time
                        : message.status == MessageStatus.failed
                            ? Icons.error_outline
                            : Icons.done_all,
                    size: 14,
                    color: message.status == MessageStatus.failed
                        ? Colors.redAccent
                        : (message.status == MessageStatus.read ? Colors.blue : Colors.black45),
                  ),
                if (isMe) const SizedBox(width: 4),
                if (isMe)
                  Text(
                    message.status == MessageStatus.sending
                        ? 'Sending'
                        : message.status == MessageStatus.failed
                            ? 'Failed'
                            : message.status == MessageStatus.read
                                ? 'Seen'
                                : 'Delivered',
                    style: const TextStyle(fontSize: 10, color: Colors.black54),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    final bubbleContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message.replyToText != null && message.replyToText!.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(left: 6, right: 6, top: 6, bottom: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black12.withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              message.replyToText!,
              style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.black87),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        content,
      ],
    );

    final bubble = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(color: bg, borderRadius: radius),
          child: bubbleContent,
        ),
        if (message.reaction != null && message.reaction!.isNotEmpty)
          Positioned(
            right: isMe ? 6 : null,
            left: isMe ? null : 6,
            bottom: -10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
              ),
              child: Text(message.reaction!, style: const TextStyle(fontSize: 12)),
            ),
          ),
      ],
    );

    Widget wrappedBubble = GestureDetector(onLongPress: onLongPress, child: bubble);

    if (isMe) {
      return Row(mainAxisAlignment: MainAxisAlignment.end, children: [wrappedBubble]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const CircleAvatar(radius: 12, child: Icon(Icons.person, size: 14)),
        const SizedBox(width: 8),
        wrappedBubble,
        const Spacer(),
      ],
    );
  }
}