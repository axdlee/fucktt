// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/app_constants.dart';

/// Prompt卡片组件
class PromptCard extends StatelessWidget {
  final Map<String, dynamic> prompt;
  final int index;
  final ValueChanged<bool> onToggleEnabled;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PromptCard({
    super.key,
    required this.prompt,
    required this.index,
    required this.onToggleEnabled,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = prompt['enabled'] as bool;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color:
              isEnabled ? AppConstants.primaryColor : AppConstants.dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prompt['name'] as String,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.textPrimaryColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      prompt['category'] as String,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppConstants.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isEnabled,
                onChanged: (value) async {
                  onToggleEnabled(value);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(value ? 'Prompt已启用' : 'Prompt已禁用'),
                      backgroundColor: AppConstants.successColor,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            prompt['description'] as String,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  '创建于 ${_formatDate(prompt['createdAt'] as DateTime)}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppConstants.textTertiaryColor,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, size: 16.sp),
                onSelected: (action) {
                  switch (action) {
                    case 'view':
                      onView();
                      break;
                    case 'edit':
                      onEdit();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  _buildMenuItem('view', '查看', Icons.visibility_outlined),
                  _buildMenuItem('edit', '编辑', Icons.edit_outlined),
                  _buildMenuItem('delete', '删除', Icons.delete_outline,
                      isDanger: true),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildMenuItem(
      String value, String label, IconData icon,
      {bool isDanger = false}) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon,
              size: 16.sp, color: isDanger ? AppConstants.errorColor : null),
          SizedBox(width: 8.w),
          Text(label,
              style: TextStyle(
                  fontSize: 12.sp,
                  color: isDanger ? AppConstants.errorColor : null)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}-${date.day}';
  }
}
