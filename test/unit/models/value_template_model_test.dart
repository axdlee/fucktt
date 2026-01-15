// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:value_filter/models/value_template_model.dart';

import '../test_helper.dart';

void main() {
  group('ValueTemplateModel', () {
    late Box<ValueTemplateModel> valueTemplateBox;

    setUpAll(() async {
      await TestHelper.setUpTestEnvironment();
      Hive.registerAdapter(ValueTemplateModelAdapter());
      Hive.registerAdapter(UserValuesProfileAdapter());
      Hive.registerAdapter(ValueCategoryAdapter());
    });

    setUp(() async {
      await Hive.deleteBoxFromDisk('value_templates');
      valueTemplateBox =
          await Hive.openBox<ValueTemplateModel>('value_templates');
    });

    tearDown(() async {
      await valueTemplateBox.close();
    });

    tearDownAll(() async {
      await TestHelper.tearDownTestEnvironment();
    });

    test('应该正确初始化', () {
      final now = DateTime.now();
      final template = ValueTemplateModel(
        id: 'test_id',
        name: '政治立场',
        category: 'political',
        description: '政治立场相关价值观',
        createdAt: now,
        updatedAt: now,
      );

      expect(template.id, equals('test_id'));
      expect(template.name, equals('政治立场'));
      expect(template.category, equals('political'));
      expect(template.description, equals('政治立场相关价值观'));
      expect(template.keywords, equals([]));
      expect(template.negativeKeywords, equals([]));
      expect(template.weight, equals(0.5));
      expect(template.enabled, isTrue);
      expect(template.isCustom, isFalse);
      expect(template.priority, equals(0));
      expect(template.customConfig, equals({}));
    });

    test('应该正确使用默认值', () {
      final now = DateTime.now();
      final template = ValueTemplateModel(
        id: 'test_id',
        name: '社会价值',
        category: 'social',
        description: '社会价值相关',
        createdAt: now,
        updatedAt: now,
      );

      expect(template.weight, equals(0.5));
      expect(template.enabled, isTrue);
      expect(template.isCustom, isFalse);
      expect(template.keywords, isEmpty);
      expect(template.negativeKeywords, isEmpty);
      expect(template.priority, equals(0));
      expect(template.customConfig, isEmpty);
    });

    test('copyWith应该正确复制所有字段', () {
      final now = DateTime.now();
      final template = ValueTemplateModel(
        id: 'test_id',
        name: '政治立场',
        category: 'political',
        description: '政治立场相关价值观',
        keywords: ['民主', '自由', '平等'],
        negativeKeywords: ['专制', '独裁'],
        weight: 0.8,
        enabled: true,
        isCustom: false,
        createdAt: now,
        updatedAt: now,
        priority: 5,
        customConfig: {'custom': 'value'},
      );

      final copied = template.copyWith(
        name: '经济观念',
        enabled: false,
        weight: 0.6,
      );

      expect(copied.id, equals('test_id')); // 未更改
      expect(copied.name, equals('经济观念')); // 已更改
      expect(copied.category, equals('political')); // 未更改
      expect(copied.enabled, isFalse); // 已更改
      expect(copied.weight, equals(0.6)); // 已更改
      expect(copied.priority, equals(5)); // 未更改
    });

    test('基于id的相等性测试', () {
      final now = DateTime.now();
      final template1 = ValueTemplateModel(
        id: 'same_id',
        name: 'Template1',
        category: 'cat1',
        description: 'Description 1',
        keywords: ['key1'],
        createdAt: now,
        updatedAt: now,
      );

      final template2 = ValueTemplateModel(
        id: 'same_id',
        name: 'Template2',
        category: 'cat2',
        description: 'Description 2',
        keywords: ['key2'],
        createdAt: now,
        updatedAt: now,
      );

      expect(template1, equals(template2));
      expect(template1.hashCode, equals(template2.hashCode));
    });

    test('不同id的template应该不相等', () {
      final now = DateTime.now();
      final template1 = ValueTemplateModel(
        id: 'id1',
        name: 'Same Name',
        category: 'same_cat',
        description: 'Same Description',
        createdAt: now,
        updatedAt: now,
      );

      final template2 = ValueTemplateModel(
        id: 'id2',
        name: 'Same Name',
        category: 'same_cat',
        description: 'Same Description',
        createdAt: now,
        updatedAt: now,
      );

      expect(template1, isNot(equals(template2)));
    });

    test('应该正确序列化为JSON', () {
      final now = DateTime.parse('2024-01-01T00:00:00.000Z');
      final template = ValueTemplateModel(
        id: 'test_id',
        name: '政治立场',
        category: 'political',
        description: '政治立场相关价值观',
        createdAt: now,
        updatedAt: now,
      );

      final json = template.toJson();

      expect(json['id'], equals('test_id'));
      expect(json['name'], equals('政治立场'));
      expect(json['category'], equals('political'));
      expect(json['description'], equals('政治立场相关价值观'));
      expect(json['createdAt'], equals(now.toIso8601String()));
      expect(json['updatedAt'], equals(now.toIso8601String()));
    });

    test('应该正确从JSON反序列化', () {
      final now = DateTime.parse('2024-01-01T00:00:00.000Z');
      final json = {
        'id': 'test_id',
        'name': '政治立场',
        'category': 'political',
        'description': '政治立场相关价值观',
        'keywords': [],
        'negativeKeywords': [],
        'weight': 0.5,
        'enabled': true,
        'isCustom': false,
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'priority': 0,
        'customConfig': {},
      };

      final template = ValueTemplateModel.fromJson(json);

      expect(template.id, equals('test_id'));
      expect(template.name, equals('政治立场'));
      expect(template.category, equals('political'));
      expect(template.weight, equals(0.5));
    });

    test('应该正确存储到Hive', () {
      final now = DateTime.now();
      final template = ValueTemplateModel(
        id: 'test_id',
        name: '政治立场',
        category: 'political',
        description: '政治立场相关价值观',
        createdAt: now,
        updatedAt: now,
      );

      valueTemplateBox.put('key1', template);
      final retrieved = valueTemplateBox.get('key1');

      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals(template.id));
      expect(retrieved.name, equals(template.name));
      expect(retrieved.category, equals(template.category));
    });

    test('应该支持keywords', () {
      final now = DateTime.now();
      final template = ValueTemplateModel(
        id: 'test_id',
        name: '政治立场',
        category: 'political',
        description: '政治立场相关价值观',
        keywords: ['民主', '自由', '平等', '人权'],
        createdAt: now,
        updatedAt: now,
      );

      expect(template.keywords.length, equals(4));
      expect(template.keywords[0], equals('民主'));
      expect(template.keywords.contains('平等'), isTrue);
    });

    test('应该支持negativeKeywords', () {
      final now = DateTime.now();
      final template = ValueTemplateModel(
        id: 'test_id',
        name: '政治立场',
        category: 'political',
        description: '政治立场相关价值观',
        negativeKeywords: ['专制', '独裁', '暴力'],
        createdAt: now,
        updatedAt: now,
      );

      expect(template.negativeKeywords.length, equals(3));
      expect(template.negativeKeywords[0], equals('专制'));
      expect(template.negativeKeywords.contains('暴力'), isTrue);
    });

    test('应该支持weight字段', () {
      final now = DateTime.now();
      final template = ValueTemplateModel(
        id: 'test_id',
        name: '政治立场',
        category: 'political',
        description: '政治立场相关价值观',
        weight: 0.8,
        createdAt: now,
        updatedAt: now,
      );

      expect(template.weight, equals(0.8));
    });

    test('weight应该在合理范围内', () {
      final now = DateTime.now();
      final template1 = ValueTemplateModel(
        id: 'id1',
        name: 'Template1',
        category: 'cat1',
        description: 'Description 1',
        weight: 0.0,
        createdAt: now,
        updatedAt: now,
      );

      final template2 = ValueTemplateModel(
        id: 'id2',
        name: 'Template2',
        category: 'cat2',
        description: 'Description 2',
        weight: 1.0,
        createdAt: now,
        updatedAt: now,
      );

      final template3 = ValueTemplateModel(
        id: 'id3',
        name: 'Template3',
        category: 'cat3',
        description: 'Description 3',
        weight: 0.5,
        createdAt: now,
        updatedAt: now,
      );

      expect(template1.weight, equals(0.0));
      expect(template2.weight, equals(1.0));
      expect(template3.weight, equals(0.5));
      expect(template3.weight, greaterThan(template1.weight));
      expect(template3.weight, lessThan(template2.weight));
    });

    test('应该支持enabled字段', () {
      final now = DateTime.now();
      final template1 = ValueTemplateModel(
        id: 'id1',
        name: 'Template1',
        category: 'cat1',
        description: 'Description 1',
        enabled: true,
        createdAt: now,
        updatedAt: now,
      );

      final template2 = ValueTemplateModel(
        id: 'id2',
        name: 'Template2',
        category: 'cat2',
        description: 'Description 2',
        enabled: false,
        createdAt: now,
        updatedAt: now,
      );

      expect(template1.enabled, isTrue);
      expect(template2.enabled, isFalse);
    });

    test('应该支持isCustom字段', () {
      final now = DateTime.now();
      final preset = ValueTemplateModel(
        id: 'id1',
        name: 'Preset',
        category: 'cat1',
        description: 'Preset template',
        isCustom: false,
        createdAt: now,
        updatedAt: now,
      );

      final custom = ValueTemplateModel(
        id: 'id2',
        name: 'Custom',
        category: 'cat2',
        description: 'Custom template',
        isCustom: true,
        createdAt: now,
        updatedAt: now,
      );

      expect(preset.isCustom, isFalse);
      expect(custom.isCustom, isTrue);
    });

    test('应该支持priority字段', () {
      final now = DateTime.now();
      final template1 = ValueTemplateModel(
        id: 'id1',
        name: 'Template1',
        category: 'cat1',
        description: 'Description 1',
        priority: 0,
        createdAt: now,
        updatedAt: now,
      );

      final template2 = ValueTemplateModel(
        id: 'id2',
        name: 'Template2',
        category: 'cat2',
        description: 'Description 2',
        priority: 10,
        createdAt: now,
        updatedAt: now,
      );

      expect(template1.priority, equals(0));
      expect(template2.priority, equals(10));
    });

    test('应该支持customConfig', () {
      final now = DateTime.now();
      final template = ValueTemplateModel(
        id: 'test_id',
        name: '政治立场',
        category: 'political',
        description: '政治立场相关价值观',
        customConfig: {
          'auto_apply': true,
          'min_confidence': 0.8,
          'tags': ['important'],
        },
        createdAt: now,
        updatedAt: now,
      );

      expect(template.customConfig['auto_apply'], isTrue);
      expect(template.customConfig['min_confidence'], equals(0.8));
      expect(template.customConfig['tags'], equals(['important']));
    });
  });

  group('UserValuesProfile', () {
    test('应该正确初始化', () {
      final now = DateTime.now();
      final profile = UserValuesProfile(
        userId: 'user_123',
        createdAt: now,
        updatedAt: now,
      );

      expect(profile.userId, equals('user_123'));
      expect(profile.templateWeights, equals({}));
      expect(profile.blacklist, equals([]));
      expect(profile.whitelist, equals([]));
      expect(profile.customCategories, equals({}));
      expect(profile.preferences, equals({}));
    });

    test('应该正确使用默认值', () {
      final now = DateTime.now();
      final profile = UserValuesProfile(
        userId: 'user_123',
        createdAt: now,
        updatedAt: now,
      );

      expect(profile.templateWeights, isEmpty);
      expect(profile.blacklist, isEmpty);
      expect(profile.whitelist, isEmpty);
      expect(profile.customCategories, isEmpty);
      expect(profile.preferences, isEmpty);
    });

    test('应该支持templateWeights', () {
      final now = DateTime.now();
      final profile = UserValuesProfile(
        userId: 'user_123',
        templateWeights: {
          'template_1': 0.8,
          'template_2': 0.6,
          'template_3': 0.4,
        },
        createdAt: now,
        updatedAt: now,
      );

      expect(profile.templateWeights.length, equals(3));
      expect(profile.templateWeights['template_1'], equals(0.8));
      expect(profile.templateWeights['template_2'], equals(0.6));
      expect(profile.templateWeights['template_3'], equals(0.4));
    });

    test('应该支持blacklist和whitelist', () {
      final now = DateTime.now();
      final profile = UserValuesProfile(
        userId: 'user_123',
        blacklist: ['bad_keyword1', 'bad_keyword2'],
        whitelist: ['good_keyword1', 'good_keyword2', 'good_keyword3'],
        createdAt: now,
        updatedAt: now,
      );

      expect(profile.blacklist.length, equals(2));
      expect(profile.whitelist.length, equals(3));
      expect(profile.blacklist.contains('bad_keyword1'), isTrue);
      expect(profile.whitelist.contains('good_keyword1'), isTrue);
    });

    test('应该支持customCategories', () {
      final now = DateTime.now();
      final category = ValueCategory(
        id: 'custom_1',
        name: '自定义分类',
        description: '这是自定义分类',
        color: '#FF0000',
        icon: '⭐',
      );

      final profile = UserValuesProfile(
        userId: 'user_123',
        customCategories: {
          'custom_1': category,
        },
        createdAt: now,
        updatedAt: now,
      );

      expect(profile.customCategories.length, equals(1));
      expect(profile.customCategories['custom_1']?.name, equals('自定义分类'));
    });

    test('应该支持preferences', () {
      final now = DateTime.now();
      final profile = UserValuesProfile(
        userId: 'user_123',
        preferences: {
          'auto_filter': true,
          'min_confidence': 0.7,
          'language': 'zh_CN',
        },
        createdAt: now,
        updatedAt: now,
      );

      expect(profile.preferences.length, equals(3));
      expect(profile.preferences['auto_filter'], isTrue);
      expect(profile.preferences['min_confidence'], equals(0.7));
      expect(profile.preferences['language'], equals('zh_CN'));
    });

    test('copyWith应该正确复制所有字段', () {
      final now = DateTime.now();
      final profile = UserValuesProfile(
        userId: 'user_123',
        templateWeights: {'t1': 0.8},
        blacklist: ['bad'],
        whitelist: ['good'],
        customCategories: {},
        createdAt: now,
        updatedAt: now,
        preferences: {'pref': 'value'},
      );

      final copied = profile.copyWith(
        whitelist: ['new_good'],
        preferences: {'new_pref': 'new_value'},
      );

      expect(copied.userId, equals('user_123')); // 未更改
      expect(copied.whitelist, equals(['new_good'])); // 已更改
      expect(copied.preferences, equals({'new_pref': 'new_value'})); // 已更改
    });

    test('应该正确序列化为JSON', () {
      final now = DateTime.parse('2024-01-01T00:00:00.000Z');
      final profile = UserValuesProfile(
        userId: 'user_123',
        createdAt: now,
        updatedAt: now,
      );

      final json = profile.toJson();

      expect(json['userId'], equals('user_123'));
      expect(json['templateWeights'], equals({}));
      expect(json['blacklist'], equals([]));
      expect(json['createdAt'], equals(now.toIso8601String()));
      expect(json['updatedAt'], equals(now.toIso8601String()));
    });

    test('应该正确从JSON反序列化', () {
      final now = DateTime.parse('2024-01-01T00:00:00.000Z');
      final json = {
        'userId': 'user_123',
        'templateWeights': {},
        'blacklist': [],
        'whitelist': [],
        'customCategories': {},
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'preferences': {},
      };

      final profile = UserValuesProfile.fromJson(json);

      expect(profile.userId, equals('user_123'));
    });
  });

  group('ValueCategory', () {
    test('应该正确初始化', () {
      final category = ValueCategory(
        id: 'cat_1',
        name: '政治分类',
        description: '政治相关的价值观分类',
      );

      expect(category.id, equals('cat_1'));
      expect(category.name, equals('政治分类'));
      expect(category.description, equals('政治相关的价值观分类'));
      expect(category.color, equals('#1890FF'));
      expect(category.icon, equals('🏷️'));
      expect(category.sortOrder, equals(0));
    });

    test('应该正确使用默认值', () {
      final category = ValueCategory(
        id: 'cat_1',
        name: '政治分类',
        description: '政治相关的价值观分类',
      );

      expect(category.color, equals('#1890FF'));
      expect(category.icon, equals('🏷️'));
      expect(category.sortOrder, equals(0));
    });

    test('应该支持自定义颜色', () {
      final category1 = ValueCategory(
        id: 'cat_1',
        name: '红色分类',
        description: '红色相关',
        color: '#FF0000',
      );

      final category2 = ValueCategory(
        id: 'cat_2',
        name: '绿色分类',
        description: '绿色相关',
        color: '#00FF00',
      );

      expect(category1.color, equals('#FF0000'));
      expect(category2.color, equals('#00FF00'));
    });

    test('应该支持自定义图标', () {
      final category = ValueCategory(
        id: 'cat_1',
        name: '政治分类',
        description: '政治相关的价值观分类',
        icon: '🏛️',
      );

      expect(category.icon, equals('🏛️'));
    });

    test('应该支持sortOrder', () {
      final category1 = ValueCategory(
        id: 'cat_1',
        name: '分类1',
        description: '描述1',
        sortOrder: 1,
      );

      final category2 = ValueCategory(
        id: 'cat_2',
        name: '分类2',
        description: '描述2',
        sortOrder: 2,
      );

      expect(category1.sortOrder, equals(1));
      expect(category2.sortOrder, equals(2));
    });

    test('copyWith应该正确复制所有字段', () {
      final category = ValueCategory(
        id: 'cat_1',
        name: '政治分类',
        description: '政治相关的价值观分类',
        color: '#FF0000',
        icon: '🏛️',
        sortOrder: 5,
      );

      final copied = category.copyWith(
        name: '经济分类',
        color: '#00FF00',
      );

      expect(copied.id, equals('cat_1')); // 未更改
      expect(copied.name, equals('经济分类')); // 已更改
      expect(copied.description, equals('政治相关的价值观分类')); // 未更改
      expect(copied.color, equals('#00FF00')); // 已更改
      expect(copied.icon, equals('🏛️')); // 未更改
      expect(copied.sortOrder, equals(5)); // 未更改
    });

    test('应该正确序列化为JSON', () {
      final category = ValueCategory(
        id: 'cat_1',
        name: '政治分类',
        description: '政治相关的价值观分类',
      );

      final json = category.toJson();

      expect(json['id'], equals('cat_1'));
      expect(json['name'], equals('政治分类'));
      expect(json['description'], equals('政治相关的价值观分类'));
      expect(json['color'], equals('#1890FF'));
      expect(json['icon'], equals('🏷️'));
      expect(json['sortOrder'], equals(0));
    });

    test('应该正确从JSON反序列化', () {
      final json = {
        'id': 'cat_1',
        'name': '政治分类',
        'description': '政治相关的价值观分类',
        'color': '#FF0000',
        'icon': '🏛️',
        'sortOrder': 5,
      };

      final category = ValueCategory.fromJson(json);

      expect(category.id, equals('cat_1'));
      expect(category.name, equals('政治分类'));
      expect(category.color, equals('#FF0000'));
      expect(category.icon, equals('🏛️'));
      expect(category.sortOrder, equals(5));
    });
  });
}
