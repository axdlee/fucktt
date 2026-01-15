// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 过滤统计项组件
class FilterStatItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  // 常量样式
  static const double _kIconSize = 24.0;
  static const double _kIconSpacing = 4.0;
  static const double _kValueFontSize = 16.0;
  static const double _kTitleFontSize = 11.0;

  const FilterStatItem({
    super.key,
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
