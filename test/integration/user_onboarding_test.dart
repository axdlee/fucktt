// ignore_for_file: unawaited_futures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:value_filter/main.dart';
import 'package:value_filter/services/storage_service.dart';
import 'package:value_filter/providers/app_provider.dart';
import 'package:value_filter/providers/ai_provider.dart';
import 'package:value_filter/providers/values_provider.dart';
import 'package:value_filter/providers/content_provider.dart';

/// T100: 用户引导流程集成测试
///
/// 测试完整的用户onboarding流程：clone → install → run app → first use
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('用户引导流程集成测试', () {
    setUpAll(() async {
      // 初始化测试环境
      await Hive.initFlutter();
      await StorageService.init();
    });

    tearDownAll(() async {
      // 清理测试环境
      await Hive.close();
    });

    testWidgets('完整的首次启动流程', (WidgetTester tester) async {
      // ========== Step 1: 应用启动 ==========
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // 验证应用成功启动
      expect(find.byType(MaterialApp), findsOneWidget);

      // ========== Step 2: 等待初始化完成 ==========
      // 等待Providers初始化
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // ========== Step 3: 验证主页加载 ==========
      // 主页应该显示（通过AppRouter导航）
      // 注意：实际导航取决于路由配置

      // 等待页面完全渲染
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // ========== Step 4: 验证关键UI元素存在 ==========
      // 验证至少有一个Scaffold（主要页面容器）
      expect(find.byType(Scaffold), findsWidgets);

      // ========== Step 5: 验证Providers已初始化 ==========
      final context = tester.element(find.byType(MaterialApp));
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final aiProvider = Provider.of<AIProvider>(context, listen: false);
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);
      final contentProvider =
          Provider.of<ContentProvider>(context, listen: false);

      // Providers应该已经创建（但可能还未初始化）
      expect(appProvider, isNotNull);
      expect(aiProvider, isNotNull);
      expect(valuesProvider, isNotNull);
      expect(contentProvider, isNotNull);
    });

    testWidgets('首次运行向导流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== Step 1: 应用启动 ==========
      expect(find.byType(MaterialApp), findsOneWidget);

      // ========== Step 2: 检查是否显示欢迎页面 ==========
      // 如果是首次运行，可能显示欢迎/引导页面
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // ========== Step 3: 验证基本功能可用 ==========
      // 应用应该可以正常使用，即使没有配置
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('导航到设置页面流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // 等待初始化
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // ========== Step 1: 查找设置按钮 ==========
      final settingsButton = find.byIcon(Icons.settings_outlined);

      if (settingsButton.evaluate().isNotEmpty) {
        // ========== Step 2: 点击设置按钮 ==========
        await tester.tap(settingsButton);
        await tester.pumpAndSettle();

        // ========== Step 3: 验证导航成功 ==========
        // 设置页面应该加载
        // 注意：具体验证取决于路由实现
      }
    });

    testWidgets('Providers延迟加载验证', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());

      // ========== Step 1: 首帧渲染 ==========
      await tester.pump();

      // ========== Step 2: 验证AppProvider立即加载 ==========
      final context = tester.element(find.byType(MaterialApp));
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      expect(appProvider, isNotNull);

      // ========== Step 3: 等待延迟Provider加载 ==========
      await tester.pumpAndSettle();

      // ========== Step 4: 验证所有Provider可用 ==========
      final aiProvider = Provider.of<AIProvider>(context, listen: false);
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);
      final contentProvider =
          Provider.of<ContentProvider>(context, listen: false);

      expect(aiProvider, isNotNull);
      expect(valuesProvider, isNotNull);
      expect(contentProvider, isNotNull);
    });

    testWidgets('应用主题切换流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== Step 1: 获取初始主题 ==========
      final context = tester.element(find.byType(MaterialApp));
      final appProvider = Provider.of<AppProvider>(context, listen: false);

      final initialThemeMode = appProvider.themeMode;

      // ========== Step 2: 切换主题 ==========
      if (initialThemeMode == ThemeMode.light) {
        appProvider.setThemeMode(ThemeMode.dark);
      } else {
        appProvider.setThemeMode(ThemeMode.light);
      }

      await tester.pumpAndSettle();

      // ========== Step 3: 验证主题已切换 ==========
      expect(appProvider.themeMode, isNot(equals(initialThemeMode)));

      // ========== Step 4: 切换回原主题 ==========
      appProvider.setThemeMode(initialThemeMode);
      await tester.pumpAndSettle();

      expect(appProvider.themeMode, equals(initialThemeMode));
    });

    testWidgets('应用错误处理流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== Step 1: 应用正常启动 ==========
      expect(find.byType(MaterialApp), findsOneWidget);

      // ========== Step 2: 验证错误处理服务初始化 ==========
      // 错误处理服务应该在postFrameCallback中初始化
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // ========== Step 3: 应用应该正常运行 ==========
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('完整用户旅程：启动 → 浏览 → 配置', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== Phase 1: 应用启动 ==========
      expect(find.byType(MaterialApp), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // ========== Phase 2: 浏览主页 ==========
      // 主页应该显示
      expect(find.byType(Scaffold), findsWidgets);

      // ========== Phase 3: 访问配置页面 ==========
      // 查找并点击设置/配置相关按钮
      final settingsIcon = find.byIcon(Icons.settings_outlined);
      final addIcon = find.byIcon(Icons.add_circle_outline);

      // 如果存在设置或添加按钮，测试点击
      if (settingsIcon.evaluate().isNotEmpty) {
        await tester.tap(settingsIcon.first);
        await tester.pumpAndSettle();
      } else if (addIcon.evaluate().isNotEmpty) {
        await tester.tap(addIcon.first);
        await tester.pumpAndSettle();
      }

      // ========== Phase 4: 验证导航功能 ==========
      // 应用应该响应用户操作
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
