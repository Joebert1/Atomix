import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../services/helper_service.dart';

class HelperController extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  int _hintLevel = 1;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  int get hintLevel => _hintLevel;

  void setHintLevel(int level) {
    _hintLevel = level;
    notifyListeners();
  }

  void sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    // We add messages to the beginning so that ListView with reverse:true shows newest at bottom
    _messages.insert(0, ChatMessage(text: trimmed, isUser: true));
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final responseText = HelperService.processQuery(
      trimmed,
      hintLevel: _hintLevel,
    );

    _messages.insert(0, ChatMessage(text: responseText, isUser: false));
    _isLoading = false;
    notifyListeners();
  }

  void addGreeting() {
    if (_messages.isEmpty) {
      _messages.insert(
        0,
        ChatMessage(
          text:
              "Hi! What do you want to know about chemical equations?\n\nTap a suggested question or type your own below.",
          isUser: false,
        ),
      );
      notifyListeners();
    }
  }
}
