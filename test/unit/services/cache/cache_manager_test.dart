// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:value_filter/services/cache/cache_manager.dart';
import 'dart:io';

/// T082: CacheManager 单元测试
///
/// 测试覆盖率目标：>90%
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // 测试前设置
  setUpAll(() async {
    // 为测试创建临时目录
    final testDir = Directory.systemTemp.createTempSync('hive_test');
    // 初始化Hive（测试环境）
    Hive.init(testDir.path);
  });

  // 每个测试后清理
  tearDown(() async {
    // 关闭所有打开的boxes
    await Hive.close();
  });

  group('CacheManager - 基础功能', () {
    test('应该正确初始化', () {
      final cache = CacheManager();
      expect(cache.maxSize, 20 * 1024 * 1024); // 20MB
      expect(cache.currentSize, 0);
      expect(cache.hitCount, 0);
      expect(cache.missCount, 0);
      expect(cache.hitRate, 0.0);
    });

    test('应该正确存储和获取字符串', () async {
      final cache = CacheManager();

      await cache.put('key1', 'value1');
      final value = cache.get<String>('key1');

      expect(value, 'value1');
      expect(cache.hitCount, 1);
      expect(cache.missCount, 0);
    });

    test('应该正确存储和获取复杂对象', () async {
      final cache = CacheManager();

      final testMap = {'name': 'test', 'count': 42};
      await cache.put('map_key', testMap);
      final value = cache.get<Map<String, dynamic>>('map_key');

      expect(value, testMap);
      expect(value?['name'], 'test');
      expect(value?['count'], 42);
    });

    test('应该处理不存在的键', () {
      final cache = CacheManager();

      final value = cache.get<String>('nonexistent');

      expect(value, isNull);
      expect(cache.hitCount, 0);
      expect(cache.missCount, 1);
    });

    test('应该在键为空时抛出异常', () async {
      final cache = CacheManager();

      expect(() => cache.put('', 'value'), throwsArgumentError);
      expect(() => cache.get(''), throwsArgumentError);
      expect(() => cache.remove(''), throwsArgumentError);
    });
  });

  group('CacheManager - TTL过期', () {
    test('应该在TTL过期后返回null', () async {
      final cache = CacheManager();

      // 设置1毫秒TTL
      await cache.put('expire_key', 'value',
          ttl: const Duration(milliseconds: 1));

      // 等待过期
      await Future.delayed(const Duration(milliseconds: 10));

      final value = cache.get<String>('expire_key');
      expect(value, isNull);
      expect(cache.missCount, 1);
    });

    test('应该在TTL未过期时返回值', () async {
      final cache = CacheManager();

      // 设置1秒TTL
      await cache.put('valid_key', 'value', ttl: const Duration(seconds: 1));

      // 立即获取
      final value = cache.get<String>('valid_key');
      expect(value, 'value');
      expect(cache.hitCount, 1);
    });

    test('应该清理过期的缓存', () async {
      final cache = CacheManager();

      // 添加过期和未过期的条目
      await cache.put('expire1', 'value1',
          ttl: const Duration(milliseconds: 1));
      await cache.put('expire2', 'value2',
          ttl: const Duration(milliseconds: 1));
      await cache.put('valid', 'value3', ttl: const Duration(seconds: 10));

      // 等待部分过期
      await Future.delayed(const Duration(milliseconds: 10));

      final cleaned = await cache.cleanExpired();

      expect(cleaned, greaterThanOrEqualTo(2));
      expect(cache.get<String>('valid'), 'value3');
    });
  });

  group('CacheManager - LRU淘汰', () {
    test('应该手动淘汰指定数量的条目', () async {
      final cache = CacheManager();

      await cache.put('key1', 'value1');
      await cache.put('key2', 'value2');
      await cache.put('key3', 'value3');

      final evicted = await cache.evictLRU(2);

      expect(evicted, 2);
      expect(cache.get<String>('key3'), 'value3'); // 最后访问的应该保留
    });

    test('应该正确更新访问顺序', () async {
      final cache = CacheManager();

      await cache.put('key1', 'value1');
      await cache.put('key2', 'value2');
      await cache.put('key3', 'value3');

      // 访问key1，使其成为最近使用
      cache.get<String>('key1');

      await cache.evictLRU(1);

      // key2应该被淘汰（最少使用），key1和key3应该保留
      expect(cache.get<String>('key1'), 'value1');
      expect(cache.get<String>('key3'), 'value3');
    });
  });

  group('CacheManager - 批量操作', () {
    test('应该支持批量获取', () async {
      final cache = CacheManager();

      await cache.put('key1', 'value1');
      await cache.put('key2', 'value2');
      await cache.put('key3', 'value3');

      final batch = cache.getBatch(['key1', 'key2', 'nonexistent']);

      expect(batch['key1'], 'value1');
      expect(batch['key2'], 'value2');
      expect(batch['nonexistent'], isNull);
    });

    test('应该支持批量删除', () async {
      final cache = CacheManager();

      await cache.put('key1', 'value1');
      await cache.put('key2', 'value2');
      await cache.put('key3', 'value3');

      await cache.removeBatch(['key1', 'key2']);

      expect(cache.get<String>('key1'), isNull);
      expect(cache.get<String>('key2'), isNull);
      expect(cache.get<String>('key3'), 'value3');
    });

    test('应该在批量操作参数为空时抛出异常', () {
      final cache = CacheManager();

      expect(() => cache.getBatch([]), throwsArgumentError);
      expect(() => cache.removeBatch([]), throwsArgumentError);
    });
  });

  group('CacheManager - 缓存预热', () {
    test('应该支持缓存预热', () async {
      final cache = CacheManager();

      await cache.put('hot1', 'value1');
      await cache.put('hot2', 'value2');
      await cache.put('cold', 'value3');

      // 预热热键
      await cache.warmUp(['hot1', 'hot2']);

      // 预热后这些键应该在访问顺序的末尾（最近使用）
      expect(cache.exists('hot1'), true);
      expect(cache.exists('hot2'), true);
    });

    test('应该处理预热不存在的键', () async {
      final cache = CacheManager();

      await cache.put('existing', 'value');

      // 预热包含不存在键的列表不应该抛出异常
      await cache.warmUp(['existing', 'nonexistent']);

      expect(cache.exists('existing'), true);
      expect(cache.exists('nonexistent'), false);
    });
  });

  group('CacheManager - 统计信息', () {
    test('应该正确计算命中率', () async {
      final cache = CacheManager();

      await cache.put('key1', 'value1');

      // 3次命中
      cache.get<String>('key1');
      cache.get<String>('key1');
      cache.get<String>('key1');

      // 2次未命中
      cache.get<String>('nonexistent1');
      cache.get<String>('nonexistent2');

      expect(cache.hitCount, 3);
      expect(cache.missCount, 2);
      expect(cache.hitRate, 0.6); // 3/5 = 0.6
    });

    test('应该返回正确的统计信息', () async {
      final cache = CacheManager();

      await cache.put('key1', 'value1');
      await cache.put('key2', 'value2');

      cache.get<String>('key1');
      cache.get<String>('nonexistent');

      final stats = cache.getStats();

      expect(stats.hitCount, 1);
      expect(stats.missCount, 1);
      expect(stats.hitRate, 0.5);
      expect(stats.entryCount, 2);
      expect(stats.maxSize, 20 * 1024 * 1024);
    });
  });

  group('CacheManager - 边界条件', () {
    test('应该正确清空所有缓存', () async {
      final cache = CacheManager();

      await cache.put('key1', 'value1');
      await cache.put('key2', 'value2');
      await cache.put('key3', 'value3');

      await cache.clear();

      expect(cache.get<String>('key1'), isNull);
      expect(cache.get<String>('key2'), isNull);
      expect(cache.get<String>('key3'), isNull);
      expect(cache.currentSize, 0);
      expect(cache.hitCount, 0);
      expect(cache.missCount, 3);
    });

    test('应该处理重复键', () async {
      final cache = CacheManager();

      await cache.put('key', 'value1');
      await cache.put('key', 'value2'); // 覆盖

      final value = cache.get<String>('key');
      expect(value, 'value2');
    });

    test('应该正确计算不同类型的大小', () async {
      final cache = CacheManager();

      await cache.put('string', 'test');
      await cache.put('int', 42);
      await cache.put('double', 3.14);
      await cache.put('bool', true);
      await cache.put('list', [1, 2, 3]);
      await cache.put('map', {'key': 'value'});

      expect(cache.currentSize, greaterThan(0));
    });
  });

  group('CacheManager - exists检查', () {
    test('应该正确检查键是否存在', () async {
      final cache = CacheManager();

      await cache.put('existing', 'value');

      expect(cache.exists('existing'), true);
      expect(cache.exists('nonexistent'), false);
    });

    test('应该对过期键返回false', () async {
      final cache = CacheManager();

      await cache.put('expire_key', 'value',
          ttl: const Duration(milliseconds: 1));

      await Future.delayed(const Duration(milliseconds: 10));

      expect(cache.exists('expire_key'), false);
    });
  });

  group('CacheManager - remove操作', () {
    test('应该正确删除单个键', () async {
      final cache = CacheManager();

      await cache.put('key1', 'value1');
      await cache.put('key2', 'value2');

      await cache.remove('key1');

      expect(cache.get<String>('key1'), isNull);
      expect(cache.get<String>('key2'), 'value2');
    });
  });
}
