import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      emoji: '📊',
      title: 'Track Every Expense',
      subtitle: 'Easily log your daily spending with just a few taps.  Categorize expenses and never lose track of where your money goes.',
      gradient: const [Color(0xFF667eea), Color(0xFF764ba2)],
    ),
    OnboardingData(
      emoji: '🎯',
      title: 'Set Your Budget',
      subtitle: 'Define monthly spending limits and get real-time alerts when you\'re close to exceeding them.  Stay in control! ',
      gradient: const [Color(0xFF11998e), Color(0xFF38ef7d)],
    ),
    OnboardingData(
      emoji: '📈',
      title: 'Visualize Spending',
      subtitle: 'Beautiful charts and insights help you understand your spending patterns and make smarter financial decisions.',
      gradient: const [Color(0xFFf093fb), Color(0xFFf5576c)],
    ),
    OnboardingData(
      emoji: '🤖',
      title: 'AI-Powered Advice',
      subtitle: 'Meet Penny, your personal AI assistant!  Get personalized tips and suggestions to save money and reach your goals.',
      gradient: const [Color(0xFF4facfe), Color(0xFF00f2fe)],
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds:  400),
        curve: Curves. easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  void _completeOnboarding() async {
    final settingsBox = Hive. box('settings');
    await settingsBox.put('hasSeenOnboarding', true);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position:  Tween<Offset>(
                  begin: const Offset(0.1, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Page View
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return _buildPage(_pages[index]);
            },
          ),

          // Skip Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16.h,
            right: 20.w,
            child: AnimatedOpacity(
              opacity: _currentPage < _pages.length - 1 ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: GestureDetector(
                onTap: _skipOnboarding,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Bottom Section
          Positioned(
            bottom: 0,
            left:  0,
            right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 40.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment. center,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: EdgeInsets.symmetric(horizontal: 4.w),
                        width: _currentPage == index ? 32.w : 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? Colors.white
                              : Colors.white.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 32.h),

                  // Next / Get Started Button
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      _nextPage();
                    },
                    child: Container(
                      width: double. infinity,
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius:  20,
                            offset:  const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment:  MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentPage == _pages.length - 1
                                ? 'Get Started'
                                : 'Next',
                            style: TextStyle(
                              color: _pages[_currentPage].gradient[0],
                              fontSize: 17.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Icon(
                            _currentPage == _pages.length - 1
                                ? Icons. check_rounded
                                : Icons.arrow_forward_rounded,
                            color: _pages[_currentPage]. gradient[0],
                            size: 22.sp,
                          ),
                        ],
                      ),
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

  Widget _buildPage(OnboardingData data) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment. bottomCenter,
          colors: [
            data.gradient[0],
            data.gradient[1],
            data.gradient[1]. withOpacity(0.8),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Background Decorations
          _buildBackgroundDecorations(data),

          // Content
          SafeArea(
            child:  Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Column(
                children: [
                  SizedBox(height: 80.h),

                  // Emoji Container
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                    builder:  (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: child,
                      );
                    },
                    child: Container(
                      width: 160.w,
                      height: 160.w,
                      decoration: BoxDecoration(
                        color: Colors.white. withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white. withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 120.w,
                          height: 120.w,
                          decoration: BoxDecoration(
                            color:  Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black. withOpacity(0.1),
                                blurRadius: 30,
                                offset: const Offset(0, 15),
                              ),
                            ],
                          ),
                          child:  Center(
                            child: Text(
                              data.emoji,
                              style: TextStyle(fontSize: 56.sp),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 60.h),

                  // Title
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      data.title,
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Subtitle
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds:  500),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      data.subtitle,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.6,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const Spacer(),
                  
                  // Extra space for bottom buttons
                  SizedBox(height: 140.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundDecorations(OnboardingData data) {
    return Stack(
      children:  [
        // Top Right Circle
        Positioned(
          top: -80.h,
          right: -60.w,
          child: Container(
            width: 200.w,
            height: 200.w,
            decoration: BoxDecoration(
              shape:  BoxShape.circle,
              color: Colors.white.withOpacity(0.1),
            ),
          ),
        ),
        // Bottom Left Circle
        Positioned(
          bottom: 100.h,
          left: -100.w,
          child: Container(
            width: 250.w,
            height: 250.w,
            decoration: BoxDecoration(
              shape:  BoxShape.circle,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
        ),
        // Middle Right Circle
        Positioned(
          top: 300.h,
          right: -30.w,
          child: Container(
            width: 100.w,
            height: 100.w,
            decoration: BoxDecoration(
              shape:  BoxShape.circle,
              color: Colors.white.withOpacity(0.06),
            ),
          ),
        ),
        // Small Floating Circles
        Positioned(
          top: 150.h,
          left: 30.w,
          child: Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              shape:  BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
            ),
          ),
        ),
        Positioned(
          top: 400.h,
          right: 50.w,
          child: Container(
            width: 14.w,
            height: 14.w,
            decoration: BoxDecoration(
              shape:  BoxShape.circle,
              color: Colors.white.withOpacity(0.25),
            ),
          ),
        ),
        Positioned(
          bottom: 250.h,
          right: 80.w,
          child: Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              shape:  BoxShape.circle,
              color: Colors.white.withOpacity(0.15),
            ),
          ),
        ),
      ],
    );
  }
}

class OnboardingData {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> gradient;

  OnboardingData({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this. gradient,
  });
}