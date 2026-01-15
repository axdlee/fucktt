// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';
import 'provider_style_helper.dart';

/// Provider卡片头部组件
class ProviderCardHeader extends StatelessWidget {
  final AIProviderModel provider;
  final bool isHealthy;
  final bool isLoading;
  final VoidCallback? onToggle;

  const ProviderCardHeader({
    super.key,
    required this.provider,
    required this.isHealthy,
    this.isLoading = false,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 服务商图标
        Container(
          width: 48.w,
          height: 48.w,
          decoration: BoxDecoration(
            color: ProviderStyleHelper.getProviderColor(provider)
                .withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(
            ProviderStyleHelper.getProviderIcon(provider),
            color: ProviderStyleHelper.getProviderColor(provider),
            size: 24.sp,
          ),
        ),

        SizedBox(width: 12.w),

        // 服务商信息
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        provider.displayName,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: provider.enabled
                              ? AppConstants.textPrimaryColor
                              : AppConstants.textTertiaryColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // 优先级标签
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color:
                              AppConstants.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          '优先级 ${provider.priority}',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: AppConstants.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 4.h),
              Row(
                children: [
                  // 状态指示器
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: ProviderStyleHelper.getStatusColor(
                          provider.enabled, isHealthy),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      ProviderStyleHelper.getStatusText(
                          provider.enabled, isHealthy),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppConstants.textSecondaryColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  if (isLoading) ...[
                    SizedBox(width: 8.w),
                    SizedBox(
                      width: 12.w,
                      height: 12.w,
                      child: const CircularProgressIndicator(strokeWidth: 1.5),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),

        // 启用开关
        Switch(
          value: provider.enabled,
          onChanged: (_) => onToggle?.call(),
          activeThumbColor: AppConstants.primaryColor,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}
