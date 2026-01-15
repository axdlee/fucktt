// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 价值观关键词列表组件
class ValueKeywordsList extends StatelessWidget {
  final List<String> keywords;
  final List<String> negativeKeywords;

  const ValueKeywordsList({
    super.key,
    required this.keywords,
    required this.negativeKeywords,
  });

  @override
  Widget build(BuildContext context) {
    final allKeywords = [
      ...keywords.map((k) => {'text': k, 'type': 'positive'}),
      ...negativeKeywords.map((k) => {'text': k, 'type': 'negative'}),
    ];

    if (allKeywords.isEmpty) {
      return Text(
        '暂无关键词',
        style: TextStyle(
          fontSize: 12.sp,
          color: AppConstants.textTertiaryColor,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return Wrap(
      spacing: 4.w,
      runSpacing: 4.h,
      children: allKeywords.take(6).map((keyword) {
        final isPositive = keyword['type'] == 'positive';
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: isPositive
                ? AppConstants.successColor.withValues(alpha: 0.1)
                : AppConstants.errorColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            keyword['text'] as String,
            style: TextStyle(
              fontSize: 10.sp,
              color: isPositive
                  ? AppConstants.successColor
                  : AppConstants.errorColor,
            ),
          ),
        );
      }).toList(),
    );
  }
}
