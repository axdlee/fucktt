// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';

/// Provider 下拉选择器
class ProviderDropdownSelector extends StatelessWidget {
  final List<AIProviderModel> providers;
  final String? selectedProviderId;
  final ValueChanged<String?>? onChanged;
  final bool enabled;

  const ProviderDropdownSelector({
    super.key,
    required this.providers,
    this.selectedProviderId,
    this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedProviderId,
          isExpanded: true,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          hint: Text(
            '选择AI服务',
            style: TextStyle(
                fontSize: 14.sp, color: AppConstants.textSecondaryColor),
          ),
          items: providers.map((provider) {
            return DropdownMenuItem<String>(
              value: provider.id,
              child: Row(
                children: [
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: const BoxDecoration(
                      color: AppConstants.successColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(provider.displayName,
                        style: TextStyle(fontSize: 14.sp)),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}
