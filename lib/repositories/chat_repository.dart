import 'dart:async';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message.dart';

class ChatRepository {
  final Uuid _uuid = const Uuid();
  final StreamController<Message> _controller = StreamController<Message>.broadcast();
  final List<Message> _messages = [];

  /// Subscribe to incoming messages (simulated remote messages)
  Stream<Message> get messagesStream => _controller.stream;

  ChatRepository() {
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('messages');
      if (raw != null) {
        final List list = jsonDecode(raw) as List;
        _messages
          ..clear()
          ..addAll(list.map((e) => Message.fromJson(e as Map<String, dynamic>)));
      }
    } catch (_) {
      // ignore storage errors
    }
  }

  Future<void> _saveMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(_messages.map((m) => m.toJson()).toList());
      await prefs.setString('messages', raw);
    } catch (_) {
      // ignore storage errors
    }
  }

  Future<List<Message>> fetchInitialMessages() async {
    // simulate network delay
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_messages);
  }

  String _autoReply(String text) {
    final lower = text.toLowerCase().trim();
    if (lower.contains('how are you')) return "I'm fine, how are you?";
    if (lower.contains('your name')) return "I'm ConverseBot.";
    if (lower.contains('time')) return "It's ${DateFormat('h:mm a').format(DateTime.now())}.";
    if (lower.contains('date')) return "Today is ${DateFormat('EEE, MMM d, y').format(DateTime.now())}.";
    if (lower.contains('thank')) return "You're welcome!";
    if (lower.contains('bye') || lower.contains('goodbye')) return "Goodbye! Have a great day.";
    if (lower.contains('weather')) return "I can't check the weather yet, but I can chat!";
    if (lower.contains('help')) return "Try asking about time, date, or just say hi!";
    if (lower.endsWith('?')) return "Interesting question: $text";
    return 'Echo: $text';
  }

  Future<Message> sendMessage({required String senderId, required String text, String? replyToText}) async {
    final msg = Message(
      id: _uuid.v4(),
      senderId: senderId,
      text: text,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
      replyToText: replyToText,
    );

    // add local copy immediately
    _messages.add(msg);
    await _saveMessages();

    // simulate network latency and success/failure
    await Future.delayed(const Duration(milliseconds: 700));
    final success = true; // flip to false to simulate failure

    final updated = msg.copyWith(status: success ? MessageStatus.sent : MessageStatus.failed);
    // replace in list
    final idx = _messages.indexWhere((m) => m.id == msg.id);
    if (idx != -1) _messages[idx] = updated;
    await _saveMessages();

    // if it's 'remote' echo for other clients
    // simulate remote incoming reply
    Future.delayed(const Duration(milliseconds: 900), () {
      final replyText = _autoReply(text);
      final reply = Message(
        id: _uuid.v4(),
        senderId: 'bot',
        text: replyText,
        timestamp: DateTime.now(),
      );
      _messages.add(reply);
      _controller.add(reply);
      _saveMessages();
    });

    return updated;
  }

  Future<Message> sendImage({required String senderId, required String imagePath}) async {
    final msg = Message(
      id: _uuid.v4(),
      senderId: senderId,
      text: '',
      imagePath: imagePath,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );

    _messages.add(msg);
    await Future.delayed(const Duration(milliseconds: 700));
    final updated = msg.copyWith(status: MessageStatus.sent);
    final idx = _messages.indexWhere((m) => m.id == msg.id);
    if (idx != -1) _messages[idx] = updated;
    await _saveMessages();

    Future.delayed(const Duration(milliseconds: 900), () {
      final reply = Message(
        id: _uuid.v4(),
        senderId: 'bot',
        text: 'Nice photo! 📸',
        timestamp: DateTime.now(),
      );
      _messages.add(reply);
      _controller.add(reply);
      _saveMessages();
    });

    return updated;
  }

  void deleteMessage(String id) {
    _messages.removeWhere((m) => m.id == id);
    _saveMessages();
  }

  void dispose() {
    _controller.close();
  }
}