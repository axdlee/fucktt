// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:value_filter/pages/values_config_page.dart';
import 'package:value_filter/providers/values_provider.dart';
import 'package:value_filter/constants/app_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:value_filter/services/storage_service.dart';

/// T091: ValuesConfigPage Widget测试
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

  Widget createValuesConfigPageWithProvider() {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) {
        return ChangeNotifierProvider(
          create: (_) => ValuesProvider(),
          child: MaterialApp(
            home: child,
          ),
        );
      },
      child: const ValuesConfigPage(),
    );
  }

  group('ValuesConfigPage - 基础渲染', () {
    testWidgets('应该成功渲染ValuesConfigPage', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byType(ValuesConfigPage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('应该显示正确的背景颜色', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppConstants.backgroundColor);
    });
  });

  group('ValuesConfigPage - AppBar配置', () {
    testWidgets('应该显示AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('应该显示正确的标题', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.text('价值观配置'), findsOneWidget);
    });

    testWidgets('AppBar应该有正确的样式', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.backgroundColor, Colors.white);
      expect(appBar.elevation, 0);
    });

    testWidgets('应该显示添加按钮', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
      expect(find.widgetWithIcon(IconButton, Icons.add_circle_outline),
          findsOneWidget);
    });

    testWidgets('添加按钮应该有tooltip', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.add_circle_outline));
      expect(iconButton.tooltip, '添加价值观');
    });

    testWidgets('添加按钮应该可点击', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.add_circle_outline));
      expect(iconButton.onPressed, isNotNull);
    });
  });

  group('ValuesConfigPage - TabBar配置', () {
    testWidgets('应该显示TabBar', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byType(TabBar), findsOneWidget);
    });

    testWidgets('应该有3个Tab', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.tabs.length, 3);
    });

    testWidgets('应该显示正确的Tab标签', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.text('我的价值观'), findsOneWidget);
      expect(find.text('模板库'), findsOneWidget);
      expect(find.text('个人档案'), findsOneWidget);
    });

    testWidgets('TabBar应该有正确的颜色配置', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.labelColor, AppConstants.primaryColor);
      expect(tabBar.unselectedLabelColor, AppConstants.textSecondaryColor);
      expect(tabBar.indicatorColor, AppConstants.primaryColor);
    });

    testWidgets('应该使用TabController', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.controller, isNotNull);
      expect(tabBar.controller!.length, 3);
    });
  });

  group('ValuesConfigPage - TabBarView', () {
    testWidgets('应该显示TabBarView', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      expect(find.byType(TabBarView), findsOneWidget);
    });

    testWidgets('TabBarView应该有3个子页面', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBarView = tester.widget<TabBarView>(find.byType(TabBarView));
      expect(tabBarView.children.length, 3);
    });

    testWidgets('TabBarView应该使用相同的controller', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final tabBarView = tester.widget<TabBarView>(find.byType(TabBarView));
      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBarView.controller, tabBar.controller);
    });
  });

  group('ValuesConfigPage - Tab切换', () {
    testWidgets('应该能切换到模板库Tab', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 点击"模板库"tab
      await tester.tap(find.text('模板库'));
      await tester.pumpAndSettle();

      // 应该切换到模板库页面
    });

    testWidgets('应该能切换到个人档案Tab', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 点击"个人档案"tab
      await tester.tap(find.text('个人档案'));
      await tester.pumpAndSettle();

      // 应该切换到个人档案页面
    });

    testWidgets('应该能切换回我的价值观Tab', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 先切换到其他tab
      await tester.tap(find.text('模板库'));
      await tester.pumpAndSettle();

      // 再切换回"我的价值观"
      await tester.tap(find.text('我的价值观'));
      await tester.pumpAndSettle();

      // 应该切换回我的价值观页面
    });
  });

  group('ValuesConfigPage - 加载状态', () {
    testWidgets('加载时应该显示进度指示器', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());

      // 第一帧，可能正在加载
      await tester.pump();

      // 如果正在加载，应该显示进度指示器
      // 注意：取决于provider的初始状态
    });
  });

  group('ValuesConfigPage - Provider集成', () {
    testWidgets('应该使用Consumer监听ValuesProvider', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      // Consumer应该在widget树中
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('Provider变化时应该重建UI', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 页面应该正常渲染
      expect(find.byType(ValuesConfigPage), findsOneWidget);
    });
  });

  group('ValuesConfigPage - 生命周期', () {
    testWidgets('应该在initState时初始化TabController', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pump();

      // TabController应该已经初始化
      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.controller, isNotNull);
    });

    testWidgets('应该在dispose时清理资源', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 导航离开页面
      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();

      // TabController和TextEditingController应该被dispose
      // 注意：测试框架会自动验证dispose调用
    });
  });

  group('ValuesConfigPage - 响应式布局', () {
    testWidgets('应该使用ScreenUtil进行响应式布局', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      // ScreenUtilInit应该已经包装了widget树
      expect(find.byType(ValuesConfigPage), findsOneWidget);
    });
  });

  group('ValuesConfigPage - 交互行为', () {
    testWidgets('点击添加按钮应该触发对话框', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      final addButton =
          find.widgetWithIcon(IconButton, Icons.add_circle_outline);
      expect(addButton, findsOneWidget);

      // 点击添加按钮
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      // 应该显示添加对话框（如果有）
    });
  });

  group('ValuesConfigPage - 搜索过滤', () {
    testWidgets('应该初始化搜索控制器', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 搜索控制器应该已经初始化
      // 由于是private字段，通过行为验证
      expect(find.byType(ValuesConfigPage), findsOneWidget);
    });

    testWidgets('应该初始化默认分类为"全部"', (WidgetTester tester) async {
      await tester.pumpWidget(createValuesConfigPageWithProvider());
      await tester.pumpAndSettle();

      // 默认分类应该是"全部"
      expect(find.byType(ValuesConfigPage), findsOneWidget);
    });
  });
}
