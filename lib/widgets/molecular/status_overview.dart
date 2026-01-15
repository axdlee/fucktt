// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 状态概览组件
/// 显示AI服务的总体统计信息（总服务数、已启用、健康状态）
class StatusOverview extends StatelessWidget {
  final int totalProviders;
  final int enabledProviders;
  final int healthyProviders;

  // 常量样式
  static const double _kPadding = 16.0;

  const StatusOverview({
    super.key,
    required this.totalProviders,
    required this.enabledProviders,
    required this.healthyProviders,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(_kPadding.w),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              icon: Icons.smart_toy_outlined,
              title: '总服务数',
              value: totalProviders.toString(),
              color: AppConstants.infoColor,
            ),
          ),
          Expanded(
            child: _StatItem(
              icon: Icons.power_settings_new,
              title: '已启用',
              value: enabledProviders.toString(),
              color: AppConstants.primaryColor,
            ),
          ),
          Expanded(
            child: _StatItem(
              icon: Icons.check_circle_outline,
              title: '健康状态',
              value: healthyProviders.toString(),
              color: AppConstants.successColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// 统计项
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  // 常量样式
  static const double _kIconSize = 24.0;
  static const double _kIconSpacing = 4.0;
  static const double _kValueFontSize = 20.0;
  static const double _kTitleFontSize = 12.0;

  const _StatItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: _kIconSize.sp),
        SizedBox(height: _kIconSpacing.h),
        Text(
          value,
          style: TextStyle(
            fontSize: _kValueFontSize.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: _kTitleFontSize.sp,
            color: AppConstants.textSecondaryColor,
          ),
        ),
      ],
    );
  }
}
