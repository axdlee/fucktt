// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';
import 'priority_adjust_dialog.dart';
import 'models_list_dialog.dart';

/// Provider操作按钮组件
class ProviderActionButtons extends StatelessWidget {
  final AIProviderModel provider;
  final VoidCallback? onTest;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final Function(int)? onPriorityChanged;

  const ProviderActionButtons({
    super.key,
    required this.provider,
    this.onTest,
    this.onEdit,
    this.onDelete,
    this.onPriorityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 测试连接
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onTest,
            icon: Icon(Icons.speed, size: 16.sp),
            label: const Text('测试'),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              side: BorderSide(color: AppConstants.primaryColor),
            ),
          ),
        ),

        SizedBox(width: 8.w),

        // 编辑
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined, size: 16.sp),
            label: const Text('编辑'),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              side: BorderSide(color: AppConstants.textTertiaryColor),
            ),
          ),
        ),

        SizedBox(width: 8.w),

        // 更多操作
        PopupMenuButton<String>(
          onSelected: (action) => _handleAction(context, action),
          icon: Icon(
            Icons.more_horiz,
            color: AppConstants.textSecondaryColor,
            size: 20.sp,
          ),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'priority',
              child: Row(
                children: [
                  Icon(Icons.low_priority),
                  SizedBox(width: 8),
                  Text('调整优先级'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'models',
              child: Row(
                children: [
                  Icon(Icons.model_training),
                  SizedBox(width: 8),
                  Text('查看模型'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, color: Colors.red),
                  SizedBox(width: 8),
                  Text('删除', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _handleAction(BuildContext context, String action) {
    switch (action) {
      case 'priority':
        showDialog(
          context: context,
          builder: (context) => PriorityAdjustDialog(
            provider: provider,
            onPriorityChanged: onPriorityChanged,
          ),
        );
        break;
      case 'models':
        showDialog(
          context: context,
          builder: (context) => ModelsListDialog(provider: provider),
        );
        break;
      case 'delete':
        onDelete?.call();
        break;
    }
  }
}
