// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';

/// Splash页面Logo动画组件
class SplashLogoWidget extends StatelessWidget {
  final Animation<double> logoScaleAnimation;
  final Animation<double> logoOpacityAnimation;
  final Animation<double> textOpacityAnimation;
  final Animation<Offset> textSlideAnimation;

  const SplashLogoWidget({
    super.key,
    required this.logoScaleAnimation,
    required this.logoOpacityAnimation,
    required this.textOpacityAnimation,
    required this.textSlideAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Logo动画
        AnimatedBuilder(
          animation: logoScaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: logoScaleAnimation.value,
              child: Opacity(
                opacity: logoOpacityAnimation.value,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppConstants.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.filter_alt_outlined,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        // 应用名称动画
        AnimatedBuilder(
          animation: textOpacityAnimation,
          builder: (context, child) {
            return SlideTransition(
              position: textSlideAnimation,
              child: FadeTransition(
                opacity: textOpacityAnimation,
                child: Column(
                  children: [
                    Text(
                      AppConstants.appName,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textPrimaryColor,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '智能内容过滤 · 价值观守护',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppConstants.textSecondaryColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
