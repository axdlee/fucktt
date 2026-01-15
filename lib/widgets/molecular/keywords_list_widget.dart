// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';

/// 关键词列表组件
///
/// 用于显示黑白名单关键词列表
class KeywordsListWidget extends StatelessWidget {
  const KeywordsListWidget({
    super.key,
    required this.title,
    required this.keywords,
    required this.color,
    required this.onAdd,
    required this.onRemove,
  });

  /// 标题（如"黑名单"、"白名单"）
  final String title;

  /// 关键词列表
  final List<String> keywords;

  /// 主题颜色
  final Color color;

  /// 添加关键词回调
  final Function(String) onAdd;

  /// 移除关键词回调
  final Function(String) onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
            const Spacer(),
            IconButton(
              icon: Icon(Icons.add, size: 16.sp),
              onPressed: () => _showAddKeywordDialog(context),
              constraints: BoxConstraints(minWidth: 24.w, minHeight: 24.h),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
        SizedBox(height: 8.h),
        if (keywords.isEmpty)
          Text(
            '暂无关键词',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppConstants.textTertiaryColor,
            ),
          )
        else
          Wrap(
            spacing: 4.w,
            runSpacing: 4.h,
            children: keywords.map((keyword) {
              return Chip(
                label: Text(
                  keyword,
                  style: TextStyle(fontSize: 11.sp),
                ),
                deleteIcon: Icon(Icons.close, size: 14.sp),
                onDeleted: () => onRemove(keyword),
                backgroundColor: color.withValues(alpha: 0.1),
                deleteIconColor: color,
              );
            }).toList(),
          ),
      ],
    );
  }

  /// 显示添加关键词对话框
  void _showAddKeywordDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('添加$title关键词'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '输入关键词',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                onAdd(controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }
}
