// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 自定义模型输入组件
class ModelCustomInput extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSwitchToDropdown;

  const ModelCustomInput({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSwitchToDropdown,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppConstants.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppConstants.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '自定义模型ID',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              if (onSwitchToDropdown != null)
                TextButton(
                  onPressed: onSwitchToDropdown,
                  child: Text('切换到下拉选择', style: TextStyle(fontSize: 12.sp)),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: controller,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: '输入自定义模型ID，如：gpt-4-turbo',
              hintStyle: TextStyle(
                fontSize: 12.sp,
                color: AppConstants.textSecondaryColor,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4.r),
                borderSide: BorderSide(color: AppConstants.dividerColor),
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            ),
            style: TextStyle(fontSize: 12.sp),
          ),
        ],
      ),
    );
  }
}
