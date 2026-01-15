// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 情感倾向分析显示组件
/// 显示内容的情感分析结果（积极、消极、中性）
class SentimentAnalysisDisplay extends StatelessWidget {
  final Map<String, double> sentiment;

  const SentimentAnalysisDisplay({
    super.key,
    required this.sentiment,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '情感倾向分析',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            _SentimentChip(
              label: '积极',
              value: sentiment['positive'] ?? 0.0,
            ),
            SizedBox(width: 8.w),
            _SentimentChip(
              label: '消极',
              value: sentiment['negative'] ?? 0.0,
            ),
            SizedBox(width: 8.w),
            _SentimentChip(
              label: '中性',
              value: sentiment['neutral'] ?? 0.0,
            ),
          ],
        ),
      ],
    );
  }
}

/// 情感标签
class _SentimentChip extends StatelessWidget {
  final String label;
  final double value;

  const _SentimentChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getSentimentColor(value);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$label ${(value * 100).toStringAsFixed(0)}%',
        style: TextStyle(
          fontSize: 12.sp,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getSentimentColor(double value) {
    if (value >= 0.5) return Colors.green;
    if (value >= 0.3) return Colors.red;
    return Colors.grey;
  }
}
