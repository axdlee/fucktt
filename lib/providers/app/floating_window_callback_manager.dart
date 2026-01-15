// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import '../../services/floating_action_service.dart';
import 'floating_action_handler.dart';

/// 应用提供商悬浮窗回调管理器
class AppFloatingWindowCallbackManager {
  /// 初始化悬浮窗回调
  static void initCallbacks({
    required Future<void> Function(Map<String, dynamic>) onReport,
    required Future<void> Function(Map<String, dynamic>) onBlock,
    required Future<void> Function(Map<String, dynamic>) onMark,
    required VoidCallback notifyListeners,
  }) {
    FloatingActionService.instance.setActionCallback(
        (actionType, actionData) => FloatingActionHandler.handleAction(
              actionType,
              actionData,
              onReport: onReport,
              onBlock: onBlock,
              onMark: onMark,
              notifyListeners: notifyListeners,
            ));
  }
}
