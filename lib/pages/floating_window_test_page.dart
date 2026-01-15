// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_constants.dart';
import '../providers/app_provider.dart';
import '../services/floating_window_test_actions.dart';

import '../widgets/molecular/status_card.dart';
import '../widgets/molecular/floating_window_card.dart';
import '../widgets/molecular/content_capture_card.dart';
import '../widgets/molecular/quick_action_card.dart';
import '../widgets/molecular/captured_content_list.dart';
import '../widgets/molecular/test_result_card.dart';

/// 悬浮窗和内容捕获测试页面
class FloatingWindowTestPage extends StatefulWidget {
  const FloatingWindowTestPage({super.key});

  @override
  State<FloatingWindowTestPage> createState() => _FloatingWindowTestPageState();
}

class _FloatingWindowTestPageState extends State<FloatingWindowTestPage> {
  /// T079: 使用 ValueNotifier 优化重建
  late final ValueNotifier<bool> _isTestingNotifier;
  late final ValueNotifier<String> _testResultNotifier;
  late final FloatingWindowTestActions _testActions;

  @override
  void initState() {
    super.initState();
    _isTestingNotifier = ValueNotifier<bool>(false);
    _testResultNotifier = ValueNotifier<String>('');
    _testActions = FloatingWindowTestActions(
      context: context,
      isTestingNotifier: _isTestingNotifier,
      testResultNotifier: _testResultNotifier,
    );
  }

  @override
  void dispose() {
    _isTestingNotifier.dispose();
    _testResultNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('悬浮窗与内容捕获测试'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: AppConstants.backgroundColor,
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 状态概览
                _buildStatusCard(appProvider),

                SizedBox(height: 16.h),

                // 悬浮窗控制
                _buildFloatingWindowCard(),

                SizedBox(height: 16.h),

                // 内容捕获控制
                _buildContentCaptureCard(),

                SizedBox(height: 16.h),

                // 快捷操作测试
                _buildQuickActionCard(),

                SizedBox(height: 16.h),

                // 捕获内容展示
                _buildCapturedContentCard(appProvider),

                SizedBox(height: 16.h),

                // T079: 测试结果 - 使用 ValueListenableBuilder 限制重建范围
                ValueListenableBuilder<String>(
                  valueListenable: _testResultNotifier,
                  builder: (context, testResult, child) {
                    if (testResult.isEmpty) return const SizedBox.shrink();
                    return TestResultCard(
                      result: testResult,
                      showResult: testResult.isNotEmpty,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 构建状态卡片
  Widget _buildStatusCard(AppProvider appProvider) {
    return StatusCard(
      isFloatingWindowActive: appProvider.isFloatingWindowActive,
      isContentCaptureActive: appProvider.isContentCaptureActive,
      capturedCount: appProvider.capturedContents.length,
    );
  }

  /// 构建悬浮窗控制卡片
  Widget _buildFloatingWindowCard() {
    return FloatingWindowCard(
      onShowWindow: _testActions.testShowFloatingWindow,
      onHideWindow: _testActions.testHideFloatingWindow,
      onUpdatePosition: _testActions.testUpdateFloatingWindowPosition,
      onUpdateOpacity: _testActions.testUpdateFloatingWindowOpacity,
      onShowMenu: _testActions.testShowQuickMenu,
    );
  }

  /// 构建内容捕获控制卡片
  Widget _buildContentCaptureCard() {
    return ContentCaptureCard(
      onStartCapture: _testActions.testStartContentCapture,
      onStopCapture: _testActions.testStopContentCapture,
      onCaptureScreen: _testActions.testCaptureScreen,
      onAnalyzeScreen: _testActions.testAnalyzeScreen,
    );
  }

  /// 构建快捷操作测试卡片
  Widget _buildQuickActionCard() {
    return QuickActionCard(
      onReport: _testActions.testReportContent,
      onBlock: _testActions.testBlockContent,
      onLike: _testActions.testMarkLike,
      onDislike: _testActions.testMarkDislike,
    );
  }

  /// 构建捕获内容卡片
  Widget _buildCapturedContentCard(AppProvider appProvider) {
    return CapturedContentList(
      contents: appProvider.capturedContents,
      onClear: () => appProvider.clearCapturedContents(),
    );
  }
}
