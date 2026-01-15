// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';
import '../molecular/ai_model_advanced_params.dart';

/// AI模型高级参数配置区域
class AIModelAdvancedParamsSection extends StatelessWidget {
  final double temperature;
  final int maxTokens;
  final double? topP;
  final double? frequencyPenalty;
  final double? presencePenalty;
  final bool initiallyExpanded;
  final ValueChanged<double> onTemperatureChanged;
  final ValueChanged<int> onMaxTokensChanged;
  final ValueChanged<double?> onTopPChanged;
  final ValueChanged<double?> onFrequencyPenaltyChanged;
  final ValueChanged<double?> onPresencePenaltyChanged;
  final VoidCallback onResetToDefaults;
  final ValueChanged<bool>? onExpansionChanged;

  const AIModelAdvancedParamsSection({
    super.key,
    required this.temperature,
    required this.maxTokens,
    this.topP,
    this.frequencyPenalty,
    this.presencePenalty,
    this.initiallyExpanded = false,
    required this.onTemperatureChanged,
    required this.onMaxTokensChanged,
    required this.onTopPChanged,
    required this.onFrequencyPenaltyChanged,
    required this.onPresencePenaltyChanged,
    required this.onResetToDefaults,
    this.onExpansionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Row(
        children: [
          Icon(
            Icons.tune_outlined,
            size: 20.sp,
            color: AppConstants.primaryColor,
          ),
          SizedBox(width: 8.w),
          Text(
            '高级模型参数',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppConstants.textPrimaryColor,
            ),
          ),
        ],
      ),
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      children: [
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AIModelAdvancedParams(
                temperature: temperature,
                maxTokens: maxTokens,
                topP: topP,
                frequencyPenalty: frequencyPenalty,
                presencePenalty: presencePenalty,
                onTemperatureChanged: onTemperatureChanged,
                onMaxTokensChanged: onMaxTokensChanged,
                onTopPChanged: onTopPChanged,
                onFrequencyPenaltyChanged: onFrequencyPenaltyChanged,
                onPresencePenaltyChanged: onPresencePenaltyChanged,
              ),
              SizedBox(height: 16.h),
              // 重置按钮
              OutlinedButton.icon(
                onPressed: onResetToDefaults,
                icon: Icon(Icons.refresh, size: 16.sp),
                label: Text('重置为默认值'),
                style: OutlinedButton.styleFrom(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
