// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/behavior_enums.dart';

/// 过滤动作卡片组件
/// 显示AI分析结果和建议的过滤动作
class FilterActionCard extends StatelessWidget {
  final FilterAction action;

  const FilterActionCard({
    super.key,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getActionConfig(action);

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: config.textColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(config.icon, color: config.textColor, size: 24.w),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config.text,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: config.textColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  config.description,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: config.textColor.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _ActionConfig _getActionConfig(FilterAction action) {
    switch (action) {
      case FilterAction.allow:
        return _ActionConfig(
          backgroundColor: Colors.green.shade100,
          textColor: Colors.green.shade800,
          icon: Icons.check_circle,
          text: '✅ 内容通过',
          description: '内容符合用户价值观，正常显示',
        );
      case FilterAction.warning:
        return _ActionConfig(
          backgroundColor: Colors.orange.shade100,
          textColor: Colors.orange.shade800,
          icon: Icons.warning,
          text: '⚠️ 内容警告',
          description: '内容可能存在争议，需要用户判断',
        );
      case FilterAction.blur:
        return _ActionConfig(
          backgroundColor: Colors.blue.shade100,
          textColor: Colors.blue.shade800,
          icon: Icons.blur_on,
          text: '🔍 内容模糊',
          description: '内容被模糊处理，用户可选择查看',
        );
      case FilterAction.block:
        return _ActionConfig(
          backgroundColor: Colors.red.shade100,
          textColor: Colors.red.shade800,
          icon: Icons.block,
          text: '🚫 内容屏蔽',
          description: '内容不符合用户价值观，建议屏蔽',
        );
      case FilterAction.askUser:
        return _ActionConfig(
          backgroundColor: Colors.purple.shade100,
          textColor: Colors.purple.shade800,
          icon: Icons.help,
          text: '❓ 询问用户',
          description: '系统不确定，需要用户决定',
        );
    }
  }
}

class _ActionConfig {
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final String text;
  final String description;

  const _ActionConfig({
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
    required this.text,
    required this.description,
  });
}
