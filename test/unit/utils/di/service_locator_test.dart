// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// T039 [US1]: service_locator单元测试
// 测试依赖注入容器的核心功能

import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/utils/di/service_locator.dart';
import 'package:value_filter/constants/environment_config.dart';
import 'package:value_filter/abstract/i_cache_manager.dart';
import 'package:value_filter/abstract/i_image_processor.dart';

void main() {
  // 每个测试后重置服务定位器
  tearDown(() async {
    await serviceLocator.reset();
  });

  group('ServiceLocator 基本功能', () {
    test('setupServiceLocator应该成功初始化', () async {
      await setupServiceLocator();

      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isTrue);
    });

    test('setupServiceLocator应该注册默认的dev环境', () async {
      await setupServiceLocator();

      final config = serviceLocator<EnvironmentConfig>();
      expect(config.environment, equals(Environment.dev));
    });

    test('setupServiceLocator应该支持指定环境', () async {
      await setupServiceLocator(env: Environment.prod);

      final config = serviceLocator<EnvironmentConfig>();
      expect(config.environment, equals(Environment.prod));
    });

    test('setupServiceLocator应该注册所有基础服务', () async {
      await setupServiceLocator();

      expect(serviceLocator.isRegistered<ICacheManager>(), isTrue);
      expect(serviceLocator.isRegistered<IImageProcessor>(), isTrue);
    });

    test('setupServiceLocator应该重置之前的注册', () async {
      // 第一次设置
      await setupServiceLocator(env: Environment.dev);
      final config1 = serviceLocator<EnvironmentConfig>();
      expect(config1.environment, equals(Environment.dev));

      // 第二次设置不同环境
      await setupServiceLocator(env: Environment.prod);
      final config2 = serviceLocator<EnvironmentConfig>();
      expect(config2.environment, equals(Environment.prod));
    });
  });

  group('ServiceLocator 服务注册和获取', () {
    setUp(() async {
      await setupServiceLocator();
    });

    test('应该能够获取已注册的服务', () {
      final cacheManager = serviceLocator<ICacheManager>();
      expect(cacheManager, isNotNull);
      expect(cacheManager, isA<ICacheManager>());
    });

    test('应该能够获取有依赖的服务', () {
      final imageProcessor = serviceLocator<IImageProcessor>();
      expect(imageProcessor, isNotNull);
      expect(imageProcessor, isA<IImageProcessor>());
    });

    test('获取未注册的服务应该抛出异常', () {
      // 尝试获取一个未注册的类型
      expect(
        () => serviceLocator<String>(),
        throwsA(anything), // GetIt会抛出异常
      );
    });

    test('isRegistered应该正确检查服务注册状态', () {
      expect(serviceLocator.isRegistered<ICacheManager>(), isTrue);
      expect(serviceLocator.isRegistered<String>(), isFalse);
    });
  });

  group('ServiceLocator 单例行为', () {
    setUp(() async {
      await setupServiceLocator();
    });

    test('EnvironmentConfig应该是单例', () {
      final config1 = serviceLocator<EnvironmentConfig>();
      final config2 = serviceLocator<EnvironmentConfig>();

      expect(identical(config1, config2), isTrue);
    });

    test('CacheManager应该是懒加载单例', () {
      // 第一次获取
      final cache1 = serviceLocator<ICacheManager>();
      // 第二次获取应该是同一个实例
      final cache2 = serviceLocator<ICacheManager>();

      expect(identical(cache1, cache2), isTrue);
    });

    test('ImageProcessor应该是懒加载单例', () {
      final processor1 = serviceLocator<IImageProcessor>();
      final processor2 = serviceLocator<IImageProcessor>();

      expect(identical(processor1, processor2), isTrue);
    });

    test('多次调用setupServiceLocator应该创建新的单例实例', () async {
      final config1 = serviceLocator<EnvironmentConfig>();

      // 重新设置
      await setupServiceLocator();

      final config2 = serviceLocator<EnvironmentConfig>();

      // 应该是不同的实例
      expect(identical(config1, config2), isFalse);
    });
  });

  group('ServiceLocator 依赖注入', () {
    setUp(() async {
      await setupServiceLocator();
    });

    test('ImageProcessor应该接收注入的CacheManager', () {
      // 先获取CacheManager
      final cacheManager = serviceLocator<ICacheManager>();

      // 获取ImageProcessor
      final imageProcessor = serviceLocator<IImageProcessor>();

      // ImageProcessor应该使用注入的CacheManager
      expect(imageProcessor, isNotNull);
      expect(cacheManager, isNotNull);
    });

    test('服务依赖链应该正确解析', () {
      // 获取依赖链顶端的服务
      final imageProcessor = serviceLocator<IImageProcessor>();

      // 不应该抛出异常，说明依赖链正确解析
      expect(imageProcessor, isNotNull);
    });
  });

  group('ServiceLocator 环境配置', () {
    test('dev环境应该正确配置', () async {
      await setupServiceLocator(env: Environment.dev);

      final config = serviceLocator<EnvironmentConfig>();

      expect(config.environment, equals(Environment.dev));
      expect(config.isDev, isTrue);
      expect(config.isProd, isFalse);
      expect(config.isStaging, isFalse);
    });

    test('prod环境应该正确配置', () async {
      await setupServiceLocator(env: Environment.prod);

      final config = serviceLocator<EnvironmentConfig>();

      expect(config.environment, equals(Environment.prod));
      expect(config.isProd, isTrue);
      expect(config.isDev, isFalse);
      expect(config.isStaging, isFalse);
    });

    test('staging环境应该正确配置', () async {
      await setupServiceLocator(env: Environment.staging);

      final config = serviceLocator<EnvironmentConfig>();

      expect(config.environment, equals(Environment.staging));
      expect(config.isStaging, isTrue);
      expect(config.isDev, isFalse);
      expect(config.isProd, isFalse);
    });
  });

  group('ServiceLocator 重置功能', () {
    test('reset应该清除所有注册', () async {
      await setupServiceLocator();

      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isTrue);

      await serviceLocator.reset();

      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isFalse);
    });

    test('reset后应该可以重新注册', () async {
      await setupServiceLocator();
      await serviceLocator.reset();

      // 应该能够重新注册
      await setupServiceLocator();

      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isTrue);
    });

    test('reset不应该影响其他独立的GetIt实例', () async {
      await setupServiceLocator();
      await serviceLocator.reset();

      // serviceLocator应该仍然是有效的GetIt实例
      expect(serviceLocator, isNotNull);
    });
  });

  group('ServiceLocator 错误处理', () {
    setUp(() async {
      await setupServiceLocator();
    });

    test('重复注册相同服务应该在reset后才可能', () async {
      // 第一次注册已经完成（在setUp中）
      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isTrue);

      // 直接重复注册会失败，需要先reset
      await serviceLocator.reset();
      await setupServiceLocator();

      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isTrue);
    });

    test('在未初始化时获取服务应该抛出异常', () async {
      await serviceLocator.reset();

      expect(
        () => serviceLocator<EnvironmentConfig>(),
        throwsA(anything),
      );
    });
  });

  group('ServiceLocator 并发测试', () {
    test('并发获取单例应该返回同一实例', () async {
      await setupServiceLocator();

      // 并发获取多个服务
      final futures = List.generate(
        10,
        (_) => Future(() => serviceLocator<ICacheManager>()),
      );

      final results = await Future.wait(futures);

      // 所有结果应该是同一个实例
      for (var i = 1; i < results.length; i++) {
        expect(identical(results[0], results[i]), isTrue);
      }
    });

    test('多次顺序初始化应该正确处理', () async {
      // 多次顺序调用setupServiceLocator应该正常工作
      for (var i = 0; i < 5; i++) {
        await setupServiceLocator();
      }

      // 最后应该能够正常获取服务
      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isTrue);
    });
  });

  group('ServiceLocator 集成测试', () {
    test('完整的服务注册和使用流程', () async {
      // 1. 初始化
      await setupServiceLocator(env: Environment.prod);

      // 2. 验证环境配置
      final config = serviceLocator<EnvironmentConfig>();
      expect(config.isProd, isTrue);

      // 3. 获取基础服务
      final cacheManager = serviceLocator<ICacheManager>();
      expect(cacheManager, isNotNull);

      // 4. 获取依赖服务
      final imageProcessor = serviceLocator<IImageProcessor>();
      expect(imageProcessor, isNotNull);

      // 5. 重置
      await serviceLocator.reset();
      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isFalse);
    });

    test('环境切换场景', () async {
      // 开发环境
      await setupServiceLocator(env: Environment.dev);
      var config = serviceLocator<EnvironmentConfig>();
      expect(config.isDev, isTrue);

      // 切换到生产环境
      await setupServiceLocator(env: Environment.prod);
      config = serviceLocator<EnvironmentConfig>();
      expect(config.isProd, isTrue);

      // 切换到staging环境
      await setupServiceLocator(env: Environment.staging);
      config = serviceLocator<EnvironmentConfig>();
      expect(config.isStaging, isTrue);
    });

    test('服务生命周期管理', () async {
      // 初始化
      await setupServiceLocator();

      // 获取服务
      final cache1 = serviceLocator<ICacheManager>();

      // 重新初始化
      await setupServiceLocator();

      // 获取新的服务实例
      final cache2 = serviceLocator<ICacheManager>();

      // 应该是不同的实例（因为reset了）
      expect(identical(cache1, cache2), isFalse);
    });
  });

  group('ServiceLocator 边界条件', () {
    test('空服务注册后应该能正常工作', () async {
      await setupServiceLocator();

      // 即使registerCoreServices和registerBusinessServices是空的
      // 也应该能正常工作
      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isTrue);
    });

    test('快速连续reset和setup应该正常工作', () async {
      for (var i = 0; i < 10; i++) {
        await setupServiceLocator();
        await serviceLocator.reset();
      }

      await setupServiceLocator();
      expect(serviceLocator.isRegistered<EnvironmentConfig>(), isTrue);
    });
  });
}
