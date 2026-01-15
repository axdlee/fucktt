// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';
import 'ai_provider_test_button.dart';

/// 对话框操作按钮组
class DialogActionButtons extends StatelessWidget {
  final bool isTesting;
  final VoidCallback onTest;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final String? confirmButtonText;

  // 常量样式
  static const double _kVerticalSpacing = 16.0;
  static const double _kButtonSpacing = 16.0;
  static const double _kVerticalPadding = 12.0;
  static const double _kFontSize = 14.0;

  const DialogActionButtons({
    super.key,
    required this.isTesting,
    required this.onTest,
    required this.onCancel,
    required this.onConfirm,
    this.confirmButtonText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AIProviderTestButton(
          isTesting: isTesting,
          onTest: onTest,
        ),
        SizedBox(height: _kVerticalSpacing.h),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: _kVerticalPadding.h),
                  side: BorderSide(color: AppConstants.dividerColor),
                ),
                child: Text(
                  '取消',
                  style: TextStyle(
                    fontSize: _kFontSize.sp,
                    color: AppConstants.textSecondaryColor,
                  ),
                ),
              ),
            ),
            SizedBox(width: _kButtonSpacing.w),
            Expanded(
              child: ElevatedButton(
                onPressed: onConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: _kVerticalPadding.h),
                  elevation: 0,
                ),
                child: Text(
                  confirmButtonText ?? '添加',
                  style: TextStyle(
                    fontSize: _kFontSize.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
