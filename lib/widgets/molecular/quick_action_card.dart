// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 快捷操作测试卡片组件
/// 包含举报、屏蔽、点赞、点踩等快捷操作
class QuickActionCard extends StatelessWidget {
  final VoidCallback onReport;
  final VoidCallback onBlock;
  final VoidCallback onLike;
  final VoidCallback onDislike;

  const QuickActionCard({
    super.key,
    required this.onReport,
    required this.onBlock,
    required this.onLike,
    required this.onDislike,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '快捷操作测试',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppConstants.textPrimaryColor,
              ),
            ),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                ElevatedButton.icon(
                  onPressed: onReport,
                  icon: const Icon(Icons.report),
                  label: const Text('举报'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.errorColor,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onBlock,
                  icon: const Icon(Icons.block),
                  label: const Text('屏蔽'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.warningColor,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onLike,
                  icon: const Icon(Icons.thumb_up),
                  label: const Text('点赞'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.successColor,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onDislike,
                  icon: const Icon(Icons.thumb_down),
                  label: const Text('点踩'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.errorColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
