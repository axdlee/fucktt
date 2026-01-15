// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';
import '../atomic/app_card.dart';

/// 过滤策略设置组件
///
/// 用于显示过滤级别选择、置信度阈值和快速操作按钮
class FilterStrategySectionWidget extends StatefulWidget {
  const FilterStrategySectionWidget({
    super.key,
    required this.filterLevel,
    required this.confidenceThreshold,
    required this.onLevelChanged,
    required this.onThresholdChanged,
    required this.onPreview,
    required this.onReset,
  });

  /// 当前过滤级别
  final FilterLevel filterLevel;

  /// 置信度阈值 (0.3 - 0.95)
  final double confidenceThreshold;

  /// 过滤级别改变回调
  final Function(FilterLevel) onLevelChanged;

  /// 阈值改变回调
  final Function(double) onThresholdChanged;

  /// 预览回调
  final VoidCallback onPreview;

  /// 重置回调
  final VoidCallback onReset;

  @override
  State<FilterStrategySectionWidget> createState() =>
      _FilterStrategySectionWidgetState();
}

class _FilterStrategySectionWidgetState
    extends State<FilterStrategySectionWidget> {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '过滤策略设置',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimaryColor,
            ),
          ),

          SizedBox(height: 16.h),

          // 过滤级别选择
          Text(
            '过滤级别',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppConstants.textSecondaryColor,
            ),
          ),

          SizedBox(height: 8.h),

          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: FilterLevel.values.map((level) {
              final isSelected = widget.filterLevel == level;
              return ChoiceChip(
                label: Text(
                  _getFilterLevelText(level),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: isSelected
                        ? Colors.white
                        : AppConstants.textPrimaryColor,
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    widget.onLevelChanged(level);
                  }
                },
                selectedColor: AppConstants.primaryColor,
                backgroundColor: Colors.grey[100],
              );
            }).toList(),
          ),

          SizedBox(height: 16.h),

          // 过滤级别说明
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: _getFilterLevelColor(widget.filterLevel)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: _getFilterLevelColor(widget.filterLevel)
                    .withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _getFilterLevelIcon(widget.filterLevel),
                  color: _getFilterLevelColor(widget.filterLevel),
                  size: 16.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    _getFilterLevelDescription(widget.filterLevel),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppConstants.textSecondaryColor,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // 置信度阈值
          Text(
            '置信度阈值: ${(widget.confidenceThreshold * 100).toInt()}%',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppConstants.textSecondaryColor,
            ),
          ),

          SizedBox(height: 8.h),

          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppConstants.primaryColor,
              inactiveTrackColor:
                  AppConstants.primaryColor.withValues(alpha: 0.2),
              thumbColor: AppConstants.primaryColor,
              overlayColor: AppConstants.primaryColor.withValues(alpha: 0.1),
              trackHeight: 4.h,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.r),
            ),
            child: Slider(
              value: widget.confidenceThreshold,
              min: 0.3,
              max: 0.95,
              divisions: 13,
              onChanged: widget.onThresholdChanged,
            ),
          ),

          SizedBox(height: 8.h),

          Text(
            '当AI分析结果的置信度低于此阈值时，会提示用户确认',
            style: TextStyle(
              fontSize: 11.sp,
              color: AppConstants.textTertiaryColor,
            ),
          ),

          SizedBox(height: 16.h),

          // 快速操作按钮
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onPreview,
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('实时预览'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppConstants.primaryColor,
                    side: BorderSide(color: AppConstants.primaryColor),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onReset,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('重置策略'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 获取过滤级别文本
  String _getFilterLevelText(FilterLevel level) {
    switch (level) {
      case FilterLevel.strict:
        return '严格';
      case FilterLevel.balanced:
        return '平衡';
      case FilterLevel.relaxed:
        return '宽松';
      case FilterLevel.custom:
        return '自定义';
    }
  }

  /// 获取过滤级别颜色
  Color _getFilterLevelColor(FilterLevel level) {
    switch (level) {
      case FilterLevel.strict:
        return AppConstants.errorColor;
      case FilterLevel.balanced:
        return AppConstants.primaryColor;
      case FilterLevel.relaxed:
        return AppConstants.successColor;
      case FilterLevel.custom:
        return AppConstants.accentColor;
    }
  }

  /// 获取过滤级别图标
  IconData _getFilterLevelIcon(FilterLevel level) {
    switch (level) {
      case FilterLevel.strict:
        return Icons.security;
      case FilterLevel.balanced:
        return Icons.balance;
      case FilterLevel.relaxed:
        return Icons.sentiment_satisfied;
      case FilterLevel.custom:
        return Icons.tune;
    }
  }

  /// 获取过滤级别描述
  String _getFilterLevelDescription(FilterLevel level) {
    switch (level) {
      case FilterLevel.strict:
        return '严格模式会过滤更多内容，可能误判但保证安全性。适合对内容质量要求极高的场景。';
      case FilterLevel.balanced:
        return '平衡模式在准确性和过滤强度之间取得平衡，推荐大多数用户使用。';
      case FilterLevel.relaxed:
        return '宽松模式允许更多内容通过，减少误判但可能漏掉一些不良内容。';
      case FilterLevel.custom:
        return '自定义模式允许您手动调整所有参数，满足个性化需求。';
    }
  }
}
