// ignore_for_file: avoid_dynamic_calls
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/behavior_types.dart';

/// 分析详情组件
/// 显示内容分析的详细信息（内容类型、分析时间、AI模型、标签等）
class AnalysisDetails extends StatelessWidget {
  final dynamic result;

  const AnalysisDetails({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '分析详情',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(
                  label: '内容类型',
                  value: _getContentTypeName(result.contentType)),
              _DetailRow(
                  label: '分析时间',
                  value: result.analyzedAt.toString().substring(0, 19)),
              _DetailRow(
                  label: 'AI模型',
                  value: result.aiProviderId.isNotEmpty
                      ? result.aiProviderId
                      : '本地分析'),
              if (result.extractedTopics != null &&
                  result.extractedTopics.isNotEmpty)
                _DetailRow(
                    label: '内容标签', value: result.extractedTopics.join(', ')),
            ],
          ),
        ),
      ],
    );
  }

  String _getContentTypeName(ContentType type) {
    switch (type) {
      case ContentType.article:
        return '文章';
      case ContentType.comment:
        return '评论';
      case ContentType.video:
        return '视频';
      case ContentType.image:
        return '图片';
      case ContentType.author:
        return '作者信息';
      case ContentType.advertisement:
        return '广告';
    }
  }
}

/// 详情行
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80.w,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 12.sp,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
