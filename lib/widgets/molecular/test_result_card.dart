// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 测试结果卡片组件
/// 显示操作测试的结果信息
class TestResultCard extends StatelessWidget {
  final String result;
  final bool showResult;

  const TestResultCard({
    super.key,
    required this.result,
    required this.showResult,
  });

  @override
  Widget build(BuildContext context) {
    if (!showResult) return const SizedBox.shrink();

    return Card(
      color: AppConstants.infoColor.withValues(alpha: 0.1),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: AppConstants.infoColor),
                SizedBox(width: 8.w),
                Text(
                  '测试结果',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.infoColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              result,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppConstants.textPrimaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
