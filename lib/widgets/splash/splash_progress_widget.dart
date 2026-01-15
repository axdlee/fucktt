// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';

/// Splash页面进度显示组件
class SplashProgressWidget extends StatelessWidget {
  final String currentTask;
  final Animation<double> progressAnimation;

  const SplashProgressWidget({
    super.key,
    required this.currentTask,
    required this.progressAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          // 当前任务文本
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              currentTask,
              key: ValueKey(currentTask),
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.textSecondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 16),

          // 进度条
          AnimatedBuilder(
            animation: progressAnimation,
            builder: (context, child) {
              return Container(
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: Colors.grey.withValues(alpha: 0.2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progressAnimation.value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: const LinearGradient(
                        colors: [
                          AppConstants.primaryColor,
                          AppConstants.accentColor,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // 进度百分比
          AnimatedBuilder(
            animation: progressAnimation,
            builder: (context, child) {
              return Text(
                '${(progressAnimation.value * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppConstants.textTertiaryColor,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
