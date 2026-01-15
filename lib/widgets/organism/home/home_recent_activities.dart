// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../constants/app_constants.dart';
import '../../../models/behavior_log_model.dart';
import '../../../models/behavior_types.dart';
import '../../../providers/content_provider.dart';
import '../../atomic/app_card.dart';

/// 主页最近活动区域组件
class HomeRecentActivities extends StatelessWidget {
  const HomeRecentActivities({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ContentProvider>(
      builder: (context, contentProvider, child) {
        final recentBehaviors =
            contentProvider.recentBehaviors.take(5).toList();

        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '最近活动',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              SizedBox(height: 16.h),
              if (recentBehaviors.isEmpty)
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: Text(
                      '暂无活动记录',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppConstants.textTertiaryColor,
                      ),
                    ),
                  ),
                )
              else
                ...recentBehaviors
                    .map((behavior) => _ActivityItem(behavior: behavior)),
            ],
          ),
        );
      },
    );
  }
}

class _ActivityItem extends StatelessWidget {
  final BehaviorLogModel behavior;

  const _ActivityItem({required this.behavior});

  @override
  Widget build(BuildContext context) {
    final iconData = _getIcon(behavior.actionType);
    final color = _getColor(behavior.actionType);

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(iconData, color: color, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getActionDescription(behavior.actionType),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
                Text(
                  behavior.content.length > 50
                      ? '${behavior.content.substring(0, 50)}...'
                      : behavior.content,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppConstants.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatTimeAgo(behavior.timestamp),
            style: TextStyle(
              fontSize: 11.sp,
              color: AppConstants.textTertiaryColor,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(BehaviorType action) {
    switch (action) {
      case BehaviorType.like:
        return Icons.thumb_up_outlined;
      case BehaviorType.dislike:
        return Icons.thumb_down_outlined;
      case BehaviorType.report:
        return Icons.report_outlined;
      case BehaviorType.block:
        return Icons.block_outlined;
      default:
        return Icons.visibility_outlined;
    }
  }

  Color _getColor(BehaviorType action) {
    switch (action) {
      case BehaviorType.like:
        return AppConstants.successColor;
      case BehaviorType.dislike:
      case BehaviorType.block:
        return AppConstants.errorColor;
      case BehaviorType.report:
        return AppConstants.warningColor;
      default:
        return AppConstants.infoColor;
    }
  }

  String _getActionDescription(BehaviorType action) {
    switch (action) {
      case BehaviorType.like:
        return '点赞了内容';
      case BehaviorType.dislike:
        return '点踩了内容';
      case BehaviorType.report:
        return '举报了内容';
      case BehaviorType.block:
        return '屏蔽了内容';
      case BehaviorType.share:
        return '分享了内容';
      case BehaviorType.bookmark:
        return '收藏了内容';
      default:
        return '查看了内容';
    }
  }

  String _formatTimeAgo(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return '刚刚';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}小时前';
    } else {
      return '${difference.inDays}天前';
    }
  }
}
