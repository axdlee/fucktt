// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';
import 'app_card.dart';

/// 空状态卡片
class EmptyStateCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final String? buttonText;
  final VoidCallback? onButtonPressed;

  // 常量样式
  static const double _kPadding = 32.0;
  static const double _kIconSize = 64.0;
  static const double _kTitleSpacing = 16.0;
  static const double _kSubtitleSpacing = 8.0;
  static const double _kButtonSpacing = 24.0;
  static const double _kTitleFontSize = 16.0;
  static const double _kSubtitleFontSize = 14.0;

  const EmptyStateCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.buttonText,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: _kPadding.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: _kIconSize.sp,
                color: AppConstants.textTertiaryColor,
              ),
              SizedBox(height: _kTitleSpacing.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: _kTitleFontSize.sp,
                  fontWeight: FontWeight.w500,
                  color: AppConstants.textSecondaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              if (subtitle != null) ...[
                SizedBox(height: _kSubtitleSpacing.h),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: _kSubtitleFontSize.sp,
                    color: AppConstants.textTertiaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (buttonText != null && onButtonPressed != null) ...[
                SizedBox(height: _kButtonSpacing.h),
                ElevatedButton(
                  onPressed: onButtonPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(buttonText!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
