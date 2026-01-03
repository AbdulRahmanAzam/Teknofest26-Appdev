import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSend;

  const ChatInput({super.key, required this. onSend});

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _hasText = _controller.text.trim().isNotEmpty);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    widget.onSend(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness. dark;

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: isDark ? Colors.black26 :  Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2a2a4a) : const Color(0xFFf5f5f7),
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(
                  color: _focusNode.hasFocus
                      ? const Color(0xFF667eea)
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Row(
                children:  [
                  SizedBox(width: 16.w),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode:  _focusNode,
                      textCapitalization: TextCapitalization. sentences,
                      maxLines: 4,
                      minLines: 1,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Ask Penny anything.. .',
                        hintStyle: TextStyle(
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                        border:  InputBorder.none,
                        contentPadding: EdgeInsets. symmetric(vertical: 12.h),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  SizedBox(width: 8.w),
                ],
              ),
            ),
          ),
          SizedBox(width: 12.w),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: _hasText
                  ? const LinearGradient(
                      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    )
                  : null,
              color: _hasText
                  ?  null
                  : isDark
                      ? const Color(0xFF2a2a4a)
                      : const Color(0xFFf5f5f7),
              borderRadius: BorderRadius.circular(24.r),
              boxShadow: _hasText
                  ? [
                      BoxShadow(
                        color: const Color(0xFF667eea).withOpacity(0.4),
                        blurRadius:  12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _hasText ? _send : null,
                borderRadius: BorderRadius.circular(24.r),
                child: Icon(
                  Icons.send_rounded,
                  color: _hasText
                      ? Colors.white
                      : isDark
                          ?  Colors.white38
                          : Colors.black38,
                  size: 22.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
