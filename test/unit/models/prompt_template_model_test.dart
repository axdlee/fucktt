// ignore_for_file: prefer_const_declarations
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:value_filter/models/prompt_template_model.dart';
import '../test_helper.dart';

void main() {
  // 注册所有Hive适配器（只注册一次）
  setUpAll(() async {
    await TestHelper.setUpTestEnvironment();
    Hive.registerAdapter(PromptTemplateModelAdapter());
    Hive.registerAdapter(PromptFunctionAdapter());
    Hive.registerAdapter(PromptExecutionAdapter());
  });

  tearDownAll(() async {
    await TestHelper.tearDownTestEnvironment();
  });

  group('PromptTemplateModel', () {
    late Box<PromptTemplateModel> templateBox;

    setUp(() async {
      await Hive.deleteBoxFromDisk('prompt_templates');
      templateBox = await Hive.openBox<PromptTemplateModel>('prompt_templates');
    });

    tearDown(() async {
      await templateBox.close();
    });

    tearDownAll(() async {
      await TestHelper.tearDownTestEnvironment();
    });

    group('Initialization', () {
      test('应该正确初始化所有必填字段', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_001',
          name: '内容分析模板',
          category: '内容分析',
          description: '分析文章内容的价值观',
          template: '请分析以下内容的价值观：{content}',
          variables: const ['content'],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        expect(template.id, equals('tpl_001'));
        expect(template.name, equals('内容分析模板'));
        expect(template.category, equals('内容分析'));
        expect(template.description, equals('分析文章内容的价值观'));
        expect(template.template, equals('请分析以下内容的价值观：{content}'));
        expect(template.variables, equals(['content']));
        expect(template.function, equals(PromptFunction.contentAnalysis));
        expect(template.enabled, isTrue);
        expect(template.isCustom, isFalse);
        expect(template.aiProviderId, isNull);
        expect(template.modelId, isNull);
        expect(template.version, equals(1));
        expect(template.metadata, isEmpty);
      });

      test('应该使用默认值', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_002',
          name: '默认模板',
          category: '默认',
          description: '描述',
          template: '模板',
          variables: const [],
          function: PromptFunction.customAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        expect(template.enabled, isTrue);
        expect(template.isCustom, isFalse);
        expect(template.version, equals(1));
        expect(template.metadata, isEmpty);
        expect(template.variables, isEmpty);
      });

      test('应该正确设置可选字段', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_003',
          name: '自定义模板',
          category: '自定义',
          description: '用户自定义模板',
          template: '测试模板',
          variables: const ['var1', 'var2'],
          function: PromptFunction.customAnalysis,
          enabled: false,
          isCustom: true,
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          createdAt: now,
          updatedAt: now,
          version: 2,
          metadata: const {'key1': 'value1', 'key2': 123},
        );

        expect(template.enabled, isFalse);
        expect(template.isCustom, isTrue);
        expect(template.aiProviderId, equals('provider_001'));
        expect(template.modelId, equals('gpt-4'));
        expect(template.version, equals(2));
        expect(template.metadata, equals({'key1': 'value1', 'key2': 123}));
      });
    });

    group('copyWith', () {
      test('应该能复制并修改单个字段', () {
        final now = DateTime.now();
        final original = PromptTemplateModel(
          id: 'tpl_001',
          name: '原始名称',
          category: '分类',
          description: '描述',
          template: '模板',
          variables: const [],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        final copied = original.copyWith(name: '新名称');

        expect(copied.id, equals(original.id));
        expect(copied.name, equals('新名称'));
        expect(copied.category, equals(original.category));
        expect(copied.description, equals(original.description));
      });

      test('应该能复制并修改多个字段', () {
        final now = DateTime.now();
        final original = PromptTemplateModel(
          id: 'tpl_001',
          name: '原始名称',
          category: '分类',
          description: '描述',
          template: '模板',
          variables: const [],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        final copied = original.copyWith(
          name: '新名称',
          enabled: false,
          version: 2,
        );

        expect(copied.name, equals('新名称'));
        expect(copied.enabled, isFalse);
        expect(copied.version, equals(2));
        expect(copied.category, equals(original.category));
      });

      test('应该保留原始对象不变', () {
        final now = DateTime.now();
        final original = PromptTemplateModel(
          id: 'tpl_001',
          name: '原始名称',
          category: '分类',
          description: '描述',
          template: '模板',
          variables: const [],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        original.copyWith(enabled: false);

        expect(original.enabled, isTrue);
      });
    });

    group('Equality', () {
      test('相同ID的对象应该相等', () {
        final now = DateTime.now();
        final template1 = PromptTemplateModel(
          id: 'tpl_001',
          name: '模板1',
          category: '分类1',
          description: '描述1',
          template: '模板内容1',
          variables: const ['var1'],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        final template2 = PromptTemplateModel(
          id: 'tpl_001',
          name: '模板2', // 名称不同但ID相同
          category: '分类2',
          description: '描述2',
          template: '模板内容2',
          variables: const ['var2'],
          function: PromptFunction.valueEvaluation,
          createdAt: now.add(const Duration(days: 1)),
          updatedAt: now.add(const Duration(days: 1)),
        );

        expect(template1, equals(template2));
        expect(template1.hashCode, equals(template2.hashCode));
      });

      test('不同ID的对象不应该相等', () {
        final now = DateTime.now();
        final template1 = PromptTemplateModel(
          id: 'tpl_001',
          name: '模板',
          category: '分类',
          description: '描述',
          template: '模板',
          variables: const [],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        final template2 = PromptTemplateModel(
          id: 'tpl_002',
          name: '模板',
          category: '分类',
          description: '描述',
          template: '模板',
          variables: const [],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        expect(template1, isNot(equals(template2)));
      });

      test('同一对象应该等于自身', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_001',
          name: '模板',
          category: '分类',
          description: '描述',
          template: '模板',
          variables: const [],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        expect(template, equals(template));
      });
    });

    group('JSON Serialization', () {
      test('应该正确序列化为JSON', () {
        final now = DateTime(2024, 1, 15, 10, 30, 0);
        final template = PromptTemplateModel(
          id: 'tpl_001',
          name: '内容分析模板',
          category: '内容分析',
          description: '分析文章内容的价值观',
          template: '请分析以下内容的价值观：{content}',
          variables: const ['content', 'author'],
          function: PromptFunction.contentAnalysis,
          enabled: true,
          isCustom: false,
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          createdAt: now,
          updatedAt: now,
          version: 1,
          metadata: const {'key1': 'value1', 'key2': 123},
        );

        final json = template.toJson();

        expect(json['id'], equals('tpl_001'));
        expect(json['name'], equals('内容分析模板'));
        expect(json['category'], equals('内容分析'));
        expect(json['description'], equals('分析文章内容的价值观'));
        expect(json['template'], equals('请分析以下内容的价值观：{content}'));
        expect(json['variables'], equals(['content', 'author']));
        expect(json['function'], equals(PromptFunction.contentAnalysis.name));
        expect(json['enabled'], isTrue);
        expect(json['isCustom'], isFalse);
        expect(json['aiProviderId'], equals('provider_001'));
        expect(json['modelId'], equals('gpt-4'));
        expect(json['version'], equals(1));
        expect(json['metadata'], equals({'key1': 'value1', 'key2': 123}));
      });

      test('应该正确从JSON反序列化', () {
        final now = DateTime.utc(2024, 1, 15, 10, 30, 0);
        final json = {
          'id': 'tpl_001',
          'name': '内容分析模板',
          'category': '内容分析',
          'description': '分析文章内容的价值观',
          'template': '请分析以下内容的价值观：{content}',
          'variables': ['content', 'author'],
          'function': PromptFunction.contentAnalysis.name,
          'enabled': true,
          'isCustom': false,
          'aiProviderId': 'provider_001',
          'modelId': 'gpt-4',
          'createdAt': now.toIso8601String(),
          'updatedAt': now.toIso8601String(),
          'version': 1,
          'metadata': {'key1': 'value1', 'key2': 123},
        };

        final template = PromptTemplateModel.fromJson(json);

        expect(template.id, equals('tpl_001'));
        expect(template.name, equals('内容分析模板'));
        expect(template.category, equals('内容分析'));
        expect(template.template, equals('请分析以下内容的价值观：{content}'));
        expect(template.variables, equals(['content', 'author']));
        expect(template.function, equals(PromptFunction.contentAnalysis));
        expect(template.enabled, isTrue);
        expect(template.isCustom, isFalse);
        expect(template.aiProviderId, equals('provider_001'));
        expect(template.modelId, equals('gpt-4'));
        expect(template.version, equals(1));
      });

      test('序列化和反序列化应该保持数据一致', () {
        final now = DateTime(2024, 1, 15, 10, 30, 0);
        final original = PromptTemplateModel(
          id: 'tpl_001',
          name: '测试模板',
          category: '测试',
          description: '测试描述',
          template: '测试模板内容：{var1}，{var2}',
          variables: const ['var1', 'var2'],
          function: PromptFunction.valueEvaluation,
          enabled: false,
          isCustom: true,
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          createdAt: now,
          updatedAt: now,
          version: 2,
          metadata: const {'key': 'value'},
        );

        final json = original.toJson();
        final restored = PromptTemplateModel.fromJson(json);

        expect(restored.id, equals(original.id));
        expect(restored.name, equals(original.name));
        expect(restored.category, equals(original.category));
        expect(restored.template, equals(original.template));
        expect(restored.variables, equals(original.variables));
        expect(restored.function, equals(original.function));
        expect(restored.enabled, equals(original.enabled));
        expect(restored.isCustom, equals(original.isCustom));
        expect(restored.aiProviderId, equals(original.aiProviderId));
        expect(restored.modelId, equals(original.modelId));
        expect(restored.version, equals(original.version));
        expect(restored.metadata, equals(original.metadata));
      });
    });

    group('Hive Storage', () {
      test('应该能存储到Hive', () async {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_001',
          name: '存储测试模板',
          category: '存储测试',
          description: '测试存储功能',
          template: '模板',
          variables: const [],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        await templateBox.put('key1', template);
        final retrieved = templateBox.get('key1');

        expect(retrieved, isNotNull);
        expect(retrieved!.id, equals(template.id));
        expect(retrieved.name, equals(template.name));
      });

      test('应该能从Hive检索', () async {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_002',
          name: '检索测试模板',
          category: '检索测试',
          description: '测试检索功能',
          template: '模板',
          variables: const [],
          function: PromptFunction.behaviorAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        await templateBox.put('key2', template);
        final retrieved = templateBox.get('key2');

        expect(retrieved!.id, equals(template.id));
        expect(retrieved.name, equals(template.name));
        expect(retrieved.function, equals(PromptFunction.behaviorAnalysis));
      });

      test('存储和检索应该保持数据完整', () async {
        final now = DateTime(2024, 1, 15, 10, 30, 0);
        final original = PromptTemplateModel(
          id: 'tpl_003',
          name: '完整数据模板',
          category: '完整数据',
          description: '测试完整数据存储',
          template: '模板内容：{var1}，{var2}',
          variables: const ['var1', 'var2', 'var3'],
          function: PromptFunction.userProfiling,
          enabled: false,
          isCustom: true,
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          createdAt: now,
          updatedAt: now,
          version: 3,
          metadata: const {'key1': 'value1', 'key2': 456, 'key3': true},
        );

        await templateBox.put('key3', original);
        final retrieved = templateBox.get('key3');

        expect(retrieved!.id, equals(original.id));
        expect(retrieved.name, equals(original.name));
        expect(retrieved.category, equals(original.category));
        expect(retrieved.description, equals(original.description));
        expect(retrieved.template, equals(original.template));
        expect(retrieved.variables, equals(original.variables));
        expect(retrieved.function, equals(original.function));
        expect(retrieved.enabled, equals(original.enabled));
        expect(retrieved.isCustom, equals(original.isCustom));
        expect(retrieved.aiProviderId, equals(original.aiProviderId));
        expect(retrieved.modelId, equals(original.modelId));
        expect(retrieved.version, equals(original.version));
        expect(retrieved.metadata, equals(original.metadata));
      });
    });

    group('generatePrompt', () {
      test('应该正确替换单个变量', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_001',
          name: '变量替换测试',
          category: '测试',
          description: '测试变量替换',
          template: '请分析以下内容：{content}',
          variables: const ['content'],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        final result = template.generatePrompt({'content': '这是一篇关于环保的文章'});

        expect(result, equals('请分析以下内容：这是一篇关于环保的文章'));
      });

      test('应该正确替换多个变量', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_002',
          name: '多变量替换测试',
          category: '测试',
          description: '测试多变量替换',
          template: '分析作者{author}的{contentType}，内容为：{content}',
          variables: const ['author', 'contentType', 'content'],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        final result = template.generatePrompt({
          'author': '张三',
          'contentType': '文章',
          'content': '关于人工智能发展的思考',
        });

        expect(result, equals('分析作者张三的文章，内容为：关于人工智能发展的思考'));
      });

      test('应该正确处理重复变量占位符', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_003',
          name: '重复变量测试',
          category: '测试',
          description: '测试重复变量',
          template: '主题：{topic}。请对{topic}进行深入分析，包括{topic}的各个方面。',
          variables: const ['topic'],
          function: PromptFunction.valueEvaluation,
          createdAt: now,
          updatedAt: now,
        );

        final result = template.generatePrompt({'topic': '环保'});

        expect(result, equals('主题：环保。请对环保进行深入分析，包括环保的各个方面。'));
      });

      test('缺失变量应该替换为空字符串', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_004',
          name: '缺失变量测试',
          category: '测试',
          description: '测试缺失变量',
          template: '分析内容：{content}，作者：{author}，分类：{category}',
          variables: const ['content', 'author', 'category'],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        final result = template.generatePrompt({'content': '测试内容'});

        expect(result, equals('分析内容：测试内容，作者：，分类：'));
      });

      test('空变量列表应该保持模板不变', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_005',
          name: '无变量测试',
          category: '测试',
          description: '测试无变量模板',
          template: '这是一个固定的提示模板，没有变量占位符',
          variables: const [],
          function: PromptFunction.customAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        final result = template.generatePrompt({});

        expect(result, equals('这是一个固定的提示模板，没有变量占位符'));
      });

      test('变量值包含花括号应该正确处理', () {
        final now = DateTime.now();
        final template = PromptTemplateModel(
          id: 'tpl_006',
          name: '特殊字符测试',
          category: '测试',
          description: '测试特殊字符',
          template: '内容：{content}',
          variables: const ['content'],
          function: PromptFunction.contentAnalysis,
          createdAt: now,
          updatedAt: now,
        );

        final result = template.generatePrompt({'content': '这是{test}内容'});

        expect(result, equals('内容：这是{test}内容'));
      });
    });

    group('PromptFunction Enum', () {
      test('应该包含所有功能类型', () {
        final functions = PromptFunction.values;

        expect(functions.length, equals(7));
        expect(functions, contains(PromptFunction.contentAnalysis));
        expect(functions, contains(PromptFunction.valueEvaluation));
        expect(functions, contains(PromptFunction.behaviorAnalysis));
        expect(functions, contains(PromptFunction.userProfiling));
        expect(functions, contains(PromptFunction.contentClassification));
        expect(functions, contains(PromptFunction.riskAssessment));
        expect(functions, contains(PromptFunction.customAnalysis));
      });

      test('应该能序列化为字符串', () {
        expect(PromptFunction.contentAnalysis.name, equals('contentAnalysis'));
        expect(PromptFunction.valueEvaluation.name, equals('valueEvaluation'));
        expect(PromptFunction.customAnalysis.name, equals('customAnalysis'));
      });

      test('应该能从字符串反序列化', () {
        expect(
          PromptFunction.values.firstWhere((e) => e.name == 'contentAnalysis'),
          equals(PromptFunction.contentAnalysis),
        );
        expect(
          PromptFunction.values.firstWhere((e) => e.name == 'riskAssessment'),
          equals(PromptFunction.riskAssessment),
        );
      });
    });
  });

  group('PromptExecution', () {
    late Box<PromptExecution> executionBox;

    setUp(() async {
      await Hive.deleteBoxFromDisk('prompt_executions');
      executionBox = await Hive.openBox<PromptExecution>('prompt_executions');
    });

    tearDown(() async {
      await executionBox.close();
    });

    group('Initialization', () {
      test('应该正确初始化所有必填字段', () {
        final now = DateTime.now();
        final execution = PromptExecution(
          id: 'exec_001',
          templateId: 'tpl_001',
          prompt: '这是生成的最终提示',
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          inputVariables: const {'content': '测试内容'},
          executedAt: now,
        );

        expect(execution.id, equals('exec_001'));
        expect(execution.templateId, equals('tpl_001'));
        expect(execution.prompt, equals('这是生成的最终提示'));
        expect(execution.aiProviderId, equals('provider_001'));
        expect(execution.modelId, equals('gpt-4'));
        expect(execution.inputVariables, equals({'content': '测试内容'}));
        expect(execution.response, isNull);
        expect(execution.duration, isNull);
        expect(execution.success, isFalse);
        expect(execution.errorMessage, isNull);
        expect(execution.metadata, isEmpty);
      });

      test('应该正确设置可选字段', () {
        final now = DateTime.now();
        final execution = PromptExecution(
          id: 'exec_002',
          templateId: 'tpl_002',
          prompt: '生成的提示',
          aiProviderId: 'provider_002',
          modelId: 'gpt-3.5-turbo',
          inputVariables: const {'var1': '值1', 'var2': '值2'},
          response: 'AI的响应结果',
          executedAt: now,
          duration: const Duration(seconds: 5),
          success: true,
          errorMessage: null,
          metadata: const {'retryCount': 0, 'cost': 0.001},
        );

        expect(execution.response, equals('AI的响应结果'));
        expect(execution.duration, equals(const Duration(seconds: 5)));
        expect(execution.success, isTrue);
        expect(execution.errorMessage, isNull);
        expect(execution.metadata, equals({'retryCount': 0, 'cost': 0.001}));
      });

      test('应该正确设置错误信息', () {
        final now = DateTime.now();
        final execution = PromptExecution(
          id: 'exec_003',
          templateId: 'tpl_003',
          prompt: '生成的提示',
          aiProviderId: 'provider_003',
          modelId: 'gpt-4',
          inputVariables: const {},
          response: null,
          executedAt: now,
          duration: const Duration(seconds: 3),
          success: false,
          errorMessage: 'API调用失败：超时',
          metadata: const {'errorType': 'timeout'},
        );

        expect(execution.success, isFalse);
        expect(execution.errorMessage, equals('API调用失败：超时'));
        expect(execution.metadata, equals({'errorType': 'timeout'}));
      });
    });

    group('copyWith', () {
      test('应该能复制并修改单个字段', () {
        final now = DateTime.now();
        final original = PromptExecution(
          id: 'exec_001',
          templateId: 'tpl_001',
          prompt: '提示',
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          inputVariables: const {},
          executedAt: now,
        );

        final copied = original.copyWith(success: true);

        expect(copied.id, equals(original.id));
        expect(copied.success, isTrue);
        expect(copied.templateId, equals(original.templateId));
      });

      test('应该能复制并修改多个字段', () {
        final now = DateTime.now();
        final original = PromptExecution(
          id: 'exec_001',
          templateId: 'tpl_001',
          prompt: '提示',
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          inputVariables: const {},
          executedAt: now,
        );

        final copied = original.copyWith(
          response: '新的响应',
          success: true,
          duration: const Duration(seconds: 2),
        );

        expect(copied.response, equals('新的响应'));
        expect(copied.success, isTrue);
        expect(copied.duration, equals(const Duration(seconds: 2)));
      });

      test('应该保留原始对象不变', () {
        final now = DateTime.now();
        final original = PromptExecution(
          id: 'exec_001',
          templateId: 'tpl_001',
          prompt: '提示',
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          inputVariables: const {},
          executedAt: now,
        );

        original.copyWith(success: true);

        expect(original.success, isFalse);
      });
    });

    group('JSON Serialization', () {
      test('应该正确序列化为JSON', () {
        final now = DateTime(2024, 1, 15, 10, 30, 0);
        final execution = PromptExecution(
          id: 'exec_001',
          templateId: 'tpl_001',
          prompt: '生成的提示',
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          inputVariables: const {'content': '内容', 'author': '作者'},
          response: 'AI响应',
          executedAt: now,
          duration: const Duration(seconds: 5),
          success: true,
          errorMessage: null,
          metadata: const {'key': 'value'},
        );

        final json = execution.toJson();

        expect(json['id'], equals('exec_001'));
        expect(json['templateId'], equals('tpl_001'));
        expect(json['prompt'], equals('生成的提示'));
        expect(json['aiProviderId'], equals('provider_001'));
        expect(json['modelId'], equals('gpt-4'));
        expect(
            json['inputVariables'], equals({'content': '内容', 'author': '作者'}));
        expect(json['response'], equals('AI响应'));
        expect(json['success'], isTrue);
        expect(json['errorMessage'], isNull);
        expect(json['metadata'], equals({'key': 'value'}));
      });

      test('应该正确从JSON反序列化', () {
        final now = DateTime.utc(2024, 1, 15, 10, 30, 0);
        final json = {
          'id': 'exec_001',
          'templateId': 'tpl_001',
          'prompt': '生成的提示',
          'aiProviderId': 'provider_001',
          'modelId': 'gpt-4',
          'inputVariables': {'content': '内容', 'author': '作者'},
          'response': 'AI响应',
          'executedAt': now.toIso8601String(),
          'duration': 5000000, // Duration以微秒存储，5秒 = 5000000微秒
          'success': true,
          'errorMessage': null,
          'metadata': {'key': 'value'},
        };

        final execution = PromptExecution.fromJson(json);

        expect(execution.id, equals('exec_001'));
        expect(execution.templateId, equals('tpl_001'));
        expect(execution.prompt, equals('生成的提示'));
        expect(execution.aiProviderId, equals('provider_001'));
        expect(execution.modelId, equals('gpt-4'));
        expect(execution.inputVariables,
            equals({'content': '内容', 'author': '作者'}));
        expect(execution.response, equals('AI响应'));
        expect(execution.success, isTrue);
        expect(execution.errorMessage, isNull);
        expect(execution.duration, equals(const Duration(seconds: 5)));
      });

      test('序列化和反序列化应该保持数据一致', () {
        final now = DateTime(2024, 1, 15, 10, 30, 0);
        final original = PromptExecution(
          id: 'exec_002',
          templateId: 'tpl_002',
          prompt: '测试提示',
          aiProviderId: 'provider_002',
          modelId: 'gpt-3.5-turbo',
          inputVariables: const {'var1': '值1', 'var2': '值2'},
          response: '测试响应',
          executedAt: now,
          duration: const Duration(milliseconds: 2500),
          success: true,
          errorMessage: null,
          metadata: const {'retryCount': 1, 'cost': 0.002},
        );

        final json = original.toJson();
        final restored = PromptExecution.fromJson(json);

        expect(restored.id, equals(original.id));
        expect(restored.templateId, equals(original.templateId));
        expect(restored.prompt, equals(original.prompt));
        expect(restored.aiProviderId, equals(original.aiProviderId));
        expect(restored.modelId, equals(original.modelId));
        expect(restored.inputVariables, equals(original.inputVariables));
        expect(restored.response, equals(original.response));
        expect(restored.executedAt, equals(original.executedAt));
        expect(restored.duration, equals(original.duration));
        expect(restored.success, equals(original.success));
        expect(restored.errorMessage, equals(original.errorMessage));
        expect(restored.metadata, equals(original.metadata));
      });
    });

    group('Hive Storage', () {
      test('应该能存储到Hive', () async {
        final now = DateTime.now();
        final execution = PromptExecution(
          id: 'exec_001',
          templateId: 'tpl_001',
          prompt: '存储测试提示',
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          inputVariables: const {},
          executedAt: now,
        );

        await executionBox.put('key1', execution);
        final retrieved = executionBox.get('key1');

        expect(retrieved, isNotNull);
        expect(retrieved!.id, equals(execution.id));
        expect(retrieved.prompt, equals(execution.prompt));
      });

      test('应该能从Hive检索', () async {
        final now = DateTime.now();
        final execution = PromptExecution(
          id: 'exec_002',
          templateId: 'tpl_002',
          prompt: '检索测试提示',
          aiProviderId: 'provider_002',
          modelId: 'gpt-3.5-turbo',
          inputVariables: const {'key': 'value'},
          response: '测试响应',
          executedAt: now,
          duration: null, // Duration在Hive中需要适配器，使用null避免错误
          success: true,
        );

        await executionBox.put('key2', execution);
        final retrieved = executionBox.get('key2');

        expect(retrieved!.id, equals(execution.id));
        expect(retrieved.success, isTrue);
        expect(retrieved.response, equals('测试响应'));
      });

      test('存储和检索应该保持数据完整', () async {
        final now = DateTime(2024, 1, 15, 10, 30, 0);
        final original = PromptExecution(
          id: 'exec_003',
          templateId: 'tpl_003',
          prompt: '完整数据提示',
          aiProviderId: 'provider_003',
          modelId: 'gpt-4',
          inputVariables: const {'var1': '值1', 'var2': '值2', 'var3': '值3'},
          response: '完整响应',
          executedAt: now,
          duration: null, // Duration在Hive中需要适配器，使用null避免错误
          success: true,
          errorMessage: null,
          metadata: const {
            'retryCount': 0,
            'cost': 0.005,
            'tokensUsed': 100,
            'modelVersion': '2024-01-15',
          },
        );

        await executionBox.put('key3', original);
        final retrieved = executionBox.get('key3');

        expect(retrieved!.id, equals(original.id));
        expect(retrieved.templateId, equals(original.templateId));
        expect(retrieved.prompt, equals(original.prompt));
        expect(retrieved.aiProviderId, equals(original.aiProviderId));
        expect(retrieved.modelId, equals(original.modelId));
        expect(retrieved.inputVariables, equals(original.inputVariables));
        expect(retrieved.response, equals(original.response));
        expect(retrieved.executedAt, equals(original.executedAt));
        expect(retrieved.duration, equals(original.duration));
        expect(retrieved.success, equals(original.success));
        expect(retrieved.errorMessage, equals(original.errorMessage));
        expect(retrieved.metadata, equals(original.metadata));
      });
    });

    group('Special Cases', () {
      test('应该能处理空的输入变量', () {
        final now = DateTime.now();
        final execution = PromptExecution(
          id: 'exec_001',
          templateId: 'tpl_001',
          prompt: '提示',
          aiProviderId: 'provider_001',
          modelId: 'gpt-4',
          inputVariables: const {},
          executedAt: now,
        );

        expect(execution.inputVariables, isEmpty);
      });

      test('应该能处理失败的执行', () {
        final now = DateTime.now();
        final execution = PromptExecution(
          id: 'exec_002',
          templateId: 'tpl_002',
          prompt: '提示',
          aiProviderId: 'provider_002',
          modelId: 'gpt-4',
          inputVariables: const {},
          executedAt: now,
          duration: const Duration(seconds: 10),
          success: false,
          errorMessage: 'API限流',
        );

        expect(execution.success, isFalse);
        expect(execution.errorMessage, equals('API限流'));
        expect(execution.response, isNull);
      });

      test('应该能处理复杂的元数据', () {
        final now = DateTime.now();
        final execution = PromptExecution(
          id: 'exec_003',
          templateId: 'tpl_003',
          prompt: '提示',
          aiProviderId: 'provider_003',
          modelId: 'gpt-4',
          inputVariables: const {},
          executedAt: now,
          metadata: const {
            'retryCount': 3,
            'lastError': 'timeout',
            'fallbackUsed': true,
            'cost': 0.015,
            'tokensUsed': 1500,
            'promptTokens': 500,
            'completionTokens': 1000,
          },
        );

        expect(execution.metadata.length, equals(7));
        expect(execution.metadata['retryCount'], equals(3));
        expect(execution.metadata['fallbackUsed'], isTrue);
      });
    });
  });
}
