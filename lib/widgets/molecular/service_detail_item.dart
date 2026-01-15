// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 服务详情项组件
/// 显示单个AI服务的详细信息（状态、名称、优先级等）
class ServiceDetailItem extends StatelessWidget {
  final String name;
  final bool healthy;
  final bool enabled;
  final int priority;
  final String? lastCheck;

  const ServiceDetailItem({
    super.key,
    required this.name,
    required this.healthy,
    required this.enabled,
    required this.priority,
    this.lastCheck,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppConstants.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          // 状态指示器
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color:
                  healthy ? AppConstants.successColor : AppConstants.errorColor,
              shape: BoxShape.circle,
            ),
          ),

          SizedBox(width: 12.w),

          // 服务信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: enabled
                        ? AppConstants.textPrimaryColor
                        : AppConstants.textTertiaryColor,
                  ),
                ),
                if (lastCheck != null)
                  Text(
                    '最后检查: ${_formatDateTime(lastCheck!)}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppConstants.textTertiaryColor,
                    ),
                  ),
              ],
            ),
          ),

          // 优先级标签
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              '优先级 $priority',
              style: TextStyle(
                fontSize: 11.sp,
                color: AppConstants.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 格式化日期时间
  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 1) {
        return '刚刚';
      } else if (difference.inHours < 1) {
        return '${difference.inMinutes}分钟前';
      } else if (difference.inDays < 1) {
        return '${difference.inHours}小时前';
      } else {
        return '${difference.inDays}天前';
      }
    } catch (e) {
      return '未知时间';
    }
  }
}
