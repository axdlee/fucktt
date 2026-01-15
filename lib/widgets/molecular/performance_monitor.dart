// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';
import '../atomic/app_card.dart';

/// 性能监控组件
/// 显示当前AI请求的执行状态
class PerformanceMonitor extends StatelessWidget {
  final bool hasActiveRequest;
  final VoidCallback onRefresh;

  const PerformanceMonitor({
    super.key,
    required this.hasActiveRequest,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '性能监控',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              TextButton(
                onPressed: onRefresh,
                child: const Text('刷新'),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          if (hasActiveRequest)
            Row(
              children: [
                SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8.w),
                Text(
                  '正在执行AI请求...',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppConstants.textSecondaryColor,
                  ),
                ),
              ],
            )
          else
            Text(
              '所有服务空闲中',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppConstants.textSecondaryColor,
              ),
            ),
        ],
      ),
    );
  }
}
