// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// T110 [US3]: MockCacheManager
// 用途：为测试提供可控的CacheManager模拟对象

import '../../lib/abstract/i_cache_manager.dart';

/// MockCacheManager - 用于测试的缓存管理模拟
class MockCacheManager implements ICacheManager {
  final Map<String, _CacheEntry> _cache = {};
  final int _maxSize;
  int _hitCount = 0;
  int _missCount = 0;
  int _evictedCount = 0;

  // 可配置的行为
  bool shouldThrowOnPut = false;
  bool shouldThrowOnGet = false;
  bool shouldThrowOnRemove = false;
  Exception? putException;
  Exception? getException;
  Exception? removeException;

  MockCacheManager({int maxSize = 50 * 1024 * 1024}) : _maxSize = maxSize;

  @override
  int get maxSize => _maxSize;

  @override
  int get currentSize {
    return _cache.values
        .fold(0, (sum, entry) => sum + _estimateSize(entry.value));
  }

  @override
  int get hitCount => _hitCount;

  @override
  int get missCount => _missCount;

  @override
  double get hitRate {
    final total = _hitCount + _missCount;
    return total > 0 ? _hitCount / total : 0.0;
  }

  @override
  Future<void> put<T>(String key, T value, {Duration? ttl}) async {
    if (key.isEmpty) {
      throw ArgumentError('Key cannot be empty');
    }

    if (shouldThrowOnPut) {
      throw putException ?? CacheFullException('Mock cache full');
    }

    // 检查容量
    final valueSize = _estimateSize(value);
    if (currentSize + valueSize > _maxSize) {
      // 尝试清理过期缓存
      await cleanExpired();

      // 如果仍然不够，执行LRU清理
      if (currentSize + valueSize > _maxSize) {
        await evictLRU(1);
      }

      // 如果还是不够，抛出异常
      if (currentSize + valueSize > _maxSize) {
        throw CacheFullException('Cache full and cannot evict enough entries');
      }
    }

    final expireAt = ttl != null ? DateTime.now().add(ttl) : null;
    _cache[key] = _CacheEntry(
      value: value,
      expireAt: expireAt,
      lastAccessed: DateTime.now(),
    );
  }

  @override
  T? get<T>(String key) {
    if (key.isEmpty) {
      throw ArgumentError('Key cannot be empty');
    }

    if (shouldThrowOnGet) {
      throw getException ?? Exception('Mock get error');
    }

    final entry = _cache[key];
    if (entry == null) {
      _missCount++;
      return null;
    }

    // 检查是否过期
    if (entry.isExpired) {
      _cache.remove(key);
      _missCount++;
      return null;
    }

    // 更新访问时间
    entry.lastAccessed = DateTime.now();
    _hitCount++;
    return entry.value as T;
  }

  @override
  Map<String, dynamic> getBatch(List<String> keys) {
    if (keys.isEmpty) {
      throw ArgumentError('Keys cannot be empty');
    }

    final result = <String, dynamic>{};
    for (final key in keys) {
      final value = get(key);
      if (value != null) {
        result[key] = value;
      }
    }
    return result;
  }

  @override
  Future<void> remove(String key) async {
    if (key.isEmpty) {
      throw ArgumentError('Key cannot be empty');
    }

    if (shouldThrowOnRemove) {
      throw removeException ?? Exception('Mock remove error');
    }

    _cache.remove(key);
  }

  @override
  Future<void> removeBatch(List<String> keys) async {
    if (keys.isEmpty) {
      throw ArgumentError('Keys cannot be empty');
    }

    for (final key in keys) {
      await remove(key);
    }
  }

  @override
  Future<void> clear() async {
    _cache.clear();
    _hitCount = 0;
    _missCount = 0;
    _evictedCount = 0;
  }

  @override
  CacheStats getStats() {
    return CacheStats(
      hitCount: _hitCount,
      missCount: _missCount,
      hitRate: hitRate,
      currentSize: currentSize,
      maxSize: _maxSize,
      entryCount: _cache.length,
      evictedCount: _evictedCount,
    );
  }

  @override
  Future<int> cleanExpired() async {
    final expiredKeys = _cache.entries
        .where((entry) => entry.value.isExpired)
        .map((entry) => entry.key)
        .toList();

    for (final key in expiredKeys) {
      _cache.remove(key);
    }

    return expiredKeys.length;
  }

  @override
  Future<int> evictLRU(int count) async {
    if (count <= 0) {
      throw ArgumentError('Count must be positive');
    }

    // 按最后访问时间排序
    final entries = _cache.entries.toList()
      ..sort((a, b) => a.value.lastAccessed.compareTo(b.value.lastAccessed));

    final toRemove = entries.take(count).map((e) => e.key).toList();
    for (final key in toRemove) {
      _cache.remove(key);
      _evictedCount++;
    }

    return toRemove.length;
  }

  @override
  Future<void> warmUp(List<String> keys) async {
    if (keys.isEmpty) {
      throw ArgumentError('Keys cannot be empty');
    }
    // Mock实现不需要实际预热
  }

  @override
  bool exists(String key) {
    if (key.isEmpty) {
      throw ArgumentError('Key cannot be empty');
    }

    final entry = _cache[key];
    if (entry == null) {
      return false;
    }

    if (entry.isExpired) {
      _cache.remove(key);
      return false;
    }

    return true;
  }

  // 测试辅助方法

  /// 重置缓存
  void reset() {
    _cache.clear();
    _hitCount = 0;
    _missCount = 0;
    _evictedCount = 0;
    shouldThrowOnPut = false;
    shouldThrowOnGet = false;
    shouldThrowOnRemove = false;
    putException = null;
    getException = null;
    removeException = null;
  }

  /// 获取所有键
  List<String> getAllKeys() {
    return _cache.keys.toList();
  }

  /// 模拟缓存命中
  void mockCacheHit(String key, dynamic value) {
    _cache[key] = _CacheEntry(
      value: value,
      expireAt: null,
      lastAccessed: DateTime.now(),
    );
  }

  /// 估算值的大小（字节）
  int _estimateSize(dynamic value) {
    if (value is String) {
      return value.length * 2; // 假设每个字符2字节
    } else if (value is List) {
      return value.length * 100; // 粗略估算
    } else if (value is Map) {
      return value.length * 200; // 粗略估算
    } else {
      return 100; // 默认大小
    }
  }
}

/// 缓存条目
class _CacheEntry {
  final dynamic value;
  final DateTime? expireAt;
  DateTime lastAccessed;

  _CacheEntry({
    required this.value,
    required this.expireAt,
    required this.lastAccessed,
  });

  bool get isExpired {
    if (expireAt == null) return false;
    return DateTime.now().isAfter(expireAt!);
  }
}
