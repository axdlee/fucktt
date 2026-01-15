// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';
import '../atomic/app_card.dart';

/// 配置管理组件
///
/// 用于显示重置、帮助等更多选项
class ConfigManagementWidget extends StatelessWidget {
  const ConfigManagementWidget({
    super.key,
    required this.onResetToDefault,
    required this.onShowHelp,
  });

  /// 重置为默认配置回调
  final VoidCallback onResetToDefault;

  /// 显示帮助回调
  final VoidCallback onShowHelp;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '更多选项',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          SizedBox(height: 16.h),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('重置为默认'),
            subtitle: const Text('清除所有自定义配置'),
            onTap: () {
              _showResetDialog(context, onResetToDefault);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('使用帮助'),
            subtitle: const Text('了解如何使用价值观配置'),
            onTap: onShowHelp,
          ),
        ],
      ),
    );
  }

  /// 显示重置确认对话框
  void _showResetDialog(BuildContext context, VoidCallback onReset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置为默认'),
        content: const Text('确定要重置所有价值观配置为默认设置吗？这将清除所有自定义配置。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              onReset();
            },
            child: const Text('重置'),
          ),
        ],
      ),
    );
  }
}
