// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';
import 'filter_history_helper.dart';

/// 过滤历史卡片组件
class FilterHistoryCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onShowDetail;

  const FilterHistoryCard({
    super.key,
    required this.item,
    required this.onShowDetail,
  });

  @override
  Widget build(BuildContext context) {
    final action = item['action'] as String;
    final valueScore = item['valueScore'] as double;
    final actionColor = FilterHistoryHelper.getActionColor(action);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: actionColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头部信息
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: actionColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  action,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: actionColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  '${(valueScore * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppConstants.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                FilterHistoryHelper.formatTimeAgo(
                    item['timestamp'] as DateTime),
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppConstants.textTertiaryColor,
                ),
              ),
            ],
          ),

          SizedBox(height: 8.h),

          // 内容
          Text(
            item['content'] as String,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppConstants.textPrimaryColor,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          SizedBox(height: 8.h),

          // 标签和关键词
          Wrap(
            spacing: 6.w,
            runSpacing: 4.h,
            children: [
              ...((item['topics'] as List<String>).map(
                (topic) => Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: AppConstants.accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    topic,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppConstants.accentColor,
                    ),
                  ),
                ),
              )),
            ],
          ),

          SizedBox(height: 8.h),

          // 底部信息
          Row(
            children: [
              Icon(
                Icons.source_outlined,
                size: 14.sp,
                color: AppConstants.textTertiaryColor,
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  item['source'] as String,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppConstants.textTertiaryColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 16.w),
              Icon(
                Icons.sentiment_satisfied_outlined,
                size: 14.sp,
                color: AppConstants.textTertiaryColor,
              ),
              SizedBox(width: 4.w),
              Text(
                item['sentiment'] as String,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppConstants.textTertiaryColor,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onShowDetail,
                child: Text('详情', style: TextStyle(fontSize: 11.sp)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
