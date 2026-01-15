// ignore_for_file: prefer_const_declarations
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'dart:io';
import 'package:value_filter/services/storage_service.dart';
import 'package:value_filter/models/user_config_model.dart';
import 'package:value_filter/models/ai_provider_model.dart';
import 'package:value_filter/models/value_template_model.dart';
import 'package:value_filter/models/ai_insight_model.dart';
import 'package:value_filter/models/behavior_log_model.dart';
import 'package:value_filter/models/content_analysis_model.dart';
import 'package:value_filter/models/prompt_template_model.dart';

/// StorageService 单元测试
///
/// 测试覆盖率目标：>70%
void main() {
  // 清理测试环境
  setUpAll(() async {
    final testDir = Directory('.test_hive_storage');
    if (await testDir.exists()) {
      await testDir.delete(recursive: true);
    }
    await testDir.create();
    Hive.init('.test_hive_storage');
  });

  tearDownAll(() async {
    await Hive.close();
    final testDir = Directory('.test_hive_storage');
    if (await testDir.exists()) {
      await testDir.delete(recursive: true);
    }
  });

  group('StorageService - 初始化', () {
    test('应该能够初始化存储服务', () async {
      // Arrange & Act
      await StorageService.init(initializeDefaults: false);

      // Assert - 初始化应该成功不抛出异常
      expect(true, isTrue);

      // Cleanup
      await StorageService.reset();
    });

    test('重复初始化应该被忽略', () async {
      // Arrange
      await StorageService.init(initializeDefaults: false);

      // Act - 重复初始化
      await StorageService.init(initializeDefaults: false);

      // Assert - 应该成功不抛出异常
      expect(true, isTrue);

      // Cleanup
      await StorageService.reset();
    });

    test('应该能够重置存储服务', () async {
      // Arrange
      await StorageService.init(initializeDefaults: false);

      // Act
      await StorageService.reset();

      // Assert - 重置后应该可以再次初始化
      await StorageService.init(initializeDefaults: false);
      expect(true, isTrue);

      // Cleanup
      await StorageService.reset();
    });
  });

  group('StorageService - Box访问', () {
    setUpAll(() async {
      await StorageService.init(initializeDefaults: false);
    });

    tearDownAll(() async {
      await StorageService.reset();
    });

    test('应该能够获取userConfigBox', () async {
      // Act
      final box = await StorageService.userConfigBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<UserConfigModel>>());
    });

    test('应该能够获取aiProviderBox', () async {
      // Act
      final box = await StorageService.aiProviderBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<AIProviderModel>>());
    });

    test('应该能够获取valueTemplateBox', () async {
      // Act
      final box = await StorageService.valueTemplateBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<ValueTemplateModel>>());
    });

    test('应该能够获取promptTemplateBox', () async {
      // Act
      final box = await StorageService.promptTemplateBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<PromptTemplateModel>>());
    });

    test('应该能够获取behaviorLogBox', () async {
      // Act
      final box = await StorageService.behaviorLogBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<BehaviorLogModel>>());
    });

    test('应该能够获取analysisResultBox', () async {
      // Act
      final box = await StorageService.analysisResultBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<ContentAnalysisResult>>());
    });

    test('应该能够获取aiInsightBox', () async {
      // Act
      final box = await StorageService.aiInsightBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<AIInsightModel>>());
    });

    test('应该能够获取settingsBox', () async {
      // Act
      final box = await StorageService.settingsBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<dynamic>>());
    });

    test('应该能够获取cacheBox', () async {
      // Act
      final box = await StorageService.cacheBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<dynamic>>());
    });

    test('应该能够获取blacklistBox', () async {
      // Act
      final box = await StorageService.blacklistBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<dynamic>>());
    });

    test('应该能够获取whitelistBox', () async {
      // Act
      final box = await StorageService.whitelistBox;

      // Assert
      expect(box, isNotNull);
      expect(box, isA<Box<dynamic>>());
    });
  });

  group('StorageService - 数据操作', () {
    late Box<AIProviderModel> providerBox;
    late Box<ValueTemplateModel> templateBox;

    setUpAll(() async {
      await StorageService.init(initializeDefaults: false);
      providerBox = await StorageService.aiProviderBox;
      templateBox = await StorageService.valueTemplateBox;
    });

    tearDownAll(() async {
      await StorageService.reset();
    });

    tearDown(() async {
      // 清理测试数据
      await providerBox.clear();
      await templateBox.clear();
    });

    test('应该能够添加AI提供商', () async {
      // Arrange
      final provider = AIProviderModel(
        id: 'test_provider',
        name: 'Test Provider',
        displayName: 'Test',
        baseUrl: 'https://api.test.com',
        apiKey: 'test_key_12345',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Act
      await providerBox.put(provider.id, provider);

      // Assert
      final retrieved = providerBox.get(provider.id);
      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals(provider.id));
      expect(retrieved.name, equals(provider.name));
    });

    test('应该能够更新AI提供商', () async {
      // Arrange
      final provider = AIProviderModel(
        id: 'test_provider',
        name: 'Test Provider',
        displayName: 'Test',
        baseUrl: 'https://api.test.com',
        apiKey: 'test_key_12345',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await providerBox.put(provider.id, provider);

      // Act
      final updated = AIProviderModel(
        id: 'test_provider',
        name: 'Updated Provider',
        displayName: 'Updated',
        baseUrl: 'https://api.test.com',
        apiKey: 'new_key_67890',
        createdAt: provider.createdAt,
        updatedAt: DateTime.now(),
      );
      await providerBox.put(updated.id, updated);

      // Assert
      final retrieved = providerBox.get(provider.id);
      expect(retrieved, isNotNull);
      expect(retrieved!.name, equals('Updated Provider'));
      expect(retrieved.apiKey, equals('new_key_67890'));
    });

    test('应该能够删除AI提供商', () async {
      // Arrange
      final provider = AIProviderModel(
        id: 'test_provider',
        name: 'Test Provider',
        displayName: 'Test',
        baseUrl: 'https://api.test.com',
        apiKey: 'test_key_12345',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await providerBox.put(provider.id, provider);

      // Act
      await providerBox.delete(provider.id);

      // Assert
      final retrieved = providerBox.get(provider.id);
      expect(retrieved, isNull);
    });

    test('应该能够添加价值观模板', () async {
      // Arrange
      final template = ValueTemplateModel(
        id: 'test_template',
        name: 'Test Template',
        description: 'Test Description',
        category: 'Politics',
        keywords: ['test', 'example'],
        weight: 0.5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Act
      await templateBox.put(template.id, template);

      // Assert
      final retrieved = templateBox.get(template.id);
      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals(template.id));
      expect(retrieved.name, equals(template.name));
    });

    test('应该能够查询所有AI提供商', () async {
      // Arrange
      final providers = List.generate(
          3,
          (index) => AIProviderModel(
                id: 'provider_$index',
                name: 'Provider $index',
                displayName: 'Provider $index',
                baseUrl: 'https://api.test.com',
                apiKey: 'key_$index',
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ));

      for (var provider in providers) {
        await providerBox.put(provider.id, provider);
      }

      // Act
      final allProviders = providerBox.values.toList();

      // Assert
      expect(allProviders.length, equals(3));
    });

    test('应该能够清空Box', () async {
      // Arrange
      final template = ValueTemplateModel(
        id: 'test_template',
        name: 'Test Template',
        description: 'Test Description',
        category: 'Politics',
        keywords: ['test', 'example'],
        weight: 0.5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await templateBox.put(template.id, template);

      // Act
      await templateBox.clear();

      // Assert
      final allTemplates = templateBox.values.toList();
      expect(allTemplates.length, equals(0));
    });
  });

  group('StorageService - 单例模式', () {
    test('应该返回相同的实例', () {
      // Act
      final instance1 = StorageService();
      final instance2 = StorageService();

      // Assert
      expect(identical(instance1, instance2), isTrue);
    });
  });

  group('StorageService - 边界条件', () {
    setUpAll(() async {
      await StorageService.init(initializeDefaults: false);
    });

    tearDownAll(() async {
      await StorageService.reset();
    });

    test('应该处理空Box', () async {
      // Act
      final box = await StorageService.aiProviderBox;

      // Assert
      expect(box.values.isEmpty, isTrue);
      expect(box.length, equals(0));
    });

    test('应该处理不存在的Key', () async {
      // Act
      final box = await StorageService.aiProviderBox;
      final result = box.get('non_existent_key');

      // Assert
      expect(result, isNull);
    });

    test('应该处理特殊字符ID', () async {
      // Arrange
      final box = await StorageService.aiProviderBox;
      final specialId = '测试-id_123!@#';

      final provider = AIProviderModel(
        id: specialId,
        name: 'Special Provider',
        displayName: 'Special',
        baseUrl: 'https://api.test.com',
        apiKey: 'test_key',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Act
      await box.put(specialId, provider);

      // Assert
      final retrieved = box.get(specialId);
      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals(specialId));

      // Cleanup
      await box.delete(specialId);
    });
  });
}
