// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/foundation.dart';

/// 悬浮窗动作处理管理器
class FloatingActionHandler {
  /// 处理悬浮窗动作
  static Map<String, dynamic> handleAction(
    String actionType,
    Map<String, dynamic> actionData, {
    required Future<void> Function(Map<String, dynamic>) onReport,
    required Future<void> Function(Map<String, dynamic>) onBlock,
    required Future<void> Function(Map<String, dynamic>) onMark,
    required VoidCallback notifyListeners,
  }) {
    switch (actionType) {
      case 'report':
        onReport(actionData).then((_) => notifyListeners());
        break;
      case 'block':
        onBlock(actionData).then((_) => notifyListeners());
        break;
      case 'mark':
        onMark(actionData).then((_) => notifyListeners());
        break;
      case 'openSettings':
        break;
      case 'positionChanged':
        break;
    }
    return {};
  }
}
