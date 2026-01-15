// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/app_constants.dart';
import '../../atomic/app_card.dart';

/// Prompt统计卡片组件
class PromptStatsCard extends StatelessWidget {
  final int totalCount;
  final int enabledCount;
  final int disabledCount;

  const PromptStatsCard({
    super.key,
    required this.totalCount,
    required this.enabledCount,
    required this.disabledCount,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                color: AppConstants.primaryColor,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Prompt统计',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  icon: Icons.text_fields,
                  title: '总数',
                  value: totalCount.toString(),
                  color: AppConstants.primaryColor,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _StatItem(
                  icon: Icons.check_circle_outline,
                  title: '已启用',
                  value: enabledCount.toString(),
                  color: AppConstants.successColor,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _StatItem(
                  icon: Icons.pause_circle_outline,
                  title: '已禁用',
                  value: disabledCount.toString(),
                  color: AppConstants.warningColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32.sp),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppConstants.textSecondaryColor,
          ),
        ),
      ],
    );
  }
}
