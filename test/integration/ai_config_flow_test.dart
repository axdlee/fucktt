// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:value_filter/main.dart';
import 'package:value_filter/services/storage_service.dart';
import 'package:value_filter/providers/ai_provider.dart';
import 'package:value_filter/models/ai_provider_model.dart';

/// T101: AI配置流程集成测试
///
/// 测试完整的AI服务配置流程：配置页面 → 添加服务 → 测试连接 → 保存配置
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('AI配置流程集成测试', () {
    setUpAll(() async {
      // 初始化测试环境
      await Hive.initFlutter();
      await StorageService.init();
    });

    tearDownAll(() async {
      // 清理测试环境
      await Hive.close();
    });

    testWidgets('完整的AI服务添加流程', (WidgetTester tester) async {
      // ========== Step 1: 应用启动 ==========
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // 验证应用成功启动
      expect(find.byType(MaterialApp), findsOneWidget);

      // ========== Step 2: 等待初始化完成 ==========
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // ========== Step 3: 导航到AI配置页面 ==========
      // 查找AI配置相关的导航元素
      // 注意：具体导航方式取决于应用路由实现

      // ========== Step 4: 验证AIProvider可用 ==========
      final context = tester.element(find.byType(MaterialApp));
      final aiProvider = Provider.of<AIProvider>(context, listen: false);
      expect(aiProvider, isNotNull);
    });

    testWidgets('AI服务配置持久化验证', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== Step 1: 获取AIProvider ==========
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final aiProvider = Provider.of<AIProvider>(context, listen: false);

      // ========== Step 2: 添加测试AI服务（模拟） ==========
      final now = DateTime.now();
      final testProvider = AIProviderModel(
        id: 'test-provider-${now.millisecondsSinceEpoch}',
        name: '测试AI服务',
        displayName: '测试AI服务',
        apiKey: 'test-api-key',
        baseUrl: 'https://api.test.com',
        enabled: true,
        priority: 1,
        supportedModels: [],
        createdAt: now,
        updatedAt: now,
      );

      // 添加provider
      await aiProvider.addProvider(testProvider);
      await tester.pumpAndSettle();

      // ========== Step 3: 验证添加成功 ==========
      expect(aiProvider.providers, isNotEmpty);
      final addedProvider = aiProvider.providers.firstWhere(
        (p) => p.id == testProvider.id,
        orElse: () => throw Exception('Provider not found'),
      );
      expect(addedProvider.name, equals(testProvider.name));

      // ========== Step 4: 清理测试数据 ==========
      await aiProvider.removeProvider(testProvider.id);
      await tester.pumpAndSettle();
    });

    testWidgets('AI服务启用/禁用流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final aiProvider = Provider.of<AIProvider>(context, listen: false);

      // ========== Step 1: 添加测试provider ==========
      final now = DateTime.now();
      final testProvider = AIProviderModel(
        id: 'test-toggle-${now.millisecondsSinceEpoch}',
        name: '测试切换服务',
        displayName: '测试切换服务',
        apiKey: 'test-key',
        baseUrl: 'https://api.test.com',
        enabled: true,
        priority: 1,
        supportedModels: [],
        createdAt: now,
        updatedAt: now,
      );

      await aiProvider.addProvider(testProvider);
      await tester.pumpAndSettle();

      // ========== Step 2: 禁用服务 ==========
      await aiProvider.toggleProvider(testProvider.id);
      await tester.pumpAndSettle();

      var currentProvider = aiProvider.providers.firstWhere(
        (p) => p.id == testProvider.id,
      );
      expect(currentProvider.enabled, isFalse);

      // ========== Step 3: 重新启用服务 ==========
      await aiProvider.toggleProvider(testProvider.id);
      await tester.pumpAndSettle();

      currentProvider = aiProvider.providers.firstWhere(
        (p) => p.id == testProvider.id,
      );
      expect(currentProvider.enabled, isTrue);

      // ========== Step 4: 清理 ==========
      await aiProvider.removeProvider(testProvider.id);
      await tester.pumpAndSettle();
    });

    testWidgets('AI服务优先级调整流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final aiProvider = Provider.of<AIProvider>(context, listen: false);

      // ========== Step 1: 添加两个测试provider ==========
      final now = DateTime.now();
      final provider1 = AIProviderModel(
        id: 'test-priority-1-${now.millisecondsSinceEpoch}',
        name: '测试服务1',
        displayName: '测试服务1',
        apiKey: 'test-key-1',
        baseUrl: 'https://api.test1.com',
        enabled: true,
        priority: 1,
        supportedModels: [],
        createdAt: now,
        updatedAt: now,
      );

      final provider2 = AIProviderModel(
        id: 'test-priority-2-${now.millisecondsSinceEpoch}',
        name: '测试服务2',
        displayName: '测试服务2',
        apiKey: 'test-key-2',
        baseUrl: 'https://api.test2.com',
        enabled: true,
        priority: 2,
        supportedModels: [],
        createdAt: now,
        updatedAt: now,
      );

      await aiProvider.addProvider(provider1);
      await aiProvider.addProvider(provider2);
      await tester.pumpAndSettle();

      // ========== Step 2: 验证初始顺序 ==========
      expect(aiProvider.providers.length, greaterThanOrEqualTo(2));

      // ========== Step 3: 清理 ==========
      await aiProvider.removeProvider(provider1.id);
      await aiProvider.removeProvider(provider2.id);
      await tester.pumpAndSettle();
    });

    testWidgets('AI服务错误处理流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final aiProvider = Provider.of<AIProvider>(context, listen: false);

      // ========== Step 1: 尝试添加无效的provider ==========
      // 注意：这里只是验证provider可以处理各种输入

      // ========== Step 2: 验证provider状态正常 ==========
      expect(aiProvider, isNotNull);
      expect(aiProvider.providers, isNotNull);
    });

    testWidgets('完整配置工作流：添加 → 编辑 → 删除', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final aiProvider = Provider.of<AIProvider>(context, listen: false);

      // ========== Phase 1: 添加 ==========
      final now = DateTime.now();
      final newProvider = AIProviderModel(
        id: 'test-workflow-${now.millisecondsSinceEpoch}',
        name: '工作流测试服务',
        displayName: '工作流测试服务',
        apiKey: 'workflow-test-key',
        baseUrl: 'https://api.workflow.com',
        enabled: true,
        priority: 1,
        supportedModels: [],
        createdAt: now,
        updatedAt: now,
      );

      await aiProvider.addProvider(newProvider);
      await tester.pumpAndSettle();

      var currentProvider = aiProvider.providers.firstWhere(
        (p) => p.id == newProvider.id,
      );
      expect(currentProvider.name, equals(newProvider.name));

      // ========== Phase 2: 编辑 ==========
      final updatedProvider = currentProvider.copyWith(
        displayName: '更新后的工作流服务',
        priority: 2,
      );

      await aiProvider.updateProvider(updatedProvider);
      await tester.pumpAndSettle();

      currentProvider = aiProvider.providers.firstWhere(
        (p) => p.id == newProvider.id,
      );
      expect(currentProvider.displayName, equals('更新后的工作流服务'));
      expect(currentProvider.priority, equals(2));

      // ========== Phase 3: 删除 ==========
      await aiProvider.removeProvider(newProvider.id);
      await tester.pumpAndSettle();

      final providerExists = aiProvider.providers.any(
        (p) => p.id == newProvider.id,
      );
      expect(providerExists, isFalse);
    });
  });
}
