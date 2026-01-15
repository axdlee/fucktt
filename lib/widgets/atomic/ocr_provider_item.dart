// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// OCR服务商项组件
class OCRProviderItem extends StatelessWidget {
  final String name;
  final String description;
  final bool available;
  final String note;

  // 常量样式
  static const double _kBottomMargin = 12.0;
  static const double _kPadding = 12.0;
  static const double _kBorderRadius = 8.0;
  static const double _kIconSize = 16.0;
  static const double _kIconSpacing = 8.0;
  static const double _kNameFontSize = 14.0;
  static const double _kStatusFontSize = 12.0;
  static const double _kDescFontSize = 12.0;
  static const double _kNoteFontSize = 11.0;
  static const double _kItemSpacing = 4.0;
  static const double _kOpacityLight = 0.05;
  static const double _kOpacityMedium = 0.2;

  const OCRProviderItem({
    super.key,
    required this.name,
    required this.description,
    required this.available,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: _kBottomMargin.h),
      padding: EdgeInsets.all(_kPadding.w),
      decoration: BoxDecoration(
        color: available
            ? AppConstants.successColor.withValues(alpha: _kOpacityLight)
            : AppConstants.errorColor.withValues(alpha: _kOpacityLight),
        borderRadius: BorderRadius.circular(_kBorderRadius.r),
        border: Border.all(
          color: available
              ? AppConstants.successColor.withValues(alpha: _kOpacityMedium)
              : AppConstants.errorColor.withValues(alpha: _kOpacityMedium),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                available ? Icons.check_circle : Icons.error,
                color: available
                    ? AppConstants.successColor
                    : AppConstants.errorColor,
                size: _kIconSize.sp,
              ),
              SizedBox(width: _kIconSpacing.w),
              Text(
                name,
                style: TextStyle(
                  fontSize: _kNameFontSize.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                available ? '可用' : '不可用',
                style: TextStyle(
                  fontSize: _kStatusFontSize.sp,
                  color: available
                      ? AppConstants.successColor
                      : AppConstants.errorColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: _kItemSpacing.h),
          Text(
            description,
            style: TextStyle(
              fontSize: _kDescFontSize.sp,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          SizedBox(height: _kItemSpacing.h),
          Text(
            note,
            style: TextStyle(
              fontSize: _kNoteFontSize.sp,
              color: AppConstants.textTertiaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
