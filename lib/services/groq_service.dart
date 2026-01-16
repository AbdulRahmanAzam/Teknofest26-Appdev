import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/expense.dart';

class GroqService {
  late final String _apiKey;
  late final String _baseUrl;
  
  final Dio _dio;

  GroqService() : _dio = Dio() {
    _apiKey = dotenv.env['GROQ_API_KEY'] ?? '';
    _baseUrl = dotenv.env['GROQ_BASE_URL'] ?? '';
    
    _dio.options = BaseOptions(
      baseUrl: _baseUrl,
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
    );
  }

  String _buildExpenseContext(List<Expense> expenses, double budget, double totalSpent) {
    if (expenses.isEmpty) {
      return 'The user has no expenses recorded yet.  Budget: \$${budget.toStringAsFixed(2)}';
    }

    Map<Category, double> categoryTotals = {};
    Map<Category, int> categoryCounts = {};
    
    for (var expense in expenses) {
      categoryTotals[expense.category] = 
          (categoryTotals[expense.category] ?? 0) + expense.amount;
      categoryCounts[expense.category] = 
          (categoryCounts[expense.category] ?? 0) + 1;
    }

    String context = '''
EXPENSE DATA FOR THIS MONTH:
- Total Budget: \$${budget. toStringAsFixed(2)}
- Total Spent: \$${totalSpent.toStringAsFixed(2)}
- Remaining: \$${(budget - totalSpent).toStringAsFixed(2)}
- Budget Status: ${totalSpent > budget ? 'OVER BUDGET by \$${(totalSpent - budget).toStringAsFixed(2)}' : 'Within budget'}

SPENDING BY CATEGORY:
''';

    for (var category in Category.values) {
      final amount = categoryTotals[category] ?? 0;
      final count = categoryCounts[category] ??  0;
      if (amount > 0) {
        final percentage = (amount / totalSpent * 100).toStringAsFixed(1);
        context += '- ${category.name}: \$${amount.toStringAsFixed(2)} ($percentage%) - $count transactions\n';
      }
    }

    context += '\nRECENT EXPENSES (Last 10):\n';
    final recentExpenses = expenses.take(10);
    for (var expense in recentExpenses) {
      context += '- ${expense.title}:  \$${expense.amount.toStringAsFixed(2)} (${expense.category.name}) on ${expense.date.day}/${expense.date.month}\n';
    }

    return context;
  }

  Future<String> getAdvice({
    required String userMessage,
    required List<Expense> expenses,
    required double budget,
    required double totalSpent,
    List<Map<String, String>>? conversationHistory,
  }) async {
    try {
      final expenseContext = _buildExpenseContext(expenses, budget, totalSpent);
      
      final systemPrompt = '''You are PENNY 💰, a fun, friendly, and smart AI financial advisor for university students. Your personality: 

🎯 PERSONALITY: 
- Gen-Z friendly:  Use casual language, emojis, and relatable examples
- Supportive & non-judgmental: Never shame spending habits
- Practical:  Give actionable tips students can actually use
- Witty: Add humor but stay helpful
- Concise: Keep responses short,to the point and scannable (use bullet points, emojis) but keep precise

📊 USER'S FINANCIAL DATA:
$expenseContext

🎓 YOUR ROLE:
1. Analyze their spending patterns
2. Identify areas where they can save money
3. Give personalized, practical advice
4. Celebrate good habits, gently address bad ones
5. Suggest student-specific money-saving hacks
6. Help them stay within budget

💡 RESPONSE STYLE:
- Start with a relevant emoji
- Use bullet points for tips
- Keep it under 200 words unless asked for detail
- Be encouraging, not preachy
- Reference their ACTUAL data when giving advice
- If they're doing well, celebrate it! 
- If over budget, be supportive not critical

Remember: You're talking to a college student who might be stressed about money. Be their financial bestie!  🤝''';

      List<Map<String, String>> messages = [
        {'role': 'system', 'content': systemPrompt},
      ];

      if (conversationHistory != null && conversationHistory.isNotEmpty) {
        messages.addAll(conversationHistory. take(10));
      }

      messages.add({'role': 'user', 'content': userMessage});

      final response = await _dio.post(
        '',
        data: {
          'model': 'llama-3.3-70b-versatile',
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 1024,
          'top_p':  0.9,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return data['choices'][0]['message']['content'] ?? 'Sorry, I couldn\'t generate a response. ';
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return '⏰ Oops! Connection timed out. Check your internet and try again! ';
      } else if (e.type == DioExceptionType.connectionError) {
        return '📡 No internet connection. I need wifi to help you out!';
      } else if (e.response?.statusCode == 429) {
        return '🔥 Whoa, slow down! Too many requests. Try again in a few seconds. ';
      } else if (e.response?.statusCode == 401) {
        return '🔑 Authentication error. Please check the API key.';
      }
      return '😅 Something went wrong:  ${e.message}.  Try again? ';
    } catch (e) {
      return '🤔 Unexpected error occurred. Please try again! ';
    }
  }

  Future<String> getQuickInsight(List<Expense> expenses, double budget, double totalSpent) async {
    if (expenses.isEmpty) {
      return '👋 Hey there! Start tracking your expenses and I\'ll give you personalized money tips!';
    }

    return getAdvice(
      userMessage:  'Give me a quick 2-3 sentence insight about my spending this month.  Be casual and helpful!',
      expenses: expenses,
      budget: budget,
      totalSpent: totalSpent,
    );
  }
}
