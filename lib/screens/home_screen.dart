import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hackathon/screens/chat_screen.dart';
import 'package:hackathon/widgets/ai_insight_card.dart';
import 'package:hackathon/widgets/chat_bubble.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../providers/budget_provider.dart';
import '../providers/theme_provider.dart';
import 'add_expense_screen.dart';
import 'budget_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0f0f1e) : const Color(0xFFF5F6FA),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _HomeTab(),
          StatsScreen(),
          BudgetScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(theme, isDark),
      
    );
  }

  Widget _buildBottomNav(ThemeData theme, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ?  const Color(0xFF1a1a2e) : Colors.white,
        boxShadow:  [
          BoxShadow(
            color: Colors.black. withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child:  Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, 'Home', isDark),
              _buildNavItem(1, Icons.pie_chart_rounded, 'Stats', isDark),
              _buildNavItem(2, Icons.account_balance_wallet_rounded, 'Budget', isDark),
            ],
          ),
          
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, bool isDark) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _currentIndex = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 20.w : 16.w,
          vertical: 10.h,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF667eea).withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFF667eea)
                  : isDark
                      ? Colors.white54
                      : Colors.black45,
              size: 22.sp,
            ),
            if (isSelected) ...[
              SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  color: const Color(0xFF667eea),
                  fontWeight: FontWeight.w600,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer2<ExpenseProvider, BudgetProvider>(
      builder: (context, expenseProvider, budgetProvider, _) {
        final totalExpenses = expenseProvider.totalExpenses;
        final remaining = budgetProvider.getRemainingBudget(totalExpenses);
        final isOverBudget = budgetProvider.isOverBudget(totalExpenses);
        final hasBudget = budgetProvider. monthlyBudget > 0;
        final hasExpenses = expenseProvider.expenses.isNotEmpty;

        return SafeArea(
          child: Column(
            children: [
              // Fixed Header
              _buildHeader(context, isDark, expenseProvider),

              // Scrollable Content
              Expanded(
                child: hasExpenses
                    ? ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.zero,
                        children: [
                          // Summary Card
                          _buildSummaryCard(
                            context,
                            isDark,
                            totalExpenses,
                            remaining,
                            isOverBudget,
                            hasBudget,
                            budgetProvider. monthlyBudget,
                          ),

                          // Quick Categories
                          _buildQuickCategories(context, isDark, expenseProvider),
                          const AiInsightCard(),
                          // Transactions Header
                          _buildTransactionsHeader(context, isDark),

                          // Transactions List
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                            itemCount: expenseProvider.expenses.length,
                            itemBuilder: (context, index) {
                              final expense = expenseProvider.expenses[index];
                              return _buildExpenseItem(
                                context,
                                isDark,
                                expense,
                                expenseProvider,
                              );
                            },
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          // Summary Card even when empty
                          _buildSummaryCard(
                            context,
                            isDark,
                            totalExpenses,
                            remaining,
                            isOverBudget,
                            hasBudget,
                            budgetProvider.monthlyBudget,
                          ),
                          // Empty State
                          Expanded(
                            child: _buildEmptyState(context, isDark),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark, ExpenseProvider provider) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello!  👋',
                  style:  TextStyle(
                    fontSize:  13.sp,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
                SizedBox(height: 2.h),
                GestureDetector(
                  onTap: () => _showMonthPicker(context, provider),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          '${months[provider.selectedMonth. month - 1]} ${provider. selectedMonth.year}',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: const Color(0xFF667eea),
                        size: 22.sp,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildHeaderButton(
            context,
            isDark,
            context.watch<ThemeProvider>().isDarkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            () => context.read<ThemeProvider>().toggleTheme(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton(
    BuildContext context,
    bool isDark,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1a1a2e) : Colors.white,
          borderRadius: BorderRadius. circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors. black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          color:  isDark ? Colors.white70 : Colors.black54,
          size: 20.sp,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    bool isDark,
    double totalExpenses,
    double remaining,
    bool isOverBudget,
    bool hasBudget,
    double monthlyBudget,
  ) {
    return Container(
      margin: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isOverBudget
              ? [const Color(0xFFFF6B6B), const Color(0xFFEE5A5A)]
              : [const Color(0xFF667eea), const Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius:  BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: (isOverBudget ?  const Color(0xFFEE5A5A) : const Color(0xFF667eea))
                .withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment. start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isOverBudget ? '⚠️ Over Budget' : 'Total Spent',
                style: TextStyle(
                  color: Colors.white. withOpacity(0.9),
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (hasBudget)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Text(
                    '${((totalExpenses / monthlyBudget) * 100).clamp(0, 999).toStringAsFixed(0)}%',
                    style:  TextStyle(
                      color:  Colors.white,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            '\$${totalExpenses.toStringAsFixed(2)}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34.sp,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
          if (hasBudget) ...[
            SizedBox(height: 4.h),
            Text(
              isOverBudget
                  ? '\$${remaining.abs().toStringAsFixed(2)} over budget'
                  : '\$${remaining.toStringAsFixed(2)} remaining',
              style: TextStyle(
                color: Colors.white. withOpacity(0.85),
                fontSize: 13.sp,
              ),
            ),
            SizedBox(height: 12.h),
            Stack(
              children: [
                Container(
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(2.5.r),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: (totalExpenses / monthlyBudget).clamp(0.0, 1.0),
                  child: Container(
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2.5.r),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            SizedBox(height: 6.h),
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: Colors.white.withOpacity(0.8),
                  size: 14.sp,
                ),
                SizedBox(width: 6.w),
                Text(
                  'Set a budget to track progress',
                  style: TextStyle(
                    color: Colors. white.withOpacity(0.8),
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickCategories(
    BuildContext context,
    bool isDark,
    ExpenseProvider provider,
  ) {
    final categoryTotals = provider.categoryTotals;
    final totalExpenses = provider.totalExpenses;

    final sortedCategories = Category.values
        .where((c) => (categoryTotals[c] ?? 0) > 0)
        .toList()
      ..sort((a, b) => (categoryTotals[b] ??  0).compareTo(categoryTotals[a] ?? 0));

    if (sortedCategories.isEmpty) return const SizedBox. shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Text(
            'Spending Overview',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: isDark ?  Colors.white : Colors.black87,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 90.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: sortedCategories.length,
            itemBuilder: (context, index) {
              final category = sortedCategories[index];
              final amount = categoryTotals[category] ?? 0;
              final percentage = totalExpenses > 0 ? (amount / totalExpenses * 100) : 0;

              return Container(
                width: 100.w,
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1a1a2e) : Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color:  Colors.black.withOpacity(isDark ? 0.2 : 0.04),
                      blurRadius:  8,
                      offset:  const Offset(0, 2),
                    ),
                  ],
                ),
                child:  Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment:  MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          category.icon,
                          style: TextStyle(fontSize: 18.sp),
                        ),
                        Text(
                          '${percentage.toStringAsFixed(0)}%',
                          style:  TextStyle(
                            fontSize:  10.sp,
                            fontWeight: FontWeight.w600,
                            color: _getCategoryColor(category),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      '\$${amount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      category.displayName,
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: isDark ? Colors.white54 : Colors.black45,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SizedBox(height: 20.h),
      ],
    );
  }

  Widget _buildTransactionsHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Recent Transactions',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white :  Colors.black87,
            ),
          ),
          // Add Expense Button
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const AddExpenseScreen(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position:  Tween<Offset>(
                        begin:  const Offset(0, 1),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve:  Curves.easeOutCubic,
                      )),
                      child: child,
                    );
                  },
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                borderRadius: BorderRadius. circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color:  const Color(0xFF667eea).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons. add_rounded,
                    color: Colors.white,
                    size: 18.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Add',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseItem(
    BuildContext context,
    bool isDark,
    Expense expense,
    ExpenseProvider provider,
  ) {
    return Dismissible(
      key: Key(expense.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _showDeleteDialog(context),
      onDismissed: (_) => provider.deleteExpense(expense.id),
      background: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
          color: Colors.red. shade400,
          borderRadius: BorderRadius.circular(16.r),
        ),
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        child: Icon(
          Icons.delete_rounded,
          color: Colors.white,
          size: 22.sp,
        ),
      ),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddExpenseScreen(expense: expense),
          ),
        ),
        child: Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1a1a2e) : Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow:  [
              BoxShadow(
                color: Colors.black. withOpacity(isDark ? 0.2 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Category Icon
              Container(
                width: 46.w,
                height: 46.w,
                decoration: BoxDecoration(
                  color: _getCategoryColor(expense. category).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: Text(
                    expense.category. icon,
                    style: TextStyle(fontSize: 22.sp),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      expense.title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${expense.category.displayName} • ${_formatDate(expense.date)}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: isDark ? Colors.white54 : Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
              // Amount
              Text(
                '-\$${expense.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child:  Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100.w,
              height: 100.w,
              decoration: BoxDecoration(
                color:  isDark
                    ? const Color(0xFF1a1a2e)
                    : const Color(0xFFF0F0F5),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '💸',
                  style: TextStyle(fontSize: 44.sp),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'No expenses yet',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: isDark ?  Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Start tracking your spending\nby adding your first expense',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: isDark ? Colors.white54 :  Colors.black45,
                height: 1.4,
              ),
            ),
            SizedBox(height: 24.h),
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                Navigator. push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 14.h),
                decoration: BoxDecoration(
                  gradient:  const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  ),
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF667eea).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child:  Row(
                  mainAxisSize:  MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'Add Expense',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMonthPicker(BuildContext context, ExpenseProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1a1a2e) : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Select Month',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              SizedBox(height:  16.h),
              Wrap(
                spacing: 8.w,
                runSpacing:  8.h,
                children: List.generate(12, (index) {
                  final month = index + 1;
                  final isSelected = provider.selectedMonth. month == month;
                  return GestureDetector(
                    onTap: () {
                      provider.setSelectedMonth(DateTime(
                        provider.selectedMonth.year,
                        month,
                      ));
                      Navigator.pop(context);
                    },
                    child: AnimatedContainer(
                      duration:  const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                              )
                            : null,
                        color: isSelected
                            ? null
                            : isDark
                                ? const Color(0xFF252540)
                                : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        months[index],
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : isDark
                                  ?  Colors.white70
                                  : Colors.black87,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _showDeleteDialog(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return await showDialog<bool>(
          context: context,
          builder:  (context) => AlertDialog(
            backgroundColor: isDark ? const Color(0xFF1a1a2e) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius:  BorderRadius.circular(18.r),
            ),
            title: Text(
              'Delete Expense',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17.sp,
                color: isDark ? Colors.white : Colors. black87,
              ),
            ),
            content: Text(
              'Are you sure you want to delete this expense?',
              style: TextStyle(
                fontSize:  14.sp,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade400,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today';
    }
    if (date.year == now.year &&
        date.month == now. month &&
        date.day == now.day - 1) {
      return 'Yesterday';
    }
    return '${date.day}/${date. month}/${date.year}';
  }

  Color _getCategoryColor(Category category) {
    switch (category) {
      case Category.food:
        return Colors.orange;
      case Category.transport:
        return Colors.blue;
      case Category.education:
        return Colors.green;
      case Category.entertainment:
        return Colors.purple;
      case Category.other:
        return Colors.grey;
    }
  }
}