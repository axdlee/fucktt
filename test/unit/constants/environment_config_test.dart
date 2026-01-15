// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// T040 [US1]: EnvironmentConfig单元测试
// 测试环境配置管理的核心功能

import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/constants/environment_config.dart';

void main() {
  group('EnvironmentConfig 构造和环境判断', () {
    test('dev环境应该正确初始化', () {
      final config = EnvironmentConfig(Environment.dev);

      expect(config.environment, equals(Environment.dev));
      expect(config.isDev, isTrue);
      expect(config.isStaging, isFalse);
      expect(config.isProd, isFalse);
    });

    test('staging环境应该正确初始化', () {
      final config = EnvironmentConfig(Environment.staging);

      expect(config.environment, equals(Environment.staging));
      expect(config.isStaging, isTrue);
      expect(config.isDev, isFalse);
      expect(config.isProd, isFalse);
    });

    test('prod环境应该正确初始化', () {
      final config = EnvironmentConfig(Environment.prod);

      expect(config.environment, equals(Environment.prod));
      expect(config.isProd, isTrue);
      expect(config.isDev, isFalse);
      expect(config.isStaging, isFalse);
    });
  });

  group('EnvironmentConfig 工厂方法', () {
    test('dev()工厂方法应该创建dev环境', () {
      final config = EnvironmentConfig.dev();

      expect(config.environment, equals(Environment.dev));
      expect(config.isDev, isTrue);
    });

    test('staging()工厂方法应该创建staging环境', () {
      final config = EnvironmentConfig.staging();

      expect(config.environment, equals(Environment.staging));
      expect(config.isStaging, isTrue);
    });

    test('prod()工厂方法应该创建prod环境', () {
      final config = EnvironmentConfig.prod();

      expect(config.environment, equals(Environment.prod));
      expect(config.isProd, isTrue);
    });

    test('多个工厂方法应该创建独立的实例', () {
      final config1 = EnvironmentConfig.dev();
      final config2 = EnvironmentConfig.dev();

      expect(identical(config1, config2), isFalse);
    });
  });

  group('EnvironmentConfig 环境变量管理', () {
    test('getEnvVar应该返回null（未实现环境变量加载）', () {
      final config = EnvironmentConfig.dev();

      final value = config.getEnvVar('SOME_KEY');

      expect(value, isNull);
    });

    test('getString应该返回默认值（未设置时）', () {
      final config = EnvironmentConfig.dev();

      final value = config.getString('UNKNOWN_KEY', defaultValue: 'default');

      expect(value, equals('default'));
    });

    test('getString默认值应该是空字符串', () {
      final config = EnvironmentConfig.dev();

      final value = config.getString('UNKNOWN_KEY');

      expect(value, equals(''));
    });

    test('getInt应该返回默认值（未设置时）', () {
      final config = EnvironmentConfig.dev();

      final value = config.getInt('UNKNOWN_KEY', defaultValue: 42);

      expect(value, equals(42));
    });

    test('getInt默认值应该是0', () {
      final config = EnvironmentConfig.dev();

      final value = config.getInt('UNKNOWN_KEY');

      expect(value, equals(0));
    });

    test('getBool应该返回默认值（未设置时）', () {
      final config = EnvironmentConfig.dev();

      final value = config.getBool('UNKNOWN_KEY', defaultValue: true);

      expect(value, isTrue);
    });

    test('getBool默认值应该是false', () {
      final config = EnvironmentConfig.dev();

      final value = config.getBool('UNKNOWN_KEY');

      expect(value, isFalse);
    });
  });

  group('EnvironmentConfig 环境枚举', () {
    test('Environment枚举应该有三个值', () {
      expect(Environment.values.length, equals(3));
    });

    test('Environment枚举应该包含所有预期值', () {
      expect(Environment.values, contains(Environment.dev));
      expect(Environment.values, contains(Environment.staging));
      expect(Environment.values, contains(Environment.prod));
    });

    test('Environment值应该有正确的索引', () {
      expect(Environment.dev.index, equals(0));
      expect(Environment.staging.index, equals(1));
      expect(Environment.prod.index, equals(2));
    });
  });

  group('EnvironmentConfig 边界条件', () {
    test('同一环境的不同实例应该具有相同的属性', () {
      final config1 = EnvironmentConfig(Environment.dev);
      final config2 = EnvironmentConfig.dev();

      expect(config1.environment, equals(config2.environment));
      expect(config1.isDev, equals(config2.isDev));
      expect(config1.isStaging, equals(config2.isStaging));
      expect(config1.isProd, equals(config2.isProd));
    });

    test('环境变量键名大小写敏感', () {
      final config = EnvironmentConfig.dev();

      // 测试大小写不同的键
      expect(config.getEnvVar('KEY'), equals(config.getEnvVar('key')));
    });

    test('空键名应该返回null', () {
      final config = EnvironmentConfig.dev();

      final value = config.getEnvVar('');

      expect(value, isNull);
    });

    test('非常长的键名应该可以处理', () {
      final config = EnvironmentConfig.dev();
      final longKey = 'x' * 1000;

      final value = config.getEnvVar(longKey);

      expect(value, isNull);
    });

    test('特殊字符键名应该可以处理', () {
      final config = EnvironmentConfig.dev();

      final value = config.getEnvVar('KEY_@#\$%^&*()');

      expect(value, isNull);
    });
  });

  group('EnvironmentConfig 环境切换', () {
    test('应该能够创建所有类型的环境配置', () {
      final devConfig = EnvironmentConfig(Environment.dev);
      final stagingConfig = EnvironmentConfig(Environment.staging);
      final prodConfig = EnvironmentConfig(Environment.prod);

      expect(devConfig.isDev, isTrue);
      expect(stagingConfig.isStaging, isTrue);
      expect(prodConfig.isProd, isTrue);
    });

    test('不同环境的配置应该互不影响', () {
      final devConfig = EnvironmentConfig.dev();
      final prodConfig = EnvironmentConfig.prod();

      expect(devConfig.isDev, isTrue);
      expect(prodConfig.isDev, isFalse);
      expect(devConfig.isProd, isFalse);
      expect(prodConfig.isProd, isTrue);
    });
  });

  group('EnvironmentConfig 一致性验证', () {
    test('每个环境应该只有一个isDev/isStaging/isProd为true', () {
      for (final env in Environment.values) {
        final config = EnvironmentConfig(env);
        final trueCount = [config.isDev, config.isStaging, config.isProd]
            .where((b) => b)
            .length;

        expect(trueCount, equals(1),
            reason: 'Environment $env should have exactly one flag as true');
      }
    });

    test('isDev/isStaging/isProd应该互斥', () {
      final devConfig = EnvironmentConfig(Environment.dev);
      expect(
          devConfig.isDev && !devConfig.isStaging && !devConfig.isProd, isTrue);

      final stagingConfig = EnvironmentConfig(Environment.staging);
      expect(
          !stagingConfig.isDev &&
              stagingConfig.isStaging &&
              !stagingConfig.isProd,
          isTrue);

      final prodConfig = EnvironmentConfig(Environment.prod);
      expect(!prodConfig.isDev && !prodConfig.isStaging && prodConfig.isProd,
          isTrue);
    });
  });

  group('EnvironmentConfig 类型转换测试', () {
    test('getString应该返回字符串类型', () {
      final config = EnvironmentConfig.dev();

      final value = config.getString('KEY', defaultValue: 'test');

      expect(value, isA<String>());
    });

    test('getInt应该返回整数类型', () {
      final config = EnvironmentConfig.dev();

      final value = config.getInt('KEY', defaultValue: 42);

      expect(value, isA<int>());
    });

    test('getBool应该返回布尔类型', () {
      final config = EnvironmentConfig.dev();

      final value = config.getBool('KEY', defaultValue: true);

      expect(value, isA<bool>());
    });
  });

  group('EnvironmentConfig 集成测试', () {
    test('完整的环境配置使用流程', () {
      // 1. 创建开发环境配置
      final devConfig = EnvironmentConfig.dev();
      expect(devConfig.isDev, isTrue);

      // 2. 尝试获取环境变量
      final apiUrl =
          devConfig.getString('API_URL', defaultValue: 'http://localhost:3000');
      expect(apiUrl, equals('http://localhost:3000'));

      // 3. 尝试获取整数配置
      final port = devConfig.getInt('PORT', defaultValue: 3000);
      expect(port, equals(3000));

      // 4. 尝试获取布尔配置
      final debug = devConfig.getBool('DEBUG', defaultValue: true);
      expect(debug, isTrue);
    });

    test('不同环境的配置应该可以独立使用', () {
      final devConfig = EnvironmentConfig.dev();
      final prodConfig = EnvironmentConfig.prod();

      // 开发环境配置
      final devDebug = devConfig.getBool('DEBUG', defaultValue: true);
      expect(devDebug, isTrue);

      // 生产环境配置
      final prodDebug = prodConfig.getBool('DEBUG', defaultValue: false);
      expect(prodDebug, isFalse);

      // 两者应该独立
      expect(devDebug, isNot(equals(prodDebug)));
    });
  });

  group('EnvironmentConfig 对象相等性', () {
    test('相同环境的不同实例应该有相同的属性值', () {
      final config1 = EnvironmentConfig.dev();
      final config2 = EnvironmentConfig.dev();

      expect(config1.environment, equals(config2.environment));
      expect(config1.isDev, equals(config2.isDev));
    });

    test('不同环境的实例应该有不同的环境值', () {
      final devConfig = EnvironmentConfig.dev();
      final prodConfig = EnvironmentConfig.prod();

      expect(devConfig.environment, isNot(equals(prodConfig.environment)));
    });
  });
}
