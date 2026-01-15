// ignore_for_file: prefer_const_literals_to_create_immutables, use_build_context_synchronously, prefer_final_locals, prefer_const_constructors, unawaited_futures, unnecessary_to_list_in_spreads, unused_element
// ignore_for_file: unnecessary_import
import 'dart:ui';
import 'package:flutter/material.dart';

/// 线性图表绘制器
class LineChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final Color lineColor;

  LineChartPainter({
    required this.data,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path();

    // 找到最大值用于归一化
    final maxValue = data
        .map((d) => d['count'] as int)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();

    if (maxValue == 0) return;

    // 绘制线条
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y =
          size.height - ((data[i]['count'] as int) / maxValue) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    // 绘制点
    final pointPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y =
          size.height - ((data[i]['count'] as int) / maxValue) * size.height;
      canvas.drawCircle(Offset(x, y), 3.0, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
