// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';

/// AI模型高级参数配置组件
class AIModelAdvancedParams extends StatelessWidget {
  final double temperature;
  final int maxTokens;
  final double? topP;
  final double? frequencyPenalty;
  final double? presencePenalty;
  final ValueChanged<double> onTemperatureChanged;
  final ValueChanged<int> onMaxTokensChanged;
  final ValueChanged<double?> onTopPChanged;
  final ValueChanged<double?> onFrequencyPenaltyChanged;
  final ValueChanged<double?> onPresencePenaltyChanged;

  const AIModelAdvancedParams({
    super.key,
    required this.temperature,
    required this.maxTokens,
    this.topP,
    this.frequencyPenalty,
    this.presencePenalty,
    required this.onTemperatureChanged,
    required this.onMaxTokensChanged,
    required this.onTopPChanged,
    required this.onFrequencyPenaltyChanged,
    required this.onPresencePenaltyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Temperature
        _buildParamSlider(
          context: context,
          label: 'Temperature (温度）',
          value: temperature,
          min: 0,
          max: 2,
          divisions: 20,
          displayValue: temperature.toStringAsFixed(2),
          description: '控制输出的随机性，值越高越随机',
          onChanged: onTemperatureChanged,
        ),
        SizedBox(height: 16.h),
        // Max Tokens
        _buildParamSlider(
          context: context,
          label: 'Max Tokens (最大令牌）',
          value: maxTokens.toDouble(),
          min: 1,
          max: 8192,
          divisions: 8191,
          displayValue: maxTokens.toString(),
          description: '限制单次回复的最大令牌数',
          onChanged: (value) => onMaxTokensChanged(value.toInt()),
        ),
        SizedBox(height: 16.h),
        // Top P
        _buildParamSlider(
          context: context,
          label: 'Top P',
          value: topP ?? 1.0,
          min: 0,
          max: 1,
          divisions: 10,
          displayValue: topP?.toStringAsFixed(2) ?? '-',
          description: '控制输出的集中程度',
          onChanged: onTopPChanged,
        ),
        SizedBox(height: 16.h),
        // Frequency Penalty
        _buildParamSlider(
          context: context,
          label: 'Frequency Penalty (频率惩罚）',
          value: frequencyPenalty ?? 0.0,
          min: -2,
          max: 2,
          divisions: 40,
          displayValue: frequencyPenalty?.toStringAsFixed(2) ?? '-',
          description: '降低重复词语的出现频率',
          onChanged: onFrequencyPenaltyChanged,
        ),
        SizedBox(height: 16.h),
        // Presence Penalty
        _buildParamSlider(
          context: context,
          label: 'Presence Penalty (存在惩罚）',
          value: presencePenalty ?? 0.0,
          min: -2,
          max: 2,
          divisions: 40,
          displayValue: presencePenalty?.toStringAsFixed(2) ?? '-',
          description: '降低重复话题的出现频率',
          onChanged: onPresencePenaltyChanged,
        ),
      ],
    );
  }

  /// 构建参数滑块
  Widget _buildParamSlider({
    required BuildContext context,
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String displayValue,
    required String description,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppConstants.textPrimaryColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppConstants.textTertiaryColor,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              displayValue,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppConstants.primaryColor,
              ),
            ),
          ],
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
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10.r),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
