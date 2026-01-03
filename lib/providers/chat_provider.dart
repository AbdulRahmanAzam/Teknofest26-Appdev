import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/chat_message.dart';
import '../models/expense.dart';
import '../services/groq_service.dart';

class ChatProvider with ChangeNotifier {
  final GroqService _groqService = GroqService();
  List<ChatMessage> _messages = [];
  bool _isTyping = false;
  String?  _quickInsight;
  bool _isLoadingInsight = false;

  List<ChatMessage> get messages => _messages;
  bool get isTyping => _isTyping;
  String? get quickInsight => _quickInsight;
  bool get isLoadingInsight => _isLoadingInsight;

  List<Map<String, String>> get _conversationHistory {
    return _messages
        .where((m) => !m.isLoading)
        .map((m) => {
              'role':  m.isUser ? 'user' : 'assistant',
              'content': m.content,
            })
        .toList();
  }

  Future<void> sendMessage(String content, List<Expense> expenses, double budget, double totalSpent) async {
    if (content.trim().isEmpty) return;

    final userMessage = ChatMessage(content: content. trim(), isUser: true);
    _messages.add(userMessage);
    _isTyping = true;
    notifyListeners();

    try {
      final response = await _groqService. getAdvice(
        userMessage: content,
        expenses: expenses,
        budget: budget,
        totalSpent: totalSpent,
        conversationHistory: _conversationHistory. take(10).toList(),
      );

      final botMessage = ChatMessage(content: response, isUser: false);
      _messages.add(botMessage);
    } catch (e) {
      final errorMessage = ChatMessage(
        content: '😅 Oops! Something went wrong. Try again?',
        isUser:  false,
      );
      _messages.add(errorMessage);
    }

    _isTyping = false;
    notifyListeners();
  }

  Future<void> loadQuickInsight(List<Expense> expenses, double budget, double totalSpent) async {
    _isLoadingInsight = true;
    notifyListeners();

    try {
      _quickInsight = await _groqService.getQuickInsight(expenses, budget, totalSpent);
    } catch (e) {
      _quickInsight = '💡 Track your expenses to get personalized insights!';
    }

    _isLoadingInsight = false;
    notifyListeners();
  }

  void clearChat() {
    _messages.clear();
    notifyListeners();
  }

  void addWelcomeMessage() {
    if (_messages.isEmpty) {
      _messages.add(ChatMessage(
        content: '''Hey bestie! 👋 I'm Penny, your personal finance buddy! 💰

I've been looking at your spending data and I'm here to help you: 

• 📊 Understand where your money goes
• 💡 Find sneaky ways to save
• 🎯 Stay on track with your budget
• 🔥 Crush your financial goals

Ask me anything!  Like: 
"Where am I overspending?"
"How can I save on food?"
"Am I doing okay this month?"

Let's get your money right! 💪''',
        isUser: false,
      ));
      notifyListeners();
    }
  }
}
