// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';

/// Provider模型信息组件
class ProviderModelsInfo extends StatelessWidget {
  final AIProviderModel provider;

  const ProviderModelsInfo({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.supportedModels.isEmpty) {
      return Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppConstants.warningColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Icon(
              Icons.warning_outlined,
              color: AppConstants.warningColor,
              size: 16.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              '暂无支持的模型',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppConstants.warningColor,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '支持的模型 (${provider.supportedModels.length})',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: AppConstants.textSecondaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 6.w,
          runSpacing: 4.h,
          children: provider.supportedModels.take(4).map((model) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                model.displayName,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppConstants.primaryColor,
                ),
              ),
            );
          }).toList(),
        ),
        if (provider.supportedModels.length > 4)
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(
              '还有 ${provider.supportedModels.length - 4} 个模型...',
              style: TextStyle(
                fontSize: 11.sp,
                color: AppConstants.textTertiaryColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }
}
