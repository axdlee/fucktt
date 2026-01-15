// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../atomic/app_card.dart';
import '../../constants/app_constants.dart';
import '../atomic/filter_stat_item.dart';

/// 过滤统计卡片
class FilterStatsCard extends StatelessWidget {
  final List<Map<String, dynamic>> filterHistory;

  const FilterStatsCard({
    super.key,
    required this.filterHistory,
  });

  @override
  Widget build(BuildContext context) {
    final totalCount = filterHistory.length;
    final allowedCount =
        filterHistory.where((item) => item['action'] == '允许').length;
    final blockedCount =
        filterHistory.where((item) => item['action'] == '拦截').length;
    final averageScore = filterHistory.isEmpty
        ? 0.0
        : filterHistory
                .map((item) => item['valueScore'] as double)
                .reduce((a, b) => a + b) /
            totalCount;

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
                '过滤统计',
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
                child: FilterStatItem(
                  icon: Icons.article_outlined,
                  title: '总数',
                  value: totalCount.toString(),
                  color: AppConstants.primaryColor,
                ),
              ),
              Expanded(
                child: FilterStatItem(
                  icon: Icons.check_circle_outline,
                  title: '允许',
                  value: allowedCount.toString(),
                  color: AppConstants.successColor,
                ),
              ),
              Expanded(
                child: FilterStatItem(
                  icon: Icons.block_outlined,
                  title: '拦截',
                  value: blockedCount.toString(),
                  color: AppConstants.errorColor,
                ),
              ),
              Expanded(
                child: FilterStatItem(
                  icon: Icons.trending_up_outlined,
                  title: '平均分',
                  value: '${(averageScore * 100).toInt()}%',
                  color: AppConstants.infoColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
