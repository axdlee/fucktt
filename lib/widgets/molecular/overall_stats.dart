// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';
import '../atomic/app_card.dart';

/// 整体统计组件
/// 显示AI服务的整体统计数据和健康率
class OverallStats extends StatelessWidget {
  final Map<String, dynamic> statistics;

  const OverallStats({
    super.key,
    required this.statistics,
  });

  @override
  Widget build(BuildContext context) {
    final totalServices = statistics['totalServices'] as int? ?? 0;
    final healthyServices = statistics['healthyServices'] as int? ?? 0;
    final unhealthyServices = statistics['unhealthyServices'] as int? ?? 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '整体统计',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          SizedBox(height: 16.h),
          _StatRow(label: '总服务数', value: '$totalServices'),
          _StatRow(label: '健康服务', value: '$healthyServices'),
          _StatRow(label: '异常服务', value: '$unhealthyServices'),
          SizedBox(height: 12.h),
          LinearProgressIndicator(
            value: totalServices > 0 ? healthyServices / totalServices : 0.0,
            backgroundColor: AppConstants.errorColor.withValues(alpha: 0.2),
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppConstants.successColor),
          ),
          SizedBox(height: 8.h),
          Text(
            '服务健康率: ${totalServices > 0 ? ((healthyServices / totalServices) * 100).toStringAsFixed(1) : 0}%',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppConstants.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// 统计行
class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppConstants.textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
