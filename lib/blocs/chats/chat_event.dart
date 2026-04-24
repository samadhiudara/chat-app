import 'package:equatable/equatable.dart';
import '../../models/message.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ReactToMessageEvent extends ChatEvent {
  final String messageId;
  final String? emoji;

  const ReactToMessageEvent({required this.messageId, this.emoji});

  @override
  List<Object?> get props => [messageId, emoji];
}

class SendImageEvent extends ChatEvent {
  final String senderId;
  final String imagePath;

  const SendImageEvent({required this.senderId, required this.imagePath});

  @override
  List<Object?> get props => [senderId, imagePath];
}

class LoadChat extends ChatEvent {}

class SendMessageEvent extends ChatEvent {
  final String senderId;
  final String text;
  final String? replyToText;

  const SendMessageEvent({required this.senderId, required this.text, this.replyToText});

  @override
  List<Object?> get props => [senderId, text, replyToText];
}

class IncomingMessageEvent extends ChatEvent {
  final Message message;

  const IncomingMessageEvent(this.message);

  @override
  List<Object?> get props => [message];
}

class DeleteMessageEvent extends ChatEvent {
  final String id;

  const DeleteMessageEvent(this.id);

  @override
  List<Object?> get props => [id];
}