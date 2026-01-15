// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';

import '../../constants/app_constants.dart';

/// 价值观配置对话框组件
///
/// 提供价值观相关的对话框
class ValuesConfigDialogs {
  /// 显示删除确认对话框
  static Future<bool> showDeleteConfirmDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除价值观'),
        content: const Text('确定要删除这个价值观模板吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// 显示导入确认对话框
  static Future<bool> showImportConfirmDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('导入配置'),
        content: const Text('请选择要导入的配置文件。导入后将覆盖现有配置。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('选择文件'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// 显示重置确认对话框
  static Future<bool> showResetConfirmDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置为默认'),
        content: const Text('确定要重置所有价值观配置为默认设置吗？这将清除所有自定义配置。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('重置'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// 显示帮助对话框
  static Future<void> showHelpDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('使用帮助'),
        content: const SingleChildScrollView(
          child: Text(
            '价值观配置帮助：\n\n'
            '1. 在"我的价值观"中管理已启用的价值观模板\n'
            '2. 在"模板库"中浏览和添加新的价值观模板\n'
            '3. 在"个人档案"中查看分析报告和管理黑白名单\n\n'
            '• 滑动调节权重来改变价值观的重要性\n'
            '• 使用黑名单屏蔽不想看到的内容\n'
            '• 使用白名单确保重要内容不被过滤',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('了解'),
          ),
        ],
      ),
    );
  }

  /// 显示成功SnackBar
  static void showSuccessSnackBar(
    BuildContext context,
    String message,
  ) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.successColor,
      ),
    );
  }

  /// 显示错误SnackBar
  static void showErrorSnackBar(
    BuildContext context,
    String message,
  ) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.errorColor,
      ),
    );
  }

  /// 显示警告SnackBar
  static void showWarningSnackBar(
    BuildContext context,
    String message,
  ) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.warningColor,
      ),
    );
  }
}
