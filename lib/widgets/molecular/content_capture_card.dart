// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 内容捕获控制卡片组件
/// 包含开始/停止捕获、捕获屏幕、分析屏幕等操作
class ContentCaptureCard extends StatelessWidget {
  final VoidCallback onStartCapture;
  final VoidCallback onStopCapture;
  final VoidCallback onCaptureScreen;
  final VoidCallback onAnalyzeScreen;

  const ContentCaptureCard({
    super.key,
    required this.onStartCapture,
    required this.onStopCapture,
    required this.onCaptureScreen,
    required this.onAnalyzeScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '内容捕获控制',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppConstants.textPrimaryColor,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onStartCapture,
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('开始捕获'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.successColor,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onStopCapture,
                    icon: const Icon(Icons.stop_circle),
                    label: const Text('停止捕获'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.errorColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            ElevatedButton.icon(
              onPressed: onCaptureScreen,
              icon: const Icon(Icons.screenshot),
              label: const Text('捕获当前屏幕'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
              ),
            ),
            SizedBox(height: 12.h),
            ElevatedButton.icon(
              onPressed: onAnalyzeScreen,
              icon: const Icon(Icons.analytics),
              label: const Text('分析屏幕内容'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.warningColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
