// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';
import '../../models/ai_provider_model.dart';

/// AI模型选择器组件
class AIModelSelectorWidget extends StatelessWidget {
  final List<ModelConfig> availableModels;
  final String? selectedModelId;
  final bool isLoadingModels;
  final bool isEditMode;
  final VoidCallback onRefreshModels;
  final void Function(ModelConfig?) onModelSelected;

  const AIModelSelectorWidget({
    super.key,
    required this.availableModels,
    required this.selectedModelId,
    required this.isLoadingModels,
    required this.isEditMode,
    required this.onRefreshModels,
    required this.onModelSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'AI模型选择',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
            ),
            IconButton(
              onPressed: isLoadingModels ? null : onRefreshModels,
              icon: isLoadingModels
                  ? SizedBox(
                      width: 16.w,
                      height: 16.w,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.refresh, size: 16.sp),
              tooltip: '刷新模型列表',
            ),
          ],
        ),
        SizedBox(height: 8.h),
        if (availableModels.isNotEmpty ||
            (isEditMode && selectedModelId != null)) ...[
          DropdownButtonFormField<ModelConfig>(
            initialValue: _findSelectedModel(),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(color: AppConstants.dividerColor),
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            ),
            items: availableModels
                .map((model) => DropdownMenuItem<ModelConfig>(
                      value: model,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            model.displayName,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: AppConstants.textPrimaryColor,
                            ),
                          ),
                          if (model.description != null) ...[
                            Text(
                              model.description!,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: AppConstants.textSecondaryColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ))
                .toList(),
            onChanged: onModelSelected,
          ),
        ] else if (isLoadingModels) ...[
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppConstants.cardBackgroundColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Center(
              child: Column(
                children: [
                  const CircularProgressIndicator(),
                  SizedBox(height: 8.h),
                  Text(
                    '加载模型中...',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppConstants.cardBackgroundColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 24.sp,
                  color: AppConstants.textSecondaryColor,
                ),
                SizedBox(height: 8.h),
                Text(
                  '请先输入API密钥和基础URL，然后点击刷新按钮获取模型列表',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppConstants.textSecondaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  ModelConfig? _findSelectedModel() {
    if (selectedModelId == null) return null;

    try {
      return availableModels.firstWhere(
        (model) => model.modelId == selectedModelId,
      );
    } catch (e) {
      return null;
    }
  }
}
