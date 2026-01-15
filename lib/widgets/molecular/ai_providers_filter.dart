// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// AI服务过滤选项组件
class AIProvidersFilter extends StatelessWidget {
  final bool showOnlyEnabled;
  final ValueChanged<bool> onFilterChanged;

  const AIProvidersFilter({
    super.key,
    required this.showOnlyEnabled,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Text(
            '显示选项：',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          SizedBox(width: 12.w),
          FilterChip(
            label: const Text('仅显示已启用'),
            selected: showOnlyEnabled,
            onSelected: onFilterChanged,
            backgroundColor: Colors.white,
            selectedColor: AppConstants.primaryColor.withValues(alpha: 0.1),
            checkmarkColor: AppConstants.primaryColor,
          ),
        ],
      ),
    );
  }
}
