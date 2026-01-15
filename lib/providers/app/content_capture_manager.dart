// ignore_for_file: avoid_dynamic_calls
import '../../services/content_capture_service.dart';

/// 内容捕获管理器 - 处理内容捕获生命周期
class ContentCaptureManager {
  /// 初始化内容捕获回调
  static void initContentCaptureCallbacks({
    required List<CapturedContent> currentContents,
    required Function(List<CapturedContent>) updateContents,
    required Function notifyListeners,
  }) {
    ContentCaptureService.instance.setContentCaptureCallback(
      (CapturedContent content) {
        final newContents = List<CapturedContent>.from(currentContents)
          ..add(content);
        updateContents(newContents);
        notifyListeners();
      },
    );
  }

  /// 开始内容捕获
  static Future<bool> startCapture({
    required Function(bool) updateCaptureState,
    required Future<void> Function() saveState,
    required Function notifyListeners,
    required Function setError,
  }) async {
    try {
      final success = await ContentCaptureService.instance.startCapture();
      if (success) {
        updateCaptureState(true);
        await saveState();
        notifyListeners();
      }
      return success;
    } catch (e) {
      setError('开始内容捕获失败: $e');
      return false;
    }
  }

  /// 停止内容捕获
  static Future<void> stopCapture({
    required Function(bool) updateCaptureState,
    required Function clearContents,
    required Future<void> Function() saveState,
    required Function notifyListeners,
    required Function setError,
  }) async {
    try {
      await ContentCaptureService.instance.stopCapture();
      updateCaptureState(false);
      clearContents();
      await saveState();
      notifyListeners();
    } catch (e) {
      setError('停止内容捕获失败: $e');
    }
  }
}
