import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/chat_message.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding:  EdgeInsets.only(bottom: 12.h),
      child: Row(
        mainAxisAlignment: message.isUser ?  MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (! message.isUser) ...[
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Center(
                child: Text('💰', style: TextStyle(fontSize: 16.sp)),
              ),
            ),
            SizedBox(width: 8.w),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: message.content));
                ScaffoldMessenger. of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Copied to clipboard!  📋'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              child: Container(
                constraints: BoxConstraints(maxWidth:  280.w),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  gradient: message.isUser
                      ? const LinearGradient(
                          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                        )
                      : null,
                  color: message.isUser
                      ? null
                      : isDark
                          ? const Color(0xFF2a2a4a)
                          : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft:  Radius.circular(20.r),
                    topRight: Radius.circular(20.r),
                    bottomLeft:  Radius.circular(message.isUser ? 20.r : 4.r),
                    bottomRight: Radius.circular(message. isUser ? 4.r :  20.r),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: message.isUser
                          ? const Color(0xFF667eea).withOpacity(0.3)
                          : Colors.black.withOpacity(0.05),
                      blurRadius:  10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  message.content,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: message.isUser
                        ? Colors.white
                        : isDark
                            ?  Colors.white. withOpacity(0.9)
                            : Colors.black87,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
          if (message.isUser) ...[
            SizedBox(width: 8.w),
            CircleAvatar(
              radius: 16.r,
              backgroundColor: isDark ? Colors.white24 : Colors.grey.shade200,
              child: Icon(
                Icons.person_rounded,
                size: 20.sp,
                color: isDark ? Colors.white70 : Colors.grey.shade600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
