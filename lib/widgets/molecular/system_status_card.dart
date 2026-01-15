// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../atomic/app_card.dart';

/// 系统状态卡片组件
/// 显示系统的当前状态统计（价值观模板、AI服务、分析记录、行为日志）
class SystemStatusCard extends StatelessWidget {
  final int templateCount;
  final int providerCount;
  final int analysisCount;
  final int logCount;

  const SystemStatusCard({
    super.key,
    required this.templateCount,
    required this.providerCount,
    required this.analysisCount,
    required this.logCount,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '⚙️ 系统状态',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12.h),
          _StatusRow(label: '价值观模板', value: '$templateCount'),
          _StatusRow(label: 'AI服务', value: '$providerCount'),
          _StatusRow(label: '分析记录', value: '$analysisCount'),
          _StatusRow(label: '行为日志', value: '$logCount'),
        ],
      ),
    );
  }
}

/// 状态行
class _StatusRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatusRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14.sp),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
