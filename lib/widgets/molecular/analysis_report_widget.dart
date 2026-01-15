// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';
import '../atomic/app_card.dart';

/// 分析报告组件
///
/// 用于显示价值观分析的各项统计数据
class AnalysisReportWidget extends StatelessWidget {
  const AnalysisReportWidget({
    super.key,
    required this.totalTemplates,
    required this.enabledTemplates,
    required this.customTemplates,
    required this.categories,
    this.lastUpdated,
  });

  /// 总模板数
  final int totalTemplates;

  /// 已启用模板数
  final int enabledTemplates;

  /// 自定义模板数
  final int customTemplates;

  /// 覆盖分类数
  final int categories;

  /// 最后更新时间（可选）
  final String? lastUpdated;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '价值观分析报告',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          SizedBox(height: 16.h),
          AnalysisReportItem(
            label: '总模板数',
            value: '$totalTemplates',
          ),
          AnalysisReportItem(
            label: '已启用',
            value: '$enabledTemplates',
          ),
          AnalysisReportItem(
            label: '自定义模板',
            value: '$customTemplates',
          ),
          AnalysisReportItem(
            label: '覆盖分类',
            value: '$categories',
          ),
          if (lastUpdated != null) ...[
            SizedBox(height: 8.h),
            Text(
              '最后更新: $lastUpdated',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppConstants.textTertiaryColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 分析报告项组件
///
/// 用于显示单个统计项
class AnalysisReportItem extends StatelessWidget {
  const AnalysisReportItem({
    super.key,
    required this.label,
    required this.value,
  });

  /// 标签
  final String label;

  /// 数值
  final String value;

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
              color: AppConstants.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
