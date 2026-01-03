import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';

class MonthSelector extends StatelessWidget {
  const MonthSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final selectedMonth = provider.selectedMonth;
        
        return Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {
                  provider.setSelectedMonth(DateTime(
                    selectedMonth.year,
                    selectedMonth.month - 1,
                  ));
                },
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              GestureDetector(
                onTap: () => _showMonthPicker(context, provider),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize:  MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        size: 18.sp,
                        color: theme.colorScheme.primary,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${months[selectedMonth.month - 1]} ${selectedMonth.year}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  final now = DateTime.now();
                  if (selectedMonth.year < now.year ||
                      (selectedMonth.year == now.year && selectedMonth. month < now.month)) {
                    provider.setSelectedMonth(DateTime(
                      selectedMonth. year,
                      selectedMonth. month + 1,
                    ));
                  }
                },
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMonthPicker(BuildContext context, ExpenseProvider provider) {
    showModalBottomSheet(
      context:  context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Month',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight. bold,
                ),
              ),
              SizedBox(height: 16.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: List.generate(12, (index) {
                  final month = index + 1;
                  final months = [
                    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
                  ];
                  return ChoiceChip(
                    label: Text(months[index]),
                    selected: provider.selectedMonth. month == month,
                    onSelected: (_) {
                      provider.setSelectedMonth(DateTime(
                        provider.selectedMonth.year,
                        month,
                      ));
                      Navigator.pop(context);
                    },
                  );
                }),
              ),
              SizedBox(height: 16.h),
            ],
          ),
        );
      },
    );
  }
}
