// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';

/// 通用状态徽章组件
class StatusBadge extends StatelessWidget {
  final String? text;
  final Color? color;
  final int? value;

  // 常量样式
  static const double _kHorizontalPadding = 8.0;
  static const double _kVerticalPadding = 4.0;
  static const double _kBorderRadius = 12.0;
  static const double _kSpacing = 4.0;
  static const double _kFontSize = 12.0;

  const StatusBadge({
    super.key,
    this.text,
    this.color,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    if (text == null || text!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: _kHorizontalPadding.w, vertical: _kVerticalPadding.h),
      decoration: BoxDecoration(
        color: color ?? AppConstants.primaryColor,
        borderRadius: BorderRadius.circular(_kBorderRadius.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(
              '$value',
              style: const TextStyle(
                fontSize: _kFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          SizedBox(width: _kSpacing.w),
          Text(
            text!,
            style: TextStyle(
              fontSize: _kFontSize,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
