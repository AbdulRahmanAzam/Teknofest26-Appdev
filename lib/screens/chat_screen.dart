import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hackathon/widgets/chat_input.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/budget_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/quick_prompts.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent:  _fadeController,
      curve:  Curves.easeIn,
    );
    _fadeController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().addWelcomeMessage();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController. animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _sendMessage(String message) {
    final expenseProvider = context.read<ExpenseProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    
    context.read<ChatProvider>().sendMessage(
      message,
      expenseProvider.expenses,
      budgetProvider.monthlyBudget,
      expenseProvider.totalExpenses,
    );
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness. dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin:  Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    const Color(0xFF1a1a2e),
                    const Color(0xFF16213e),
                    const Color(0xFF0f0f23),
                  ]
                :  [
                    const Color(0xFFf8f9ff),
                    const Color(0xFFf0f4ff),
                    Colors.white,
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, isDark),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Consumer<ChatProvider>(
                    builder: (context, chatProvider, _) {
                      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                      
                      return ListView. builder(
                        controller: _scrollController,
                        padding:  EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                        itemCount: chatProvider.messages. length + (chatProvider.isTyping ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == chatProvider.messages.length && chatProvider.isTyping) {
                            return const TypingIndicator();
                          }
                          return ChatBubble(message: chatProvider.messages[index]);
                        },
                      );
                    },
                  ),
                ),
              ),
              Consumer<ChatProvider>(
                builder:  (context, chatProvider, _) {
                  if (chatProvider.messages.length <= 1) {
                    return QuickPrompts(onPromptSelected: _sendMessage);
                  }
                  return const SizedBox. shrink();
                },
              ),
              ChatInput(onSend: _sendMessage),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding:  EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isDark ? Colors.black26 : Colors.white. withOpacity(0.8),
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.white10 : Colors.black. withOpacity(0.05),
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios_rounded,
              color: isDark ?  Colors.white : Colors.black87,
            ),
          ),
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              ),
              borderRadius: BorderRadius.circular(14.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF667eea).withOpacity(0.3),
                  blurRadius:  12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text('💰', style: TextStyle(fontSize: 22.sp)),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Penny AI',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors. white : Colors.black87,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4ade80),
                        shape:  BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'Online • Your Finance Bestie',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton(
            icon: Icon(
              Icons.more_vert_rounded,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: () => context.read<ChatProvider>().clearChat(),
                child: const Row(
                  children: [
                    Icon(Icons.refresh_rounded, size: 20),
                    SizedBox(width: 12),
                    Text('Clear Chat'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
