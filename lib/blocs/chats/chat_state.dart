import 'package:equatable/equatable.dart';
import '../../models/message.dart';

enum ChatStatus { initial, loading, success, failure }

class ChatState extends Equatable {
  final ChatStatus status;
  final List<Message> messages;
  final bool isTyping;

  const ChatState({this.status = ChatStatus.initial, this.messages = const [], this.isTyping = false});

  ChatState copyWith({ChatStatus? status, List<Message>? messages, bool? isTyping}) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
    );
  }

  @override
  List<Object?> get props => [status, messages, isTyping];
}