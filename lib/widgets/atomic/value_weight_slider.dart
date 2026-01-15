// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 价值观权重滑块组件
class ValueWeightSlider extends StatelessWidget {
  final double weight;
  final ValueChanged<double>? onWeightChanged;

  const ValueWeightSlider({
    super.key,
    required this.weight,
    this.onWeightChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '重要程度',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppConstants.textSecondaryColor,
              ),
            ),
            Text(
              '${(weight * 100).toInt()}%',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppConstants.primaryColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Builder(
          builder: (context) => SliderTheme(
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
              value: weight,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              onChanged: onWeightChanged,
            ),
          ),
        ),
      ],
    );
  }
}
