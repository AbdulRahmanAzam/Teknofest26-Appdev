import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';

class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder:  (context, provider, _) {
        final categoryTotals = provider.categoryTotals;
        final totalExpenses = provider.totalExpenses;

        if (totalExpenses == 0) return const SizedBox. shrink();

        return SizedBox(
          height: 36.h,
          child: ListView(
            scrollDirection: Axis. horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            children: Category.values. map((category) {
              final amount = categoryTotals[category] ?? 0.0;
              if (amount == 0) return const SizedBox.shrink();

              return Container(
                margin: EdgeInsets.only(right: 8.w),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: _getCategoryColor(category).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: _getCategoryColor(category).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(category.icon, style: TextStyle(fontSize:  14.sp)),
                    SizedBox(width: 4.w),
                    Text(
                      '\$${amount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: _getCategoryColor(category),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Color _getCategoryColor(Category category) {
    switch (category) {
      case Category.food:
        return Colors.orange;
      case Category. transport:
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