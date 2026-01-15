// ignore_for_file: unawaited_futures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:value_filter/main.dart';
import 'package:value_filter/services/storage_service.dart';
import 'package:value_filter/providers/values_provider.dart';
import 'package:value_filter/models/value_template_model.dart';

/// T102: 价值观配置流程集成测试
///
/// 测试完整的价值观配置流程：模板库 → 选择模板 → 自定义模板 → 保存配置
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('价值观配置流程集成测试', () {
    setUpAll(() async {
      // 初始化测试环境
      await Hive.initFlutter();
      await StorageService.init();
    });

    tearDownAll(() async {
      // 清理测试环境
      await Hive.close();
    });

    testWidgets('完整的价值观模板添加流程', (WidgetTester tester) async {
      // ========== Step 1: 应用启动 ==========
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // 验证应用成功启动
      expect(find.byType(MaterialApp), findsOneWidget);

      // ========== Step 2: 等待初始化完成 ==========
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // ========== Step 3: 验证ValuesProvider可用 ==========
      final context = tester.element(find.byType(MaterialApp));
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);
      expect(valuesProvider, isNotNull);
    });

    testWidgets('价值观模板的增删改查', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // 等待初始化
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);

      // ========== Phase 1: 创建（Create） ==========
      final now = DateTime.now();
      final newTemplate = ValueTemplateModel(
        id: 'test-template-${now.millisecondsSinceEpoch}',
        name: '测试价值观',
        description: '这是一个测试价值观模板',
        category: '测试分类',
        keywords: ['测试', '价值观'],
        enabled: true,
        isCustom: true,
        weight: 1.0,
        createdAt: now,
        updatedAt: now,
      );

      valuesProvider.addTemplate(newTemplate);
      await tester.pumpAndSettle();

      // ========== Phase 2: 读取（Read） ==========
      final foundTemplate = valuesProvider.getTemplate(newTemplate.id);
      expect(foundTemplate, isNotNull);
      expect(foundTemplate?.name, equals(newTemplate.name));

      // ========== Phase 3: 更新（Update） ==========
      final updatedTemplate = newTemplate.copyWith(
        name: '更新后的测试价值观',
        weight: 2.0,
      );

      valuesProvider.updateTemplate(updatedTemplate);
      await tester.pumpAndSettle();

      final updatedFound = valuesProvider.getTemplate(newTemplate.id);
      expect(updatedFound?.name, equals('更新后的测试价值观'));
      expect(updatedFound?.weight, equals(2.0));

      // ========== Phase 4: 删除（Delete） ==========
      valuesProvider.removeTemplate(newTemplate.id);
      await tester.pumpAndSettle();

      final deletedTemplate = valuesProvider.getTemplate(newTemplate.id);
      expect(deletedTemplate, isNull);
    });

    testWidgets('价值观模板启用/禁用切换', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);

      // ========== Step 1: 添加测试模板 ==========
      final now = DateTime.now();
      final testTemplate = ValueTemplateModel(
        id: 'test-toggle-${now.millisecondsSinceEpoch}',
        name: '切换测试模板',
        description: '用于测试启用/禁用切换',
        category: '测试',
        keywords: ['切换'],
        enabled: true,
        isCustom: true,
        weight: 1.0,
        createdAt: now,
        updatedAt: now,
      );

      valuesProvider.addTemplate(testTemplate);
      await tester.pumpAndSettle();

      // ========== Step 2: 禁用模板 ==========
      valuesProvider.toggleTemplate(testTemplate.id);
      await tester.pumpAndSettle();

      var currentTemplate = valuesProvider.getTemplate(testTemplate.id);
      expect(currentTemplate?.enabled, isFalse);

      // ========== Step 3: 重新启用模板 ==========
      valuesProvider.toggleTemplate(testTemplate.id);
      await tester.pumpAndSettle();

      currentTemplate = valuesProvider.getTemplate(testTemplate.id);
      expect(currentTemplate?.enabled, isTrue);

      // ========== Step 4: 清理 ==========
      valuesProvider.removeTemplate(testTemplate.id);
      await tester.pumpAndSettle();
    });

    testWidgets('价值观权重调整流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);

      // ========== Step 1: 添加测试模板 ==========
      final now = DateTime.now();
      final weightTemplate = ValueTemplateModel(
        id: 'test-weight-${now.millisecondsSinceEpoch}',
        name: '权重测试模板',
        description: '用于测试权重调整',
        category: '测试',
        keywords: ['权重'],
        enabled: true,
        isCustom: true,
        weight: 1.0,
        createdAt: now,
        updatedAt: now,
      );

      valuesProvider.addTemplate(weightTemplate);
      await tester.pumpAndSettle();

      // ========== Step 2: 调整权重 ==========
      const newWeight = 3.5;
      valuesProvider.setTemplateWeight(weightTemplate.id, newWeight);
      await tester.pumpAndSettle();

      final updatedTemplate = valuesProvider.getTemplate(weightTemplate.id);
      expect(updatedTemplate?.weight, equals(newWeight));

      // ========== Step 3: 清理 ==========
      valuesProvider.removeTemplate(weightTemplate.id);
      await tester.pumpAndSettle();
    });

    testWidgets('价值观分类管理流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);

      // ========== Step 1: 添加不同分类的模板 ==========
      final now = DateTime.now();
      final template1 = ValueTemplateModel(
        id: 'test-cat-1-${now.millisecondsSinceEpoch}',
        name: '分类测试1',
        description: '分类A的模板',
        category: '分类A',
        keywords: ['测试'],
        enabled: true,
        isCustom: true,
        weight: 1.0,
        createdAt: now,
        updatedAt: now,
      );

      final template2 = ValueTemplateModel(
        id: 'test-cat-2-${now.millisecondsSinceEpoch}',
        name: '分类测试2',
        description: '分类B的模板',
        category: '分类B',
        keywords: ['测试'],
        enabled: true,
        isCustom: true,
        weight: 1.0,
        createdAt: now,
        updatedAt: now,
      );

      valuesProvider.addTemplate(template1);
      valuesProvider.addTemplate(template2);
      await tester.pumpAndSettle();

      // ========== Step 2: 验证分类映射 ==========
      final categoriesMap = valuesProvider.templatesByCategory;
      expect(categoriesMap.containsKey('分类A'), isTrue);
      expect(categoriesMap.containsKey('分类B'), isTrue);

      // ========== Step 3: 清理 ==========
      valuesProvider.removeTemplate(template1.id);
      valuesProvider.removeTemplate(template2.id);
      await tester.pumpAndSettle();
    });

    testWidgets('预设模板与自定义模板分离', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);

      // ========== Step 1: 添加自定义模板 ==========
      final now = DateTime.now();
      final customTemplate = ValueTemplateModel(
        id: 'test-custom-${now.millisecondsSinceEpoch}',
        name: '自定义模板',
        description: '用户创建的模板',
        category: '自定义',
        keywords: ['自定义'],
        enabled: true,
        isCustom: true,
        weight: 1.0,
        createdAt: now,
        updatedAt: now,
      );

      valuesProvider.addTemplate(customTemplate);
      await tester.pumpAndSettle();

      // ========== Step 2: 验证自定义模板列表 ==========
      final customTemplates = valuesProvider.customTemplates;
      expect(
        customTemplates.any((t) => t.id == customTemplate.id),
        isTrue,
      );

      // ========== Step 3: 验证预设模板列表 ==========
      final presetTemplates = valuesProvider.presetTemplates;
      expect(
        presetTemplates.every((t) => !t.isCustom),
        isTrue,
      );

      // ========== Step 4: 清理 ==========
      valuesProvider.removeTemplate(customTemplate.id);
      await tester.pumpAndSettle();
    });

    testWidgets('批量模板操作流程', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);

      // ========== Step 1: 批量添加模板 ==========
      final now = DateTime.now();
      final testTemplates = List.generate(
        3,
        (index) => ValueTemplateModel(
          id: 'test-batch-$index-${now.millisecondsSinceEpoch}',
          name: '批量测试模板$index',
          description: '批量操作测试',
          category: '批量测试',
          keywords: ['批量', '测试$index'],
          enabled: true,
          isCustom: true,
          weight: 1.0,
          createdAt: now,
          updatedAt: now,
        ),
      );

      for (final template in testTemplates) {
        valuesProvider.addTemplate(template);
      }
      await tester.pumpAndSettle();

      // ========== Step 2: 验证所有模板已添加 ==========
      for (final template in testTemplates) {
        final found = valuesProvider.getTemplate(template.id);
        expect(found, isNotNull);
      }

      // ========== Step 3: 批量清理 ==========
      for (final template in testTemplates) {
        valuesProvider.removeTemplate(template.id);
      }
      await tester.pumpAndSettle();

      // ========== Step 4: 验证所有模板已删除 ==========
      for (final template in testTemplates) {
        final found = valuesProvider.getTemplate(template.id);
        expect(found, isNull);
      }
    });

    testWidgets('已启用模板列表过滤', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));
      final valuesProvider =
          Provider.of<ValuesProvider>(context, listen: false);

      // ========== Step 1: 添加启用和禁用的模板 ==========
      final now = DateTime.now();
      final enabledTemplate = ValueTemplateModel(
        id: 'test-enabled-${now.millisecondsSinceEpoch}',
        name: '启用模板',
        description: '已启用',
        category: '测试',
        keywords: ['启用'],
        enabled: true,
        isCustom: true,
        weight: 1.0,
        createdAt: now,
        updatedAt: now,
      );

      final disabledTemplate = ValueTemplateModel(
        id: 'test-disabled-${now.millisecondsSinceEpoch}',
        name: '禁用模板',
        description: '已禁用',
        category: '测试',
        keywords: ['禁用'],
        enabled: false,
        isCustom: true,
        weight: 1.0,
        createdAt: now,
        updatedAt: now,
      );

      valuesProvider.addTemplate(enabledTemplate);
      valuesProvider.addTemplate(disabledTemplate);
      await tester.pumpAndSettle();

      // ========== Step 2: 验证启用模板列表 ==========
      final enabledTemplates = valuesProvider.enabledTemplates;
      expect(
        enabledTemplates.any((t) => t.id == enabledTemplate.id),
        isTrue,
      );
      expect(
        enabledTemplates.any((t) => t.id == disabledTemplate.id),
        isFalse,
      );

      // ========== Step 3: 清理 ==========
      valuesProvider.removeTemplate(enabledTemplate.id);
      valuesProvider.removeTemplate(disabledTemplate.id);
      await tester.pumpAndSettle();
    });
  });
}
