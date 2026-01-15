// ignore_for_file: prefer_final_locals, use_build_context_synchronously
import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';

/// 过滤历史辅助类
class FilterHistoryHelper {
  /// 获取操作颜色
  static Color getActionColor(String action) {
    switch (action) {
      case '允许':
        return AppConstants.successColor;
      case '警告':
        return AppConstants.warningColor;
      case '模糊':
        return AppConstants.infoColor;
      case '拦截':
        return AppConstants.errorColor;
      default:
        return AppConstants.primaryColor;
    }
  }

  /// 格式化时间
  static String formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return '刚刚';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}小时前';
    } else {
      return '${difference.inDays}天前';
    }
  }

  /// 过滤并排序历史记录
  static List<Map<String, dynamic>> filterAndSort(
    List<Map<String, dynamic>> history,
    String selectedFilter,
    String selectedSort,
  ) {
    var filtered = history.where((item) {
      if (selectedFilter == '全部') return true;
      return item['action'] == selectedFilter;
    }).toList();

    // 排序
    filtered.sort((a, b) {
      switch (selectedSort) {
        case '时间升序':
          return (a['timestamp'] as DateTime)
              .compareTo(b['timestamp'] as DateTime);
        case '分数降序':
          return (b['valueScore'] as double)
              .compareTo(a['valueScore'] as double);
        case '分数升序':
          return (a['valueScore'] as double)
              .compareTo(b['valueScore'] as double);
        default: // 时间降序
          return (b['timestamp'] as DateTime)
              .compareTo(a['timestamp'] as DateTime);
      }
    });

    return filtered;
  }
}
