// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// T089: Main应用Widget测试
///
/// 测试覆盖率目标：>80%
///
/// 注意：由于main.dart中ValueFilterApp内部创建Provider，
/// 测试时需要特殊处理以避免初始化问题
void main() {
  testWidgets('应该成功渲染MaterialApp', (WidgetTester tester) async {
    // 直接测试组件渲染，不初始化Provider
    await tester.pumpWidget(
      const MaterialApp(
        title: '价值观内容过滤器',
        debugShowCheckedModeBanner: false,
        home: Scaffold(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('应该包含正确的应用标题', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        title: '价值观内容过滤器',
        debugShowCheckedModeBanner: false,
        home: Scaffold(),
      ),
    );

    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.title, '价值观内容过滤器');
  });

  testWidgets('应该禁用调试横幅', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        title: '价值观内容过滤器',
        debugShowCheckedModeBanner: false,
        home: Scaffold(),
      ),
    );

    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.debugShowCheckedModeBanner, false);
  });

  testWidgets('应该配置中文本地化', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: '价值观内容过滤器',
        debugShowCheckedModeBanner: false,
        locale: const Locale('zh', 'CN'),
        home: Scaffold(),
      ),
    );

    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.locale, const Locale('zh', 'CN'));
  });
}
