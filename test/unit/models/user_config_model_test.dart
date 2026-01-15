// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// ignore_for_file: unnecessary_cast
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:value_filter/models/user_config_model.dart';
import 'package:value_filter/models/app_settings_model.dart';
import 'package:value_filter/models/filter_settings_model.dart';
import 'package:value_filter/models/privacy_settings_model.dart';
import 'package:value_filter/models/enums/user_config_enums.dart';

import '../test_helper.dart';

void main() {
  group('UserConfigModel', () {
    late Box<UserConfigModel> userConfigBox;

    setUpAll(() async {
      await TestHelper.setUpTestEnvironment();
      Hive.registerAdapter(UserConfigModelAdapter());
      Hive.registerAdapter(AppSettingsAdapter());
      Hive.registerAdapter(FilterSettingsAdapter());
      Hive.registerAdapter(PrivacySettingsAdapter());
      // Register enum adapters manually for tests
      Hive.registerAdapter(FloatingButtonPositionAdapter());
      Hive.registerAdapter(FilterLevelAdapter());
    });

    setUp(() async {
      await Hive.deleteBoxFromDisk('user_configs');
      userConfigBox = await Hive.openBox<UserConfigModel>('user_configs');
    });

    tearDown(() async {
      await userConfigBox.close();
    });

    tearDownAll(() async {
      await TestHelper.tearDownTestEnvironment();
    });

    test('应该正确初始化', () {
      final now = DateTime.now();
      final appSettings = AppSettings();
      final filterSettings = FilterSettings();
      final privacySettings = PrivacySettings();

      final userConfig = UserConfigModel(
        userId: 'user_123',
        userName: 'Test User',
        avatar: 'avatar.jpg',
        appSettings: appSettings,
        filterSettings: filterSettings,
        privacySettings: privacySettings,
        createdAt: now,
        updatedAt: now,
        version: '1.0.0',
      );

      expect(userConfig.userId, equals('user_123'));
      expect(userConfig.userName, equals('Test User'));
      expect(userConfig.avatar, equals('avatar.jpg'));
      expect(userConfig.appSettings, equals(appSettings));
      expect(userConfig.filterSettings, equals(filterSettings));
      expect(userConfig.privacySettings, equals(privacySettings));
      expect(userConfig.version, equals('1.0.0'));
    });

    test('应该支持可选的avatar', () {
      final now = DateTime.now();
      final userConfig1 = UserConfigModel(
        userId: 'user_123',
        userName: 'Test User',
        avatar: 'avatar.jpg',
        appSettings: AppSettings(),
        filterSettings: FilterSettings(),
        privacySettings: PrivacySettings(),
        createdAt: now,
        updatedAt: now,
        version: '1.0.0',
      );

      final userConfig2 = UserConfigModel(
        userId: 'user_456',
        userName: 'Test User 2',
        appSettings: AppSettings(),
        filterSettings: FilterSettings(),
        privacySettings: PrivacySettings(),
        createdAt: now,
        updatedAt: now,
        version: '1.0.0',
      );

      expect(userConfig1.avatar, equals('avatar.jpg'));
      expect(userConfig2.avatar, isNull);
    });

    test('copyWith应该正确复制所有字段', () {
      final now = DateTime.now();
      final appSettings = AppSettings(language: 'zh_CN');
      final filterSettings = FilterSettings(filterLevel: FilterLevel.strict);
      final privacySettings = PrivacySettings(enableDataCollection: true);

      final userConfig = UserConfigModel(
        userId: 'user_123',
        userName: 'Test User',
        avatar: 'avatar.jpg',
        appSettings: appSettings,
        filterSettings: filterSettings,
        privacySettings: privacySettings,
        createdAt: now,
        updatedAt: now,
        version: '1.0.0',
      );

      final newAppSettings = appSettings.copyWith(language: 'en_US');
      final copied = userConfig.copyWith(
        userName: 'Updated User',
        avatar: 'new_avatar.jpg',
        appSettings: newAppSettings,
        version: '1.1.0',
      );

      expect(copied.userId, equals('user_123')); // 未更改
      expect(copied.userName, equals('Updated User')); // 已更改
      expect(copied.avatar, equals('new_avatar.jpg')); // 已更改
      expect(copied.appSettings.language, equals('en_US')); // 已更改
      expect(copied.filterSettings, equals(filterSettings)); // 未更改
      expect(copied.version, equals('1.1.0')); // 已更改
    });

    test('应该正确序列化为JSON', () {
      final now = DateTime.parse('2024-01-01T00:00:00.000Z');
      final appSettings = AppSettings();
      final filterSettings = FilterSettings();
      final privacySettings = PrivacySettings();

      final userConfig = UserConfigModel(
        userId: 'user_123',
        userName: 'Test User',
        appSettings: appSettings,
        filterSettings: filterSettings,
        privacySettings: privacySettings,
        createdAt: now,
        updatedAt: now,
        version: '1.0.0',
      );

      final json = userConfig.toJson() as Map<String, dynamic>;

      expect(json['userId'], equals('user_123'));
      expect(json['userName'], equals('Test User'));
      expect(json['createdAt'], equals(now.toIso8601String()));
      expect(json['updatedAt'], equals(now.toIso8601String()));
      expect(json['version'], equals('1.0.0'));
    });

    test('应该正确从JSON反序列化', () {
      final now = DateTime.parse('2024-01-01T00:00:00.000Z');
      final json = <String, dynamic>{
        'userId': 'user_123',
        'userName': 'Test User',
        'avatar': 'avatar.jpg',
        'appSettings': <String, dynamic>{
          'language': 'zh_CN',
          'themeMode': 'system',
          'primaryColor': '#1890FF',
          'enableNotifications': true,
          'enableFloatingButton': true,
          'enableAutoStart': false,
          'enableHapticFeedback': true,
          'floatingButtonOpacity': 0.8,
          'floatingButtonPosition': 'bottomRight',
          'customSettings': <String, dynamic>{},
          'isFloatingWindowActive': false,
          'isContentCaptureActive': false,
        },
        'filterSettings': <String, dynamic>{
          'filterLevel': 'balanced',
          'enableAutoFilter': true,
          'enableAutoReport': false,
          'enableAutoBlock': false,
          'confidenceThreshold': 0.7,
          'enabledContentTypes': <dynamic>['article', 'comment'],
          'categoryWeights': <String, dynamic>{},
          'enableLearning': true,
          'learningFrequency': 7,
          'enablePreview': false,
          'advancedSettings': <String, dynamic>{},
        },
        'privacySettings': <String, dynamic>{
          'enableDataCollection': true,
          'enableAnalytics': false,
          'enableCrashReporting': true,
          'enableLocalStorage': true,
          'dataRetentionDays': 30,
          'enableEncryption': true,
          'sensitiveDataTypes': <dynamic>[],
          'permissions': <String, dynamic>{},
        },
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'version': '1.0.0',
      };

      final userConfig = UserConfigModel.fromJson(json);

      expect(userConfig.userId, equals('user_123'));
      expect(userConfig.userName, equals('Test User'));
      expect(userConfig.avatar, equals('avatar.jpg'));
      expect(userConfig.version, equals('1.0.0'));
    });

    test('应该正确存储到Hive', () {
      final now = DateTime.now();
      final userConfig = UserConfigModel(
        userId: 'user_123',
        userName: 'Test User',
        appSettings: AppSettings(),
        filterSettings: FilterSettings(),
        privacySettings: PrivacySettings(),
        createdAt: now,
        updatedAt: now,
        version: '1.0.0',
      );

      userConfigBox.put('key1', userConfig);
      final retrieved = userConfigBox.get('key1');

      expect(retrieved, isNotNull);
      expect(retrieved!.userId, equals(userConfig.userId));
      expect(retrieved.userName, equals(userConfig.userName));
      expect(retrieved.version, equals(userConfig.version));
    });

    test('应该支持version字段', () {
      final now = DateTime.now();
      final userConfig1 = UserConfigModel(
        userId: 'user_123',
        userName: 'Test User',
        appSettings: AppSettings(),
        filterSettings: FilterSettings(),
        privacySettings: PrivacySettings(),
        createdAt: now,
        updatedAt: now,
        version: '1.0.0',
      );

      final userConfig2 = UserConfigModel(
        userId: 'user_456',
        userName: 'Test User 2',
        appSettings: AppSettings(),
        filterSettings: FilterSettings(),
        privacySettings: PrivacySettings(),
        createdAt: now,
        updatedAt: now,
        version: '2.0.0',
      );

      expect(userConfig1.version, equals('1.0.0'));
      expect(userConfig2.version, equals('2.0.0'));
    });
  });

  group('AppSettings', () {
    test('应该正确初始化', () {
      final settings = AppSettings();

      expect(settings.language, equals('zh_CN'));
      expect(settings.themeMode, equals('system'));
      expect(settings.primaryColor, equals('#1890FF'));
      expect(settings.enableNotifications, isTrue);
      expect(settings.enableFloatingButton, isTrue);
      expect(settings.enableAutoStart, isFalse);
      expect(settings.enableHapticFeedback, isTrue);
      expect(settings.floatingButtonOpacity, equals(0.8));
      expect(settings.floatingButtonPosition,
          equals(FloatingButtonPosition.bottomRight));
      expect(settings.customSettings, equals({}));
      expect(settings.isFloatingWindowActive, isFalse);
      expect(settings.isContentCaptureActive, isFalse);
    });

    test('应该正确使用所有默认值', () {
      final settings = AppSettings();

      expect(settings.language, equals('zh_CN'));
      expect(settings.themeMode, equals('system'));
      expect(settings.primaryColor, equals('#1890FF'));
      expect(settings.enableNotifications, isTrue);
      expect(settings.enableFloatingButton, isTrue);
      expect(settings.enableAutoStart, isFalse);
      expect(settings.enableHapticFeedback, isTrue);
      expect(settings.floatingButtonOpacity, equals(0.8));
      expect(settings.isFloatingWindowActive, isFalse);
      expect(settings.isContentCaptureActive, isFalse);
    });

    test('copyWith应该正确复制所有字段', () {
      final settings = AppSettings(
        language: 'en_US',
        themeMode: 'dark',
        primaryColor: '#FF0000',
        enableNotifications: false,
        enableFloatingButton: false,
        enableAutoStart: true,
        enableHapticFeedback: false,
        floatingButtonOpacity: 0.5,
        floatingButtonPosition: FloatingButtonPosition.bottomLeft,
        customSettings: {'key': 'value'},
        isFloatingWindowActive: true,
        isContentCaptureActive: true,
      );

      final copied = settings.copyWith(
        language: 'zh_CN',
        enableFloatingButton: true,
        floatingButtonOpacity: 0.9,
      );

      expect(copied.language, equals('zh_CN')); // 已更改
      expect(copied.themeMode, equals('dark')); // 未更改
      expect(copied.primaryColor, equals('#FF0000')); // 未更改
      expect(copied.enableFloatingButton, isTrue); // 已更改
      expect(copied.floatingButtonOpacity, equals(0.9)); // 已更改
      expect(copied.enableAutoStart, isTrue); // 未更改
    });

    test('应该正确序列化为JSON', () {
      final settings = AppSettings();

      final json = settings.toJson() as Map<String, dynamic>;

      expect(json['language'], equals('zh_CN'));
      expect(json['themeMode'], equals('system'));
      expect(json['primaryColor'], equals('#1890FF'));
      expect(json['enableNotifications'], isTrue);
      expect(json['enableFloatingButton'], isTrue);
    });

    test('应该正确从JSON反序列化', () {
      final json = {
        'language': 'en_US',
        'themeMode': 'dark',
        'primaryColor': '#FF0000',
        'enableNotifications': false,
        'enableFloatingButton': false,
        'enableAutoStart': true,
        'enableHapticFeedback': false,
        'floatingButtonOpacity': 0.5,
        'floatingButtonPosition': 'bottomLeft',
        'customSettings': {},
        'isFloatingWindowActive': true,
        'isContentCaptureActive': true,
      };

      final settings = AppSettings.fromJson(json);

      expect(settings.language, equals('en_US'));
      expect(settings.themeMode, equals('dark'));
      expect(settings.primaryColor, equals('#FF0000'));
      expect(settings.enableNotifications, isFalse);
    });

    test('应该支持语言设置', () {
      final settings1 = AppSettings(language: 'zh_CN');
      final settings2 = AppSettings(language: 'en_US');
      final settings3 = AppSettings(language: 'ja_JP');

      expect(settings1.language, equals('zh_CN'));
      expect(settings2.language, equals('en_US'));
      expect(settings3.language, equals('ja_JP'));
    });

    test('应该支持主题模式', () {
      final settings1 = AppSettings(themeMode: 'light');
      final settings2 = AppSettings(themeMode: 'dark');
      final settings3 = AppSettings(themeMode: 'system');

      expect(settings1.themeMode, equals('light'));
      expect(settings2.themeMode, equals('dark'));
      expect(settings3.themeMode, equals('system'));
    });

    test('应该支持悬浮按钮位置', () {
      final settings1 =
          AppSettings(floatingButtonPosition: FloatingButtonPosition.topLeft);
      final settings2 =
          AppSettings(floatingButtonPosition: FloatingButtonPosition.topRight);
      final settings3 = AppSettings(
          floatingButtonPosition: FloatingButtonPosition.bottomLeft);
      final settings4 = AppSettings(
          floatingButtonPosition: FloatingButtonPosition.bottomRight);

      expect(settings1.floatingButtonPosition,
          equals(FloatingButtonPosition.topLeft));
      expect(settings2.floatingButtonPosition,
          equals(FloatingButtonPosition.topRight));
      expect(settings3.floatingButtonPosition,
          equals(FloatingButtonPosition.bottomLeft));
      expect(settings4.floatingButtonPosition,
          equals(FloatingButtonPosition.bottomRight));
    });

    test('应该支持悬浮按钮透明度', () {
      final settings1 = AppSettings(floatingButtonOpacity: 0.2);
      final settings2 = AppSettings(floatingButtonOpacity: 0.5);
      final settings3 = AppSettings(floatingButtonOpacity: 0.8);
      final settings4 = AppSettings(floatingButtonOpacity: 1.0);

      expect(settings1.floatingButtonOpacity, equals(0.2));
      expect(settings2.floatingButtonOpacity, equals(0.5));
      expect(settings3.floatingButtonOpacity, equals(0.8));
      expect(settings4.floatingButtonOpacity, equals(1.0));
    });

    test('应该支持自定义设置', () {
      final settings = AppSettings(
        customSettings: {
          'custom_key1': 'value1',
          'custom_key2': 42,
          'custom_key3': true,
        },
      );

      expect(settings.customSettings['custom_key1'], equals('value1'));
      expect(settings.customSettings['custom_key2'], equals(42));
      expect(settings.customSettings['custom_key3'], isTrue);
    });
  });

  group('FilterSettings', () {
    test('应该正确初始化', () {
      final settings = FilterSettings();

      expect(settings.filterLevel, equals(FilterLevel.balanced));
      expect(settings.enableAutoFilter, isTrue);
      expect(settings.enableAutoReport, isFalse);
      expect(settings.enableAutoBlock, isFalse);
      expect(settings.confidenceThreshold, equals(0.7));
      expect(settings.enabledContentTypes, equals(['article', 'comment']));
      expect(settings.categoryWeights, equals({}));
      expect(settings.enableLearning, isTrue);
      expect(settings.learningFrequency, equals(7));
      expect(settings.enablePreview, isFalse);
      expect(settings.advancedSettings, equals({}));
    });

    test('应该正确使用所有默认值', () {
      final settings = FilterSettings();

      expect(settings.filterLevel, equals(FilterLevel.balanced));
      expect(settings.enableAutoFilter, isTrue);
      expect(settings.enableAutoReport, isFalse);
      expect(settings.enableAutoBlock, isFalse);
      expect(settings.confidenceThreshold, equals(0.7));
      expect(settings.learningFrequency, equals(7));
      expect(settings.enablePreview, isFalse);
    });

    test('copyWith应该正确复制所有字段', () {
      final settings = FilterSettings(
        filterLevel: FilterLevel.strict,
        enableAutoFilter: false,
        enableAutoReport: true,
        enableAutoBlock: true,
        confidenceThreshold: 0.8,
        enabledContentTypes: ['article', 'comment', 'video'],
        categoryWeights: {'cat1': 0.5, 'cat2': 0.8},
        enableLearning: false,
        learningFrequency: 14,
        enablePreview: true,
        advancedSettings: {'advanced': 'value'},
      );

      final copied = settings.copyWith(
        filterLevel: FilterLevel.relaxed,
        enableAutoFilter: true,
        confidenceThreshold: 0.6,
      );

      expect(copied.filterLevel, equals(FilterLevel.relaxed)); // 已更改
      expect(copied.enableAutoFilter, isTrue); // 已更改
      expect(copied.enableAutoReport, isTrue); // 未更改
      expect(copied.confidenceThreshold, equals(0.6)); // 已更改
      expect(copied.learningFrequency, equals(14)); // 未更改
    });

    test('应该正确序列化为JSON', () {
      final settings = FilterSettings();

      final json = settings.toJson() as Map<String, dynamic>;

      expect(json['filterLevel'], equals('balanced'));
      expect(json['enableAutoFilter'], isTrue);
      expect(json['enableAutoReport'], isFalse);
      expect(json['enableAutoBlock'], isFalse);
      expect(json['confidenceThreshold'], equals(0.7));
    });

    test('应该正确从JSON反序列化', () {
      final json = {
        'filterLevel': 'strict',
        'enableAutoFilter': false,
        'enableAutoReport': true,
        'enableAutoBlock': true,
        'confidenceThreshold': 0.8,
        'enabledContentTypes': ['article', 'comment', 'video'],
        'categoryWeights': {},
        'enableLearning': false,
        'learningFrequency': 14,
        'enablePreview': true,
        'advancedSettings': {},
      };

      final settings = FilterSettings.fromJson(json);

      expect(settings.filterLevel, equals(FilterLevel.strict));
      expect(settings.enableAutoFilter, isFalse);
      expect(settings.enableAutoReport, isTrue);
      expect(settings.confidenceThreshold, equals(0.8));
    });

    test('应该支持过滤级别', () {
      final settings1 = FilterSettings(filterLevel: FilterLevel.relaxed);
      final settings2 = FilterSettings(filterLevel: FilterLevel.balanced);
      final settings3 = FilterSettings(filterLevel: FilterLevel.strict);

      expect(settings1.filterLevel, equals(FilterLevel.relaxed));
      expect(settings2.filterLevel, equals(FilterLevel.balanced));
      expect(settings3.filterLevel, equals(FilterLevel.strict));
    });

    test('应该支持置信度阈值', () {
      final settings1 = FilterSettings(confidenceThreshold: 0.5);
      final settings2 = FilterSettings(confidenceThreshold: 0.7);
      final settings3 = FilterSettings(confidenceThreshold: 0.9);

      expect(settings1.confidenceThreshold, equals(0.5));
      expect(settings2.confidenceThreshold, equals(0.7));
      expect(settings3.confidenceThreshold, equals(0.9));
    });

    test('应该支持内容类型列表', () {
      final settings = FilterSettings(
        enabledContentTypes: ['article', 'comment', 'video', 'image'],
      );

      expect(settings.enabledContentTypes.length, equals(4));
      expect(settings.enabledContentTypes.contains('article'), isTrue);
      expect(settings.enabledContentTypes.contains('video'), isTrue);
    });

    test('应该支持分类权重', () {
      final settings = FilterSettings(
        categoryWeights: {
          'political': 0.8,
          'social': 0.6,
          'economic': 0.4,
        },
      );

      expect(settings.categoryWeights.length, equals(3));
      expect(settings.categoryWeights['political'], equals(0.8));
      expect(settings.categoryWeights['social'], equals(0.6));
      expect(settings.categoryWeights['economic'], equals(0.4));
    });

    test('应该支持学习频率', () {
      final settings1 = FilterSettings(learningFrequency: 1);
      final settings2 = FilterSettings(learningFrequency: 7);
      final settings3 = FilterSettings(learningFrequency: 30);

      expect(settings1.learningFrequency, equals(1));
      expect(settings2.learningFrequency, equals(7));
      expect(settings3.learningFrequency, equals(30));
    });

    test('应该支持高级设置', () {
      final settings = FilterSettings(
        advancedSettings: {
          'min_matches': 3,
          'max_blocks_per_day': 100,
          'enable_smart_filter': true,
        },
      );

      expect(settings.advancedSettings['min_matches'], equals(3));
      expect(settings.advancedSettings['max_blocks_per_day'], equals(100));
      expect(settings.advancedSettings['enable_smart_filter'], isTrue);
    });
  });

  group('PrivacySettings', () {
    test('应该正确初始化', () {
      final settings = PrivacySettings();

      expect(settings.enableDataCollection, isTrue);
      expect(settings.enableAnalytics, isFalse);
      expect(settings.enableCrashReporting, isTrue);
      expect(settings.enableLocalStorage, isTrue);
      expect(settings.dataRetentionDays, equals(30));
      expect(settings.enableEncryption, isTrue);
      expect(settings.sensitiveDataTypes, equals([]));
      expect(settings.permissions, equals({}));
    });

    test('应该正确使用所有默认值', () {
      final settings = PrivacySettings();

      expect(settings.enableDataCollection, isTrue);
      expect(settings.enableAnalytics, isFalse);
      expect(settings.enableCrashReporting, isTrue);
      expect(settings.enableLocalStorage, isTrue);
      expect(settings.dataRetentionDays, equals(30));
      expect(settings.enableEncryption, isTrue);
    });

    test('copyWith应该正确复制所有字段', () {
      final settings = PrivacySettings(
        enableDataCollection: false,
        enableAnalytics: true,
        enableCrashReporting: false,
        enableLocalStorage: false,
        dataRetentionDays: 90,
        enableEncryption: false,
        sensitiveDataTypes: ['phone', 'email', 'address'],
        permissions: {
          'camera': true,
          'microphone': false,
        },
      );

      final copied = settings.copyWith(
        enableDataCollection: true,
        dataRetentionDays: 60,
      );

      expect(copied.enableDataCollection, isTrue); // 已更改
      expect(copied.enableAnalytics, isTrue); // 未更改
      expect(copied.enableCrashReporting, isFalse); // 未更改
      expect(copied.dataRetentionDays, equals(60)); // 已更改
      expect(copied.enableEncryption, isFalse); // 未更改
    });

    test('应该正确序列化为JSON', () {
      final settings = PrivacySettings();

      final json = settings.toJson() as Map<String, dynamic>;

      expect(json['enableDataCollection'], isTrue);
      expect(json['enableAnalytics'], isFalse);
      expect(json['enableCrashReporting'], isTrue);
      expect(json['enableLocalStorage'], isTrue);
      expect(json['dataRetentionDays'], equals(30));
      expect(json['enableEncryption'], isTrue);
    });

    test('应该正确从JSON反序列化', () {
      final json = {
        'enableDataCollection': false,
        'enableAnalytics': true,
        'enableCrashReporting': false,
        'enableLocalStorage': false,
        'dataRetentionDays': 90,
        'enableEncryption': false,
        'sensitiveDataTypes': ['phone', 'email'],
        'permissions': {},
      };

      final settings = PrivacySettings.fromJson(json);

      expect(settings.enableDataCollection, isFalse);
      expect(settings.enableAnalytics, isTrue);
      expect(settings.enableCrashReporting, isFalse);
      expect(settings.dataRetentionDays, equals(90));
    });

    test('应该支持数据保留天数', () {
      final settings1 = PrivacySettings(dataRetentionDays: 7);
      final settings2 = PrivacySettings(dataRetentionDays: 30);
      final settings3 = PrivacySettings(dataRetentionDays: 90);

      expect(settings1.dataRetentionDays, equals(7));
      expect(settings2.dataRetentionDays, equals(30));
      expect(settings3.dataRetentionDays, equals(90));
    });

    test('应该支持敏感数据类型', () {
      final settings = PrivacySettings(
        sensitiveDataTypes: ['phone', 'email', 'address', 'id_card'],
      );

      expect(settings.sensitiveDataTypes.length, equals(4));
      expect(settings.sensitiveDataTypes.contains('phone'), isTrue);
      expect(settings.sensitiveDataTypes.contains('email'), isTrue);
      expect(settings.sensitiveDataTypes.contains('id_card'), isTrue);
    });

    test('应该支持权限设置', () {
      final settings = PrivacySettings(
        permissions: {
          'camera': true,
          'microphone': false,
          'location': true,
          'contacts': false,
        },
      );

      expect(settings.permissions.length, equals(4));
      expect(settings.permissions['camera'], isTrue);
      expect(settings.permissions['microphone'], isFalse);
      expect(settings.permissions['location'], isTrue);
    });

    test('应该支持加密开关', () {
      final settings1 = PrivacySettings(enableEncryption: true);
      final settings2 = PrivacySettings(enableEncryption: false);

      expect(settings1.enableEncryption, isTrue);
      expect(settings2.enableEncryption, isFalse);
    });
  });
}
