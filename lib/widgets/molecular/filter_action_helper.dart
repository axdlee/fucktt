// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import '../../models/behavior_enums.dart';

/// 过滤动作辅助工具类
class FilterActionHelper {
  FilterActionHelper._();

  /// 获取动作文本
  static String getActionText(FilterAction action) {
    switch (action) {
      case FilterAction.allow:
        return '内容通过';
      case FilterAction.warning:
        return '内容警告';
      case FilterAction.blur:
        return '内容模糊';
      case FilterAction.block:
        return '内容屏蔽';
      case FilterAction.askUser:
        return '询问用户';
    }
  }

  /// 获取动作颜色
  static Color getActionColor(FilterAction action) {
    switch (action) {
      case FilterAction.allow:
        return Colors.green;
      case FilterAction.warning:
        return Colors.orange;
      case FilterAction.blur:
        return Colors.blue;
      case FilterAction.block:
        return Colors.red;
      case FilterAction.askUser:
        return Colors.purple;
    }
  }

  /// 获取动作图标
  static IconData getActionIcon(FilterAction action) {
    switch (action) {
      case FilterAction.allow:
        return Icons.check_circle;
      case FilterAction.warning:
        return Icons.warning;
      case FilterAction.blur:
        return Icons.blur_on;
      case FilterAction.block:
        return Icons.block;
      case FilterAction.askUser:
        return Icons.help;
    }
  }
}
