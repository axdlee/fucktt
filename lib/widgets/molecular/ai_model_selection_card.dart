// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../atomic/app_card.dart';
import '../organism/ai_model_selector.dart';

/// AI模型选择卡片组件
class AIModelSelectionCard extends StatelessWidget {
  final String? selectedProviderId;
  final String? selectedModelId;
  final void Function(String?, String?) onModelChanged;

  const AIModelSelectionCard({
    super.key,
    this.selectedProviderId,
    this.selectedModelId,
    required this.onModelChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🤖 AI模型选择',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '选择用于内容分析的AI服务和模型：',
            style: TextStyle(
              fontSize: 14.sp,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 12.h),
          AIModelSelector(
            selectedProviderId: selectedProviderId,
            selectedModelId: selectedModelId,
            onModelChanged: onModelChanged,
          ),
        ],
      ),
    );
  }
}
