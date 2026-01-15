// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 模型选择器空状态组件
class ModelSelectorEmptyState extends StatelessWidget {
  const ModelSelectorEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppConstants.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppConstants.dividerColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.info_outline,
            size: 48.sp,
            color: AppConstants.textSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            '暂无可用的AI服务提供商',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '请先添加至少一个AI服务提供商',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppConstants.textSecondaryColor.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
