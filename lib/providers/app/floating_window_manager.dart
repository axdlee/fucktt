import '../../services/floating_action_service.dart';

/// 悬浮窗管理器 - 负责悬浮窗的显示、隐藏和状态管理
class FloatingWindowManager {
  FloatingWindowManager();

  /// 显示悬浮窗
  Future<bool> showFloatingWindow() async =>
      await FloatingActionService.instance.showFloatingWindow();

  /// 隐藏悬浮窗
  Future<void> hideFloatingWindow() async =>
      await FloatingActionService.instance.hideFloatingWindow();

  /// 初始化回调
  void initCallbacks(Function(String, Map<String, dynamic>) actionCallback) {
    FloatingActionService.instance.setActionCallback(actionCallback);
  }

  /// 恢复悬浮窗状态
  Future<bool> restoreState(bool isActive) async {
    if (isActive) {
      return await showFloatingWindow();
    }
    return true;
  }
}
