// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';
import '../atomic/line_chart_painter.dart';

/// 简单的线性图表组件
class SimpleLineChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final Color lineColor;
  final double height;

  const SimpleLineChart({
    super.key,
    required this.data,
    this.lineColor = AppConstants.primaryColor,
    this.height = 80.0,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        height: height.h,
        decoration: BoxDecoration(
          color: AppConstants.backgroundColor,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Center(
          child: Text(
            '暂无数据',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppConstants.textTertiaryColor,
            ),
          ),
        ),
      );
    }

    return Container(
      height: height.h,
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: AppConstants.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: CustomPaint(
        size: Size.infinite,
        painter: LineChartPainter(
          data: data,
          lineColor: lineColor,
        ),
      ),
    );
  }
}
