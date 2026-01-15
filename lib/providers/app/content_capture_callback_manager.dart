// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/foundation.dart';

import '../../services/content_capture_service.dart';

/// 应用提供商内容捕获回调管理器
class AppContentCaptureCallbackManager {
  /// 初始化内容捕获回调
  static void initCallbacks({
    required void Function(CapturedContent) onCaptured,
    required List<CapturedContent> currentContents,
    required void Function(List<CapturedContent>) updateContents,
    required VoidCallback notifyListeners,
  }) {
    ContentCaptureService.instance.setContentCaptureCallback((content) {
      final updated = [...currentContents, content];
      updateContents(updated);
      notifyListeners();
    });
  }
}
