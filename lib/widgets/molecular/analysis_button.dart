// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 分析按钮组件
class AnalysisButton extends StatelessWidget {
  final bool isAnalyzing;
  final VoidCallback onPressed;

  const AnalysisButton({
    super.key,
    required this.isAnalyzing,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isAnalyzing ? null : onPressed,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: isAnalyzing ? _buildLoadingContent() : _buildNormalContent(),
      ),
    );
  }

  Widget _buildLoadingContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 20.w,
          height: 20.h,
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
        SizedBox(width: 12.w),
        Text(
          '正在分析中...',
          style: TextStyle(fontSize: 16.sp),
        ),
      ],
    );
  }

  Widget _buildNormalContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.psychology),
        SizedBox(width: 8.w),
        Text(
          '🚀 开始价值观分析',
          style: TextStyle(fontSize: 16.sp),
        ),
      ],
    );
  }
}
