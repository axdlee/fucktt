// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../atomic/app_card.dart';

/// 过滤测试说明组件
/// 显示价值观过滤模拟测试的功能说明
class FilterTestDescription extends StatelessWidget {
  const FilterTestDescription({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.science, color: Theme.of(context).colorScheme.primary),
              SizedBox(width: 8.w),
              Text(
                '功能模拟测试',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            '这个测试模拟了完整的今日头条内容价值观过滤流程：\n'
            '1. 📱 内容获取：模拟OCR识别或无障碍服务获取的文本\n'
            '2. 🧠 本地分析：基于用户设定的价值观模板进行初步匹配\n'
            '3. 🤖 AI增强：调用AI服务进行深度语义分析\n'
            '4. ⚖️ 决策过滤：根据分析结果决定显示、警告或屏蔽\n'
            '5. 📊 行为记录：记录用户行为数据以改进AI模型',
            style: TextStyle(
              fontSize: 14.sp,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
