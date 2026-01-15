// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 系统状态卡片组件
/// 显示悬浮窗、内容捕获等服务的运行状态
class StatusCard extends StatelessWidget {
  final bool isFloatingWindowActive;
  final bool isContentCaptureActive;
  final int capturedCount;

  const StatusCard({
    super.key,
    required this.isFloatingWindowActive,
    required this.isContentCaptureActive,
    required this.capturedCount,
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
              '系统状态',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppConstants.textPrimaryColor,
              ),
            ),
            SizedBox(height: 16.h),
            _StatusItem(
              label: '悬浮窗',
              value: isFloatingWindowActive ? '已显示' : '已隐藏',
              color: isFloatingWindowActive
                  ? AppConstants.successColor
                  : AppConstants.textTertiaryColor,
            ),
            _StatusItem(
              label: '内容捕获',
              value: isContentCaptureActive ? '运行中' : '已停止',
              color: isContentCaptureActive
                  ? AppConstants.successColor
                  : AppConstants.textTertiaryColor,
            ),
            _StatusItem(
              label: '已捕获内容',
              value: '$capturedCount 条',
              color: AppConstants.infoColor,
            ),
          ],
        ),
      ),
    );
  }
}

/// 状态项
class _StatusItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatusItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
