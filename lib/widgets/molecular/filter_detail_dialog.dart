// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 过滤详情对话框
class FilterDetailDialog extends StatelessWidget {
  final Map<String, dynamic> item;

  const FilterDetailDialog({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('内容分析详情'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('内容：', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 4.h),
              Text(item['content'] as String),
              SizedBox(height: 12.h),
              Text('价值观分数：${((item['valueScore'] as double) * 100).toInt()}%'),
              SizedBox(height: 8.h),
              Text('情感倾向：${item['sentiment']}'),
              SizedBox(height: 8.h),
              Text('过滤动作：${item['action']}'),
              SizedBox(height: 8.h),
              Text('来源：${item['source']}'),
              SizedBox(height: 12.h),
              const Text('主题标签：',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 4.h),
              Text((item['topics'] as List<String>).join('、')),
              SizedBox(height: 8.h),
              const Text('匹配关键词：',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 4.h),
              Text((item['matchedKeywords'] as List<String>).join('、')),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('关闭'),
        ),
      ],
    );
  }
}
