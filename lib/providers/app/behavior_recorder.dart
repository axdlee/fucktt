// ignore_for_file: avoid_dynamic_calls
import '../../services/behavior_log_service.dart';
import '../../services/storage_service.dart';
import '../../models/behavior_types.dart';
import '../../models/floating_action_models.dart';

/// 行为记录器 - 处理用户行为记录（report/block/mark）
class BehaviorRecorder {
  /// 获取当前用户ID
  static Future<String> getCurrentUserId() async =>
      await StorageService.getUserId() ?? 'default_user';

  /// 记录举报行为
  static Future<void> recordReport(
    Map<String, dynamic> actionData, {
    required Function setError,
  }) async {
    final contentText = actionData['contentText'] as String?;
    final reason = actionData['reason'] as ReportReason?;

    if (contentText != null && reason != null) {
      try {
        await BehaviorLogService.logBehavior(
          userId: await getCurrentUserId(),
          actionType: BehaviorType.report,
          content: contentText,
          contentType: ContentType.article,
          metadata: {'reportReason': reason.description},
        );
      } catch (e) {
        setError('记录举报行为失败: $e');
      }
    }
  }

  /// 记录屏蔽行为
  static Future<void> recordBlock(
    Map<String, dynamic> actionData, {
    required Function setError,
  }) async {
    final contentText = actionData['contentText'] as String?;
    final blockType = actionData['blockType'] as BlockType?;

    if (contentText != null && blockType != null) {
      try {
        await BehaviorLogService.logBehavior(
          userId: await getCurrentUserId(),
          actionType: BehaviorType.block,
          content: contentText,
          contentType: ContentType.article,
          metadata: {'blockType': blockType.description},
        );
      } catch (e) {
        setError('记录屏蔽行为失败: $e');
      }
    }
  }

  /// 记录标记行为
  static Future<void> recordMark(
    Map<String, dynamic> actionData, {
    required Function setError,
  }) async {
    final contentText = actionData['contentText'] as String?;
    final markType = actionData['markType'] as MarkType?;

    if (contentText != null && markType != null) {
      try {
        await BehaviorLogService.logBehavior(
          userId: await getCurrentUserId(),
          actionType: markType.behaviorType,
          content: contentText,
          contentType: ContentType.article,
          metadata: {'markType': markType.description},
        );
      } catch (e) {
        setError('记录标记行为失败: $e');
      }
    }
  }
}
