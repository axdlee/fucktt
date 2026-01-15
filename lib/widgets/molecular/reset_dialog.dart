// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';

/// 重置设置对话框组件
/// 确认重置所有设置的对话框
class ResetDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const ResetDialog({
    super.key,
    required this.onConfirm,
  });

  static Future<void> show(BuildContext context,
      {VoidCallback? onConfirm}) async {
    return showDialog(
      context: context,
      builder: (context) => ResetDialog(
        onConfirm: onConfirm ?? () {},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('确认重置'),
      content: const Text('这将恢复所有设置为默认值，操作不可撤销。是否继续？'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          style: TextButton.styleFrom(
            foregroundColor: AppConstants.errorColor,
          ),
          child: const Text('确定'),
        ),
      ],
    );
  }
}
