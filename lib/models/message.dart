import 'package:equatable/equatable.dart';

enum MessageStatus { sending, sent, delivered, read, failed }

class Message extends Equatable {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final MessageStatus status;
  final String? imagePath;
  final String? replyToText;
  final String? reaction;

  const Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.imagePath,
    this.replyToText,
    this.reaction,
  });

  Message copyWith({
    String? id,
    String? senderId,
    String? text,
    DateTime? timestamp,
    MessageStatus? status,
    String? imagePath,
    String? replyToText,
    String? reaction,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      imagePath: imagePath ?? this.imagePath,
      replyToText: replyToText ?? this.replyToText,
      reaction: reaction ?? this.reaction,
    );
  }

  @override
  List<Object?> get props => [id, senderId, text, timestamp, status, imagePath, replyToText, reaction];

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderId': senderId,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
        'imagePath': imagePath,
        'replyToText': replyToText,
        'reaction': reaction,
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        senderId: json['senderId'] as String,
        text: json['text'] as String? ?? '',
        timestamp: DateTime.parse(json['timestamp'] as String),
        status: MessageStatus.values.firstWhere(
          (e) => e.name == (json['status'] as String? ?? 'sent'),
          orElse: () => MessageStatus.sent,
        ),
        imagePath: json['imagePath'] as String?,
        replyToText: json['replyToText'] as String?,
        reaction: json['reaction'] as String?,
      );
}