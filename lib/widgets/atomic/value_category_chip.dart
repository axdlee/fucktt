// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 价值观分类标签组件
class ValueCategoryChip extends StatelessWidget {
  final String category;

  const ValueCategoryChip({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: _getCategoryColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 11.sp,
          color: _getCategoryColor(),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// 获取分类颜色
  Color _getCategoryColor() {
    switch (category) {
      case '政治立场':
        return Colors.red;
      case '社会价值':
        return Colors.blue;
      case '经济观念':
        return Colors.green;
      case '文化认同':
        return Colors.purple;
      case '环保意识':
        return Colors.teal;
      case '生活方式':
        return Colors.orange;
      case '道德观念':
        return Colors.pink;
      case '教育理念':
        return Colors.indigo;
      default:
        return AppConstants.primaryColor;
    }
  }
}
