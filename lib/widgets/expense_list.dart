import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../screens/add_expense_screen.dart';

class ExpenseList extends StatelessWidget {
  const ExpenseList({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final expenses = provider.expenses;

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 100.h),
          itemCount: expenses.length,
          itemBuilder: (context, index) {
            final expense = expenses[index];
            return Dismissible(
              key: Key(expense.id),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) => _showDeleteDialog(context),
              onDismissed: (_) => provider.deleteExpense(expense.id),
              background: Container(
                margin: EdgeInsets.only(bottom: 8.h),
                decoration: BoxDecoration(
                  color:  Colors.red,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                alignment: Alignment.centerRight,
                padding: EdgeInsets.only(right: 20.w),
                child: const Icon(Icons.delete_rounded, color: Colors.white),
              ),
              child: Card(
                margin: EdgeInsets.only(bottom: 8.h),
                child: ListTile(
                  contentPadding: EdgeInsets. symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  leading: Container(
                    width: 48.w,
                    height: 48.w,
                    decoration: BoxDecoration(
                      color: 
                          _getCategoryColor(expense.category).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Center(
                      child: Text(
                        expense.category.icon,
                        style: TextStyle(fontSize: 24.sp),
                      ),
                    ),
                  ),
                  title: Text(
                    expense.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15.sp,
                    ),
                  ),
                  subtitle:  Text(
                    '${expense.category.displayName} • ${_formatDate(expense.date)}',
                    style: TextStyle(
                      color: theme.colorScheme.outline,
                      fontSize: 12.sp,
                    ),
                  ),
                  trailing: Text(
                    '-\$${expense.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight. bold,
                      fontSize: 16.sp,
                      color: Colors.red. shade400,
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddExpenseScreen(expense: expense),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _showDeleteDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder:  (context) => AlertDialog(
            title: const Text('Delete Expense'),
            content: 
                const Text('Are you sure you want to delete this expense?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed:  () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day - 1) {
      return 'Yesterday';
    }
    return '${date.day}/${date.month}/${date. year}';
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
        return Colors. purple;
      case Category.other:
        return Colors.grey;
    }
  }
}