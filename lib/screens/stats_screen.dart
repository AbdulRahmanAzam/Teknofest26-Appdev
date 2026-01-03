import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/pie_chart_widget.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<ExpenseProvider>(
      builder:  (context, provider, _) {
        final expenses = provider.expenses;
        final totalExpenses = provider.totalExpenses;
        final categoryTotals = provider.categoryTotals;

        if (expenses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  size: 80.sp,
                  color: theme. colorScheme.outline,
                ),
                SizedBox(height: 16.h),
                Text(
                  'No data to display',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: theme.colorScheme.outline,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Add expenses to see statistics',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            // Summary Card
            Card(
              child:  Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    Text(
                      'Total Spent This Month',
                      style: TextStyle(
                        color: theme.colorScheme.outline,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      '\$${totalExpenses.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 36.sp,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      '${expenses.length} transactions',
                      style: TextStyle(
                        color: theme.colorScheme.outline,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Pie Chart
            Card(
              child: Padding(
                padding: EdgeInsets. all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spending by Category',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    SizedBox(
                      height:  200.h,
                      child: PieChartWidget(categoryTotals: categoryTotals),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Category List
            Card(
              child: Padding(
                padding: EdgeInsets. all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Category Breakdown',
                      style:  TextStyle(
                        fontSize:  16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ... Category.values.map((category) {
                      final amount = categoryTotals[category] ?? 0.0;
                      final percentage = totalExpenses > 0
                          ? (amount / totalExpenses * 100)
                          : 0.0;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: Row(
                          children: [
                            Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: BoxDecoration(
                                color: _getCategoryColor(category)
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Center(
                                child:  Text(
                                  category. icon,
                                  style: TextStyle(fontSize: 20.sp),
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category.displayName,
                                    style:  const TextStyle(
                                        fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(height: 4.h),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4.r),
                                    child: LinearProgressIndicator(
                                      value: percentage / 100,
                                      minHeight: 6.h,
                                      backgroundColor: theme
                                          .colorScheme. surfaceContainerHighest,
                                      valueColor: AlwaysStoppedAnimation(
                                        _getCategoryColor(category),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Column(
                              crossAxisAlignment:  CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${amount.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${percentage. toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    color: theme.colorScheme.outline,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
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