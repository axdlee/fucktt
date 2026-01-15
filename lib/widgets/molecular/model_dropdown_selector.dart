// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';

/// 模型下拉选择器
class ModelDropdownSelector extends StatelessWidget {
  final List<ModelConfig> models;
  final String? selectedModelId;
  final ValueChanged<String?>? onChanged;
  final bool isLoading;
  final bool enabled;
  final VoidCallback? onRefresh;
  final VoidCallback? onSwitchToCustom;
  final bool showRefreshButton;
  final bool showCustomButton;

  const ModelDropdownSelector({
    super.key,
    required this.models,
    this.selectedModelId,
    this.onChanged,
    this.isLoading = false,
    this.enabled = true,
    this.onRefresh,
    this.onSwitchToCustom,
    this.showRefreshButton = true,
    this.showCustomButton = true,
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
                'AI模型',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
            ),
            if (showRefreshButton && onRefresh != null) ...[
              IconButton(
                onPressed: isLoading ? null : onRefresh,
                icon: isLoading
                    ? SizedBox(
                        width: 16.w,
                        height: 16.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.refresh, size: 20.sp),
              ),
            ],
            if (showCustomButton && onSwitchToCustom != null) ...[
              TextButton(
                onPressed: onSwitchToCustom,
                child: Text('自定义', style: TextStyle(fontSize: 12.sp)),
              ),
            ],
          ],
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedModelId,
              isExpanded: true,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              hint: Text(
                models.isEmpty ? '正在加载模型...' : '选择模型',
                style: TextStyle(
                    fontSize: 14.sp, color: AppConstants.textSecondaryColor),
              ),
              items: models.map((model) {
                return DropdownMenuItem<String>(
                  value: model.modelId,
                  child: Text(model.modelId, style: TextStyle(fontSize: 14.sp)),
                );
              }).toList(),
              onChanged: enabled && !isLoading ? onChanged : null,
            ),
          ),
        ),
      ],
    );
  }
}
