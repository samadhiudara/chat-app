import 'dart:async';
import 'package:bloc/bloc.dart';
import '../../repositories/chat_repository.dart';
import '../../models/message.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository repository;
  late final StreamSubscription<Message> _sub;

  ChatBloc({required this.repository}) : super(const ChatState()) {
    on<LoadChat>(_onLoad);
    on<SendMessageEvent>(_onSend);
    on<IncomingMessageEvent>(_onIncoming);
    on<DeleteMessageEvent>(_onDelete);
    on<SendImageEvent>(_onSendImage);
    on<ReactToMessageEvent>(_onReact);

    _sub = repository.messagesStream.listen((message) {
      add(IncomingMessageEvent(message));
    });
  }

  Future<void> _onLoad(LoadChat event, Emitter<ChatState> emit) async {
    emit(state.copyWith(status: ChatStatus.loading));
    try {
      final msgs = await repository.fetchInitialMessages();
      emit(state.copyWith(status: ChatStatus.success, messages: msgs));
    } catch (_) {
      emit(state.copyWith(status: ChatStatus.failure));
    }
  }

  Future<void> _onSend(SendMessageEvent event, Emitter<ChatState> emit) async {
// optimistic update: add message with sending status
    final temp = await repository.sendMessage(senderId: event.senderId, text: event.text, replyToText: event.replyToText);

    final updatedMessages = List<Message>.from(state.messages)..add(temp);
    emit(state.copyWith(messages: updatedMessages, status: ChatStatus.success, isTyping: true));

    // after a short delay, mark as delivered
    Future.delayed(const Duration(milliseconds: 400), () {
      final idx = state.messages.indexWhere((m) => m.id == temp.id);
      if (idx != -1) {
        final copy = List<Message>.from(state.messages);
        copy[idx] = copy[idx].copyWith(status: MessageStatus.delivered);
        emit(state.copyWith(messages: copy));
      }
    });
  }

  void _onIncoming(IncomingMessageEvent event, Emitter<ChatState> emit) {
    // mark last user message as read
    final copy = List<Message>.from(state.messages);
    for (int i = copy.length - 1; i >= 0; i--) {
      final m = copy[i];
      if (m.senderId != 'bot') {
        copy[i] = m.copyWith(status: MessageStatus.read);
        break;
      }
    }
    copy.add(event.message);
    emit(state.copyWith(messages: copy, isTyping: false));
  }

  void _onDelete(DeleteMessageEvent event, Emitter<ChatState> emit) {
    repository.deleteMessage(event.id);
    final updated = List<Message>.from(state.messages)..removeWhere((m) => m.id == event.id);
    emit(state.copyWith(messages: updated));
  }

  Future<void> _onSendImage(SendImageEvent event, Emitter<ChatState> emit) async {
    final temp = await repository.sendImage(senderId: event.senderId, imagePath: event.imagePath);
    final updatedMessages = List<Message>.from(state.messages)..add(temp);
    emit(state.copyWith(messages: updatedMessages, status: ChatStatus.success, isTyping: true));
  }

  void _onReact(ReactToMessageEvent event, Emitter<ChatState> emit) {
    final copy = List<Message>.from(state.messages);
    final idx = copy.indexWhere((m) => m.id == event.messageId);
    if (idx != -1) {
      copy[idx] = copy[idx].copyWith(reaction: event.emoji);
      emit(state.copyWith(messages: copy));
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    repository.dispose();
    return super.close();
  }
}