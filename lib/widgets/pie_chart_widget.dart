import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:math' as math;
import '../models/expense.dart';

class PieChartWidget extends StatelessWidget {
  final Map<Category, double> categoryTotals;

  const PieChartWidget({super.key, required this.categoryTotals});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness. dark;
    final total = categoryTotals.values. fold(0.0, (sum, val) => sum + val);

    if (total == 0) {
      return Center(
        child: Text(
          'No spending data',
          style: TextStyle(
            color: theme.colorScheme.outline,
          ),
        ),
      );
    }

    final entries =
        categoryTotals.entries.where((e) => e.value > 0).toList();

    return Row(
      children: [
        Expanded(
          child: CustomPaint(
            size: Size(150.w, 150.w),
            painter: PieChartPainter(
              entries:  entries,
              total: total,
              centerColor: isDark ? const Color(0xFF1a1a2e) : Colors.white,
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: entries.map((entry) {
              final percentage = (entry.value / total * 100).toStringAsFixed(1);
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Row(
                  children: [
                    Container(
                      width: 12.w,
                      height: 12.w,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(entry.key),
                        shape: BoxShape. circle,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        entry.key.displayName,
                        style: TextStyle(fontSize: 12.sp),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '$percentage%',
                      style:  TextStyle(
                        fontSize:  12.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor(Category category) {
    switch (category) {
      case Category.food:
        return Colors.orange;
      case Category.transport:
        return Colors.blue;
      case Category. education:
        return Colors.green;
      case Category.entertainment:
        return Colors.purple;
      case Category.other:
        return Colors.grey;
    }
  }
}

class PieChartPainter extends CustomPainter {
  final List<MapEntry<Category, double>> entries;
  final double total;
  final Color centerColor;

  PieChartPainter({
    required this.entries,
    required this.total,
    required this.centerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    double startAngle = -math.pi / 2;

    for (final entry in entries) {
      final sweepAngle = (entry.value / total) * 2 * math.pi;
      final paint = Paint()
        ..color = _getCategoryColor(entry.key)
        ..style = PaintingStyle.fill;

      canvas. drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      startAngle += sweepAngle;
    }

    // Draw center circle for donut effect
    final centerPaint = Paint()
      ..color = centerColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.5, centerPaint);
  }

  Color _getCategoryColor(Category category) {
    switch (category) {
      case Category.food:
        return Colors.orange;
      case Category.transport:
        return Colors.blue;
      case Category.education:
        return Colors. green;
      case Category.entertainment:
        return Colors.purple;
      case Category.other:
        return Colors.grey;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}