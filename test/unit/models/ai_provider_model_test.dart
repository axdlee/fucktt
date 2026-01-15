// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:value_filter/models/ai_provider_model.dart';

import '../test_helper.dart';

void main() {
  group('AIProviderModel', () {
    late Box<AIProviderModel> aiProviderBox;

    setUpAll(() async {
      await TestHelper.setUpTestEnvironment();
      Hive.registerAdapter(AIProviderModelAdapter());
      Hive.registerAdapter(ModelConfigAdapter());
    });

    setUp(() async {
      await Hive.deleteBoxFromDisk('ai_providers');
      aiProviderBox = await Hive.openBox<AIProviderModel>('ai_providers');
    });

    tearDown(() async {
      await aiProviderBox.close();
    });

    tearDownAll(() async {
      await TestHelper.tearDownTestEnvironment();
    });

    test('应该正确初始化', () {
      final now = DateTime.now();
      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        createdAt: now,
        updatedAt: now,
      );

      expect(provider.id, equals('test_id'));
      expect(provider.name, equals('OpenAI'));
      expect(provider.displayName, equals('OpenAI GPT'));
      expect(provider.baseUrl, equals('https://api.openai.com/v1'));
      expect(provider.apiKey, equals('sk-test'));
      expect(provider.headers, equals({}));
      expect(provider.supportedModels, equals([]));
      expect(provider.enabled, isTrue);
      expect(provider.description, isNull);
      expect(provider.priority, equals(0));
      expect(provider.customConfig, equals({}));
    });

    test('应该正确使用默认值', () {
      final now = DateTime.now();
      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        createdAt: now,
        updatedAt: now,
      );

      expect(provider.enabled, isTrue);
      expect(provider.headers, equals({}));
      expect(provider.supportedModels, isEmpty);
      expect(provider.priority, equals(0));
      expect(provider.customConfig, equals({}));
    });

    test('copyWith应该正确复制所有字段', () {
      final now = DateTime.now();
      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        headers: {'Authorization': 'Bearer token'},
        supportedModels: [
          ModelConfig(
            modelId: 'gpt-4',
            displayName: 'GPT-4',
          ),
        ],
        enabled: false,
        description: 'Test provider',
        createdAt: now,
        updatedAt: now,
        priority: 5,
        customConfig: {'timeout': 30},
      );

      final copied = provider.copyWith(
        name: 'Claude',
        enabled: true,
      );

      expect(copied.id, equals('test_id')); // 未更改
      expect(copied.name, equals('Claude')); // 已更改
      expect(copied.displayName, equals('OpenAI GPT')); // 未更改
      expect(copied.enabled, isTrue); // 已更改
      expect(copied.priority, equals(5)); // 未更改
    });

    test('copyWith应该正确支持可选参数', () {
      final now = DateTime.now();
      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        createdAt: now,
        updatedAt: now,
        description: null,
      );

      final copied = provider.copyWith(description: 'New description');

      expect(copied.description, equals('New description'));
    });

    test('基于id的相等性测试', () {
      final now = DateTime.now();
      final provider1 = AIProviderModel(
        id: 'same_id',
        name: 'Provider1',
        displayName: 'Display 1',
        baseUrl: 'https://api1.com',
        apiKey: 'key1',
        createdAt: now,
        updatedAt: now,
      );

      final provider2 = AIProviderModel(
        id: 'same_id',
        name: 'Provider2',
        displayName: 'Display 2',
        baseUrl: 'https://api2.com',
        apiKey: 'key2',
        createdAt: now,
        updatedAt: now,
      );

      expect(provider1, equals(provider2));
      expect(provider1.hashCode, equals(provider2.hashCode));
    });

    test('不同id的provider应该不相等', () {
      final now = DateTime.now();
      final provider1 = AIProviderModel(
        id: 'id1',
        name: 'Same Name',
        displayName: 'Same Display',
        baseUrl: 'https://api.com',
        apiKey: 'key',
        createdAt: now,
        updatedAt: now,
      );

      final provider2 = AIProviderModel(
        id: 'id2',
        name: 'Same Name',
        displayName: 'Same Display',
        baseUrl: 'https://api.com',
        apiKey: 'key',
        createdAt: now,
        updatedAt: now,
      );

      expect(provider1, isNot(equals(provider2)));
    });

    test('应该正确序列化为JSON', () {
      final now = DateTime.parse('2024-01-01T00:00:00.000Z');
      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        createdAt: now,
        updatedAt: now,
      );

      final json = provider.toJson();

      expect(json['id'], equals('test_id'));
      expect(json['name'], equals('OpenAI'));
      expect(json['displayName'], equals('OpenAI GPT'));
      expect(json['baseUrl'], equals('https://api.openai.com/v1'));
      expect(json['apiKey'], equals('sk-test'));
      expect(json['createdAt'], equals(now.toIso8601String()));
      expect(json['updatedAt'], equals(now.toIso8601String()));
    });

    test('应该正确从JSON反序列化', () {
      final now = DateTime.parse('2024-01-01T00:00:00.000Z');
      final json = {
        'id': 'test_id',
        'name': 'OpenAI',
        'displayName': 'OpenAI GPT',
        'baseUrl': 'https://api.openai.com/v1',
        'apiKey': 'sk-test',
        'headers': {},
        'supportedModels': [],
        'enabled': true,
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'priority': 0,
        'customConfig': {},
      };

      final provider = AIProviderModel.fromJson(json);

      expect(provider.id, equals('test_id'));
      expect(provider.name, equals('OpenAI'));
      expect(provider.displayName, equals('OpenAI GPT'));
      expect(provider.baseUrl, equals('https://api.openai.com/v1'));
      expect(provider.apiKey, equals('sk-test'));
    });

    test('应该正确存储到Hive', () {
      final now = DateTime.now();
      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        createdAt: now,
        updatedAt: now,
      );

      aiProviderBox.put('key1', provider);
      final retrieved = aiProviderBox.get('key1');

      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals(provider.id));
      expect(retrieved.name, equals(provider.name));
      expect(retrieved.apiKey, equals(provider.apiKey));
    });

    test('应该支持带有ModelConfig的supportedModels', () {
      final now = DateTime.now();
      final config1 = ModelConfig(
        modelId: 'gpt-4',
        displayName: 'GPT-4',
        maxTokens: 8192,
        temperature: 0.8,
      );
      final config2 = ModelConfig(
        modelId: 'gpt-3.5-turbo',
        displayName: 'GPT-3.5 Turbo',
        maxTokens: 4096,
        temperature: 0.7,
        topP: 0.9,
      );

      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        supportedModels: [config1, config2],
        createdAt: now,
        updatedAt: now,
      );

      expect(provider.supportedModels.length, equals(2));
      expect(provider.supportedModels[0].modelId, equals('gpt-4'));
      expect(provider.supportedModels[1].modelId, equals('gpt-3.5-turbo'));
      expect(provider.supportedModels[0].temperature, equals(0.8));
      expect(provider.supportedModels[1].topP, equals(0.9));
    });

    test('应该支持headers', () {
      final now = DateTime.now();
      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        headers: {
          'Authorization': 'Bearer token',
          'Content-Type': 'application/json',
        },
        createdAt: now,
        updatedAt: now,
      );

      expect(provider.headers.length, equals(2));
      expect(provider.headers['Authorization'], equals('Bearer token'));
      expect(provider.headers['Content-Type'], equals('application/json'));
    });

    test('应该支持priority字段', () {
      final now = DateTime.now();
      final provider1 = AIProviderModel(
        id: 'id1',
        name: 'Provider1',
        displayName: 'Display 1',
        baseUrl: 'https://api1.com',
        apiKey: 'key1',
        priority: 0,
        createdAt: now,
        updatedAt: now,
      );

      final provider2 = AIProviderModel(
        id: 'id2',
        name: 'Provider2',
        displayName: 'Display 2',
        baseUrl: 'https://api2.com',
        apiKey: 'key2',
        priority: 5,
        createdAt: now,
        updatedAt: now,
      );

      expect(provider1.priority, equals(0));
      expect(provider2.priority, equals(5));
      expect(provider1.priority < provider2.priority, isTrue);
    });

    test('应该支持customConfig', () {
      final now = DateTime.now();
      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        customConfig: {
          'timeout': 30,
          'retries': 3,
          'proxy': 'http://proxy.com',
        },
        createdAt: now,
        updatedAt: now,
      );

      expect(provider.customConfig['timeout'], equals(30));
      expect(provider.customConfig['retries'], equals(3));
      expect(provider.customConfig['proxy'], equals('http://proxy.com'));
    });

    test('应该正确处理空description', () {
      final now = DateTime.now();
      final provider = AIProviderModel(
        id: 'test_id',
        name: 'OpenAI',
        displayName: 'OpenAI GPT',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        description: null,
        createdAt: now,
        updatedAt: now,
      );

      expect(provider.description, isNull);
    });
  });

  group('ModelConfig', () {
    test('应该正确初始化', () {
      final config = ModelConfig(
        modelId: 'gpt-4',
        displayName: 'GPT-4',
      );

      expect(config.modelId, equals('gpt-4'));
      expect(config.displayName, equals('GPT-4'));
      expect(config.maxTokens, equals(4096));
      expect(config.temperature, equals(0.7));
      expect(config.topP, isNull);
      expect(config.frequencyPenalty, isNull);
      expect(config.presencePenalty, isNull);
      expect(config.parameters, equals({}));
      expect(config.enabled, isTrue);
      expect(config.description, isNull);
    });

    test('应该正确使用默认值', () {
      final config = ModelConfig(
        modelId: 'gpt-4',
        displayName: 'GPT-4',
      );

      expect(config.maxTokens, equals(4096));
      expect(config.temperature, equals(0.7));
      expect(config.enabled, isTrue);
      expect(config.parameters, isEmpty);
    });

    test('应该正确初始化所有可选字段', () {
      final config = ModelConfig(
        modelId: 'gpt-4',
        displayName: 'GPT-4',
        maxTokens: 8192,
        temperature: 0.8,
        topP: 0.9,
        frequencyPenalty: 0.5,
        presencePenalty: 0.3,
        parameters: {'custom': 'value'},
        enabled: false,
        description: 'Custom description',
      );

      expect(config.maxTokens, equals(8192));
      expect(config.temperature, equals(0.8));
      expect(config.topP, equals(0.9));
      expect(config.frequencyPenalty, equals(0.5));
      expect(config.presencePenalty, equals(0.3));
      expect(config.parameters['custom'], equals('value'));
      expect(config.enabled, isFalse);
      expect(config.description, equals('Custom description'));
    });

    test('copyWith应该正确复制所有字段', () {
      final config = ModelConfig(
        modelId: 'gpt-4',
        displayName: 'GPT-4',
        maxTokens: 4096,
        temperature: 0.7,
        topP: 0.9,
        frequencyPenalty: 0.5,
        presencePenalty: 0.3,
        parameters: {'custom': 'value'},
        enabled: false,
        description: 'Custom description',
      );

      final copied = config.copyWith(
        maxTokens: 8192,
        enabled: true,
      );

      expect(copied.modelId, equals('gpt-4')); // 未更改
      expect(copied.maxTokens, equals(8192)); // 已更改
      expect(copied.temperature, equals(0.7)); // 未更改
      expect(copied.enabled, isTrue); // 已更改
      expect(copied.topP, equals(0.9)); // 未更改
    });

    test('应该正确序列化为JSON', () {
      final config = ModelConfig(
        modelId: 'gpt-4',
        displayName: 'GPT-4',
        maxTokens: 4096,
        temperature: 0.7,
      );

      final json = config.toJson();

      expect(json['modelId'], equals('gpt-4'));
      expect(json['displayName'], equals('GPT-4'));
      expect(json['maxTokens'], equals(4096));
      expect(json['temperature'], equals(0.7));
    });

    test('应该正确从JSON反序列化', () {
      final json = {
        'modelId': 'gpt-4',
        'displayName': 'GPT-4',
        'maxTokens': 8192,
        'temperature': 0.8,
        'topP': 0.9,
        'frequencyPenalty': 0.5,
        'presencePenalty': 0.3,
        'parameters': {},
        'enabled': true,
        'description': 'Test',
      };

      final config = ModelConfig.fromJson(json);

      expect(config.modelId, equals('gpt-4'));
      expect(config.displayName, equals('GPT-4'));
      expect(config.maxTokens, equals(8192));
      expect(config.temperature, equals(0.8));
      expect(config.topP, equals(0.9));
      expect(config.frequencyPenalty, equals(0.5));
      expect(config.presencePenalty, equals(0.3));
    });

    test('应该支持可选的惩罚参数', () {
      final config1 = ModelConfig(
        modelId: 'gpt-4',
        displayName: 'GPT-4',
      );

      final config2 = ModelConfig(
        modelId: 'gpt-3.5-turbo',
        displayName: 'GPT-3.5',
        frequencyPenalty: 0.5,
        presencePenalty: 0.3,
      );

      expect(config1.frequencyPenalty, isNull);
      expect(config1.presencePenalty, isNull);
      expect(config2.frequencyPenalty, equals(0.5));
      expect(config2.presencePenalty, equals(0.3));
    });

    test('应该支持自定义parameters', () {
      final config = ModelConfig(
        modelId: 'gpt-4',
        displayName: 'GPT-4',
        parameters: {
          'custom_param1': 'value1',
          'custom_param2': 42,
          'custom_param3': true,
        },
      );

      expect(config.parameters['custom_param1'], equals('value1'));
      expect(config.parameters['custom_param2'], equals(42));
      expect(config.parameters['custom_param3'], isTrue);
    });

    test('应该支持enabled字段', () {
      final config1 = ModelConfig(
        modelId: 'gpt-4',
        displayName: 'GPT-4',
        enabled: true,
      );

      final config2 = ModelConfig(
        modelId: 'gpt-3.5-turbo',
        displayName: 'GPT-3.5',
        enabled: false,
      );

      expect(config1.enabled, isTrue);
      expect(config2.enabled, isFalse);
    });
  });
}
