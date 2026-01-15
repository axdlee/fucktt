// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 价值观匹配度评分组件
/// 显示AI分析的综合评分和进度条
class ScoreDisplay extends StatelessWidget {
  final double overallScore;

  const ScoreDisplay({
    super.key,
    required this.overallScore,
  });

  @override
  Widget build(BuildContext context) {
    final scorePercentage = (overallScore * 100).toStringAsFixed(1);
    final progressColor = _getScoreColor(overallScore);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '价值观匹配度评分',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '综合评分',
                style: TextStyle(fontSize: 12.sp),
              ),
              SizedBox(height: 8.h),
              LinearProgressIndicator(
                value: overallScore,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
              SizedBox(height: 8.h),
              Text(
                '$scorePercentage%',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: progressColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 0.7) return Colors.green;
    if (score >= 0.4) return Colors.orange;
    return Colors.red;
  }
}
