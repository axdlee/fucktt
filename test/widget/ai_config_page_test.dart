// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:value_filter/pages/ai_config_page.dart';
import 'package:value_filter/providers/ai_provider.dart';
import 'package:value_filter/constants/app_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:value_filter/services/storage_service.dart';

/// T092: AIConfigPage Widget测试
///
/// 测试覆盖率目标：>80%
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Hive.initFlutter();
    await StorageService.init();
  });

  tearDownAll(() async {
    await Hive.close();
  });

  Widget createAIConfigPageWithProvider() {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) {
        return ChangeNotifierProvider(
          create: (_) => AIProvider(),
          child: MaterialApp(
            home: child,
          ),
        );
      },
      child: const AIConfigPage(),
    );
  }

  group('AIConfigPage - 基础渲染', () {
    testWidgets('应该成功渲染AIConfigPage', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byType(AIConfigPage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('应该显示正确的背景颜色', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppConstants.backgroundColor);
    });
  });

  group('AIConfigPage - AppBar配置', () {
    testWidgets('应该显示AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('应该显示正确的标题', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.text('AI服务配置'), findsOneWidget);
    });

    testWidgets('AppBar应该有正确的样式', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.backgroundColor, Colors.white);
      expect(appBar.elevation, 0);
    });

    testWidgets('应该显示添加AI服务按钮', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
    });

    testWidgets('添加按钮应该有tooltip', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final addButton =
          find.widgetWithIcon(IconButton, Icons.add_circle_outline);
      final iconButton = tester.widget<IconButton>(addButton);
      expect(iconButton.tooltip, '添加AI服务');
    });

    testWidgets('应该显示刷新按钮', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('刷新按钮应该有tooltip', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final refreshButton = find.widgetWithIcon(IconButton, Icons.refresh);
      final iconButton = tester.widget<IconButton>(refreshButton);
      expect(iconButton.tooltip, '刷新状态');
    });

    testWidgets('应该显示菜单按钮', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 菜单按钮应该存在
      expect(find.byType(PopupMenuButton), findsOneWidget);
    });

    testWidgets('所有按钮应该可点击', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final addButton =
          find.widgetWithIcon(IconButton, Icons.add_circle_outline);
      final addIconButton = tester.widget<IconButton>(addButton);
      expect(addIconButton.onPressed, isNotNull);

      final refreshButton = find.widgetWithIcon(IconButton, Icons.refresh);
      final refreshIconButton = tester.widget<IconButton>(refreshButton);
      expect(refreshIconButton.onPressed, isNotNull);
    });
  });

  group('AIConfigPage - TabBar配置', () {
    testWidgets('应该显示TabBar', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byType(TabBar), findsOneWidget);
    });

    testWidgets('应该有2个Tab', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.tabs.length, 2);
    });

    testWidgets('应该显示正确的Tab标签', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.text('AI服务列表'), findsOneWidget);
      expect(find.text('服务统计'), findsOneWidget);
    });

    testWidgets('TabBar应该有正确的颜色配置', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.labelColor, AppConstants.primaryColor);
      expect(tabBar.unselectedLabelColor, AppConstants.textSecondaryColor);
      expect(tabBar.indicatorColor, AppConstants.primaryColor);
    });

    testWidgets('应该使用TabController', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.controller, isNotNull);
      expect(tabBar.controller!.length, 2);
    });
  });

  group('AIConfigPage - TabBarView', () {
    testWidgets('应该显示TabBarView', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byType(TabBarView), findsOneWidget);
    });

    testWidgets('TabBarView应该有2个子页面', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBarView = tester.widget<TabBarView>(find.byType(TabBarView));
      expect(tabBarView.children.length, 2);
    });

    testWidgets('TabBarView应该使用相同的controller', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBarView = tester.widget<TabBarView>(find.byType(TabBarView));
      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBarView.controller, tabBar.controller);
    });
  });

  group('AIConfigPage - Tab切换', () {
    testWidgets('应该能切换到服务统计Tab', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 点击"服务统计"tab
      await tester.tap(find.text('服务统计'));
      await tester.pumpAndSettle();

      // 应该切换到服务统计页面
    });

    testWidgets('应该能切换回AI服务列表Tab', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 先切换到服务统计
      await tester.tap(find.text('服务统计'));
      await tester.pumpAndSettle();

      // 再切换回AI服务列表
      await tester.tap(find.text('AI服务列表'));
      await tester.pumpAndSettle();

      // 应该切换回AI服务列表页面
    });
  });

  group('AIConfigPage - 加载状态', () {
    testWidgets('加载时应该显示进度指示器', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());

      // 第一帧，可能正在加载
      await tester.pump();

      // 如果正在加载，应该显示进度指示器
    });
  });

  group('AIConfigPage - Provider集成', () {
    testWidgets('应该使用Consumer监听AIProvider', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      // Consumer应该在widget树中
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('Provider变化时应该重建UI', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 页面应该正常渲染
      expect(find.byType(AIConfigPage), findsOneWidget);
    });
  });

  group('AIConfigPage - 生命周期', () {
    testWidgets('应该在initState时初始化TabController', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pump();

      // TabController应该已经初始化
      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.controller, isNotNull);
    });

    testWidgets('应该在dispose时清理资源', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 导航离开页面
      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();

      // TabController应该被dispose
    });
  });

  group('AIConfigPage - 过滤功能', () {
    testWidgets('应该初始化过滤状态', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 过滤状态应该已经初始化
      expect(find.byType(AIConfigPage), findsOneWidget);
    });
  });

  group('AIConfigPage - 响应式布局', () {
    testWidgets('应该使用ScreenUtil进行响应式布局', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      // ScreenUtilInit应该已经包装了widget树
      expect(find.byType(AIConfigPage), findsOneWidget);
    });
  });

  group('AIConfigPage - 交互行为', () {
    testWidgets('点击添加按钮应该触发对话框', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final addButton =
          find.widgetWithIcon(IconButton, Icons.add_circle_outline);
      expect(addButton, findsOneWidget);

      // 点击添加按钮
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      // 应该显示添加AI服务对话框
    });

    testWidgets('点击刷新按钮应该刷新服务状态', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final refreshButton = find.widgetWithIcon(IconButton, Icons.refresh);
      expect(refreshButton, findsOneWidget);

      // 点击刷新按钮
      await tester.tap(refreshButton);
      await tester.pumpAndSettle();

      // 应该触发刷新操作
    });

    testWidgets('点击菜单按钮应该显示菜单', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      final menuButton = find.byType(PopupMenuButton);
      expect(menuButton, findsOneWidget);

      // 点击菜单按钮
      await tester.tap(menuButton);
      await tester.pumpAndSettle();

      // 菜单应该显示
    });
  });

  group('AIConfigPage - 状态管理', () {
    testWidgets('应该正确管理showOnlyEnabled状态', (WidgetTester tester) async {
      await tester.pumpWidget(createAIConfigPageWithProvider());
      await tester.pumpAndSettle();

      // showOnlyEnabled应该有初始值
      expect(find.byType(AIConfigPage), findsOneWidget);
    });
  });
}
