// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../services/ocr/ocr_strategy.dart';
import '../../services/ocr/ocr_service_status.dart';
import '../atomic/app_card.dart';
import '../../constants/app_constants.dart';

/// OCR策略选择卡片
class OCRStrategySelectionCard extends StatelessWidget {
  final OCRServiceStatus? status;
  final Function(OCRStrategy) onStrategyChanged;

  const OCRStrategySelectionCard({
    super.key,
    required this.status,
    required this.onStrategyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.tune,
                color: AppConstants.primaryColor,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'OCR策略选择',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ...OCRStrategy.values.map((strategy) {
            final isSelected = status?.currentStrategy == strategy;
            return Card(
              margin: EdgeInsets.only(bottom: 8.h),
              color: isSelected
                  ? AppConstants.primaryColor.withValues(alpha: 0.1)
                  : null,
              child: ListTile(
                leading: Radio<OCRStrategy>(
                  // ignore: deprecated_member_use
                  value: strategy,
                  // ignore: deprecated_member_use
                  groupValue: status?.currentStrategy,
                  // ignore: deprecated_member_use
                  onChanged: (value) {
                    if (value != null) {
                      onStrategyChanged(value);
                    }
                  },
                ),
                title: Text(
                  strategy.displayName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  _getStrategyDescription(strategy),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppConstants.textSecondaryColor,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _getStrategyDescription(OCRStrategy strategy) {
    switch (strategy) {
      case OCRStrategy.googleOnly:
        return '仅使用Google ML Kit，需要Google Play服务';
      case OCRStrategy.chineseOnly:
        return '仅使用国产OCR，适合中国大陆用户';
      case OCRStrategy.googleFirst:
        return 'Google优先，失败时使用国产OCR备用';
      case OCRStrategy.chineseFirst:
        return '国产OCR优先，失败时使用Google备用';
      case OCRStrategy.auto:
        return '自动选择最佳方案，根据环境智能切换';
    }
  }
}
