import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../providers/expense_provider.dart';

class BudgetCard extends StatelessWidget {
  const BudgetCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer2<BudgetProvider, ExpenseProvider>(
      builder: (context, budgetProvider, expenseProvider, _) {
        final totalExpenses = expenseProvider. totalExpenses;
        final remaining = budgetProvider.getRemainingBudget(totalExpenses);
        final isOverBudget = budgetProvider.isOverBudget(totalExpenses);
        final hasBudget = budgetProvider.monthlyBudget > 0;
        final progress = hasBudget
            ? (totalExpenses / budgetProvider.monthlyBudget).clamp(0.0, 1.0)
            : 0.0;

        // Define gradient colors based on state and theme
        List<Color> gradientColors;
        Color shadowColor;

        if (isOverBudget) {
          // Over budget - Red gradient (same for both themes)
          gradientColors = [
            const Color(0xFFFF6B6B),
            const Color(0xFFEE5A5A),
            const Color(0xFFDC3545),
          ];
          shadowColor = const Color(0xFFDC3545);
        } else if (isDark) {
          // Dark mode - Purple/Blue gradient
          gradientColors = [
            const Color(0xFF667eea),
            const Color(0xFF764ba2),
            const Color(0xFF6B5B95),
          ];
          shadowColor = const Color(0xFF667eea);
        } else {
          // Light mode - Vibrant purple gradient
          gradientColors = [
            const Color(0xFF7C3AED),
            const Color(0xFF8B5CF6),
            const Color(0xFFA78BFA),
          ];
          shadowColor = const Color(0xFF7C3AED);
        }

        return Container(
          margin:  EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: shadowColor. withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
                spreadRadius: 0,
              ),
              if (isDark)
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: Stack(
              children: [
                // Background Pattern
                Positioned(
                  right: -30. w,
                  top: -30.h,
                  child: Container(
                    width:  150.w,
                    height: 150.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
                Positioned(
                  left: -20.w,
                  bottom: -40.h,
                  child: Container(
                    width: 100.w,
                    height: 100.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.08),
                    ),
                  ),
                ),

                // Content
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment. spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius. circular(10.r),
                                ),
                                child: Icon(
                                  isOverBudget
                                      ? Icons.warning_rounded
                                      : Icons.account_balance_wallet_rounded,
                                  color: Colors.white,
                                  size: 18.sp,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Text(
                                isOverBudget
                                    ? '⚠️ Over Budget!'
                                    : 'Monthly Summary',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              hasBudget
                                  ? 'Budget: \$${budgetProvider.monthlyBudget.toStringAsFixed(0)}'
                                  : 'No Budget Set',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20.h),

                      // Main Content
                      Row(
                        mainAxisAlignment:  MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Total Spent
                          Expanded(
                            child: Column(
                              crossAxisAlignment:  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Spent',
                                  style:  TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '\$${totalExpenses.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 32.sp,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Remaining / Overspent
                          if (hasBudget)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 10.h,
                              ),
                              decoration: BoxDecoration(
                                color: isOverBudget
                                    ? Colors.white.withOpacity(0.25)
                                    : Colors. white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isOverBudget
                                            ? Icons.trending_up_rounded
                                            : Icons.trending_down_rounded,
                                        color: Colors.white. withOpacity(0.9),
                                        size: 14.sp,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        isOverBudget ?  'Overspent' : 'Remaining',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    '\$${remaining.abs().toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color:  Colors.white,
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),

                      // Progress Bar
                      if (hasBudget) ...[
                        SizedBox(height: 18.h),
                        Column(
                          children: [
                            Row(
                              mainAxisAlignment:  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${(progress * 100).toStringAsFixed(0)}% used',
                                  style: TextStyle(
                                    color:  Colors.white.withOpacity(0.8),
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '${((1 - progress) * 100).clamp(0, 100).toStringAsFixed(0)}% left',
                                  style: TextStyle(
                                    color:  Colors.white. withOpacity(0.8),
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Stack(
                              children: [
                                // Background
                                Container(
                                  height: 8.h,
                                  decoration: BoxDecoration(
                                    color: Colors. white.withOpacity(0.25),
                                    borderRadius:  BorderRadius.circular(4.r),
                                  ),
                                ),
                                // Progress
                                FractionallySizedBox(
                                  widthFactor: progress,
                                  child: Container(
                                    height: 8.h,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white. withOpacity(0.5),
                                          blurRadius: 6,
                                          offset: const Offset(0, 0),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],

                      // No Budget Hint
                      if (! hasBudget) ...[
                        SizedBox(height:  12.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color:  Colors.white. withOpacity(0.9),
                                size: 16.sp,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Set a budget to track your spending',
                                style: TextStyle(
                                  color: Colors. white. withOpacity(0.9),
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}