// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/app_provider.dart';
import '../services/floating_action_service.dart';
import '../services/content_capture_service.dart';
import '../models/floating_action_models.dart';

/// 悬浮窗测试动作辅助类
class FloatingWindowTestActions {
  final BuildContext context;
  final ValueNotifier<bool> isTestingNotifier;
  final ValueNotifier<String> testResultNotifier;

  FloatingWindowTestActions({
    required this.context,
    required this.isTestingNotifier,
    required this.testResultNotifier,
  });

  /// 测试显示悬浮窗
  Future<void> testShowFloatingWindow() async {
    isTestingNotifier.value = true;
    testResultNotifier.value = '正在显示悬浮窗...';

    try {
      final appProvider = context.read<AppProvider>();
      final success = await appProvider.showFloatingWindow();
      testResultNotifier.value = success ? '悬浮窗显示成功' : '悬浮窗显示失败';
    } catch (e) {
      testResultNotifier.value = '悬浮窗显示失败: $e';
    } finally {
      isTestingNotifier.value = false;
    }
  }

  /// 测试隐藏悬浮窗
  Future<void> testHideFloatingWindow() async {
    isTestingNotifier.value = true;
    testResultNotifier.value = '正在隐藏悬浮窗...';

    try {
      final appProvider = context.read<AppProvider>();
      await appProvider.hideFloatingWindow();
      testResultNotifier.value = '悬浮窗隐藏成功';
    } catch (e) {
      testResultNotifier.value = '悬浮窗隐藏失败: $e';
    } finally {
      isTestingNotifier.value = false;
    }
  }

  /// 测试更新悬浮窗位置
  Future<void> testUpdateFloatingWindowPosition() async {
    isTestingNotifier.value = true;
    testResultNotifier.value = '正在更新悬浮窗位置...';

    try {
      await FloatingActionService.instance
          .updateFloatingWindowPosition(100, 200);
      testResultNotifier.value = '悬浮窗位置更新成功 (x: 100, y: 200)';
    } catch (e) {
      testResultNotifier.value = '悬浮窗位置更新失败: $e';
    } finally {
      isTestingNotifier.value = false;
    }
  }

  /// 测试更新悬浮窗透明度
  Future<void> testUpdateFloatingWindowOpacity() async {
    isTestingNotifier.value = true;
    testResultNotifier.value = '正在更新悬浮窗透明度...';

    try {
      await FloatingActionService.instance.updateFloatingWindowOpacity(0.8);
      testResultNotifier.value = '悬浮窗透明度更新成功 (0.8)';
    } catch (e) {
      testResultNotifier.value = '悬浮窗透明度更新失败: $e';
    } finally {
      isTestingNotifier.value = false;
    }
  }

  /// 测试显示快捷菜单
  Future<void> testShowQuickMenu() async {
    isTestingNotifier.value = true;
    testResultNotifier.value = '正在显示快捷菜单...';

    try {
      await FloatingActionService.instance.showQuickMenu();
      testResultNotifier.value = '快捷菜单显示成功';
    } catch (e) {
      testResultNotifier.value = '快捷菜单显示失败: $e';
    } finally {
      isTestingNotifier.value = false;
    }
  }

  /// 测试开始内容捕获
  Future<void> testStartContentCapture() async {
    isTestingNotifier.value = true;
    testResultNotifier.value = '正在启动内容捕获...';

    try {
      final appProvider = context.read<AppProvider>();
      final success = await appProvider.startContentCapture();
      testResultNotifier.value = success ? '内容捕获启动成功' : '内容捕获启动失败';
    } catch (e) {
      testResultNotifier.value = '内容捕获启动失败: $e';
    } finally {
      isTestingNotifier.value = false;
    }
  }

  /// 测试停止内容捕获
  Future<void> testStopContentCapture() async {
    isTestingNotifier.value = true;
    testResultNotifier.value = '正在停止内容捕获...';

    try {
      final appProvider = context.read<AppProvider>();
      await appProvider.stopContentCapture();
      testResultNotifier.value = '内容捕获停止成功';
    } catch (e) {
      testResultNotifier.value = '内容捕获停止失败: $e';
    } finally {
      isTestingNotifier.value = false;
    }
  }

  /// 测试捕获当前屏幕
  Future<void> testCaptureScreen() async {
    isTestingNotifier.value = true;
    testResultNotifier.value = '正在捕获屏幕...';

    try {
      final screenshot = await ContentCaptureService.instance.captureScreen();
      testResultNotifier.value = screenshot != null
          ? '屏幕捕获成功 (大小: ${screenshot.length} 字节)'
          : '屏幕捕获失败';
    } catch (e) {
      testResultNotifier.value = '屏幕捕获失败: $e';
    } finally {
      isTestingNotifier.value = false;
    }
  }

  /// 测试分析屏幕内容
  Future<void> testAnalyzeScreen() async {
    isTestingNotifier.value = true;
    testResultNotifier.value = '正在分析屏幕内容...';

    try {
      final contents = await ContentCaptureService.instance.analyzeScreen();
      testResultNotifier.value = '屏幕分析成功，捕获 ${contents.length} 条内容';
    } catch (e) {
      testResultNotifier.value = '屏幕分析失败: $e';
    } finally {
      isTestingNotifier.value = false;
    }
  }

  /// 测试举报内容
  Future<void> testReportContent() async {
    try {
      await FloatingActionService.instance.reportContent(
        '测试内容',
        ReportReason.inappropriate,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('举报操作已执行'),
          backgroundColor: AppConstants.successColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('举报操作失败: $e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  /// 测试屏蔽内容
  Future<void> testBlockContent() async {
    try {
      await FloatingActionService.instance.blockContent(
        '测试内容',
        BlockType.temporary,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('屏蔽操作已执行'),
          backgroundColor: AppConstants.successColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('屏蔽操作失败: $e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  /// 测试点赞
  Future<void> testMarkLike() async {
    try {
      await FloatingActionService.instance.markContent(
        '测试内容',
        MarkType.like,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('点赞操作已执行'),
          backgroundColor: AppConstants.successColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('点赞操作失败: $e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  /// 测试点踩
  Future<void> testMarkDislike() async {
    try {
      await FloatingActionService.instance.markContent(
        '测试内容',
        MarkType.dislike,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('点踩操作已执行'),
          backgroundColor: AppConstants.successColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('点踩操作失败: $e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }
}
