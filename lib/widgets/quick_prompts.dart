import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuickPrompts extends StatelessWidget {
  final Function(String) onPromptSelected;

  const QuickPrompts({super. key, required this.onPromptSelected});

  static const List<Map<String, String>> _prompts = [
    {'emoji': '📊', 'text': 'Analyze my spending'},
    {'emoji': '💡', 'text': 'How can I save money?'},
    {'emoji': '🍔', 'text': 'Am I overspending on food?'},
    {'emoji':  '🎯', 'text': 'Am I on track this month?'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
            child: Text(
              '✨ Quick Questions',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ),
          Wrap(
            spacing: 8.w,
            runSpacing:  8.h,
            children: _prompts.map((prompt) {
              return GestureDetector(
                onTap: () => onPromptSelected(prompt['text']!),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF2a2a4a)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF667eea).withOpacity(0.3)
                          : const Color(0xFF667eea).withOpacity(0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius:  8,
                        offset:  const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(prompt['emoji']!, style: TextStyle(fontSize: 14.sp)),
                      SizedBox(width: 6.w),
                      Text(
                        prompt['text']!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: isDark ?  Colors.white70 : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
