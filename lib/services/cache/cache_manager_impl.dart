// ignore_for_file: prefer_relative_imports
// ignore_for_file: unnecessary_library_name
// ignore_for_file: prefer_null_aware_operators
library cache_manager;

import 'dart:developer' as developer;

import 'package:value_filter/abstract/i_cache_manager.dart';

import 'cache_models.dart';
import 'cache_l1.dart';
import 'cache_l2.dart';

/// 缓存管理器
///
/// T077: 双层缓存策略
/// - L1 (内存): 快速访问热数据，容量 20MB
/// - L2 (磁盘): 持久化冷数据，容量 100MB
class CacheManager implements ICacheManager {
  final L1CacheManager _l1 = L1CacheManager();
  final L2CacheManager _l2 = L2CacheManager();

  int _missCount = 0;

  /// L1 内存缓存大小限制: 20MB
  @override
  int get maxSize => _l1.maxSize;

  /// 当前L1缓存大小
  @override
  int get currentSize => _l1.currentSize;

  /// L1命中次数
  @override
  int get hitCount => _l1.hitCount;

  /// 未命中次数
  @override
  int get missCount => _missCount;

  /// 总命中率（含L2）
  @override
  double get hitRate {
    final totalHits = hitCount + _l2.diskHitCount;
    final totalRequests = totalHits + missCount;
    return totalRequests > 0 ? totalHits / totalRequests : 0.0;
  }

  @override
  Future<void> put<T>(String key, T value, {Duration? ttl}) async {
    // 确保L2磁盘缓存已初始化
    if (!_l2.isInitialized) {
      await _l2.init();
    }

    if (key.isEmpty) {
      throw ArgumentError('CACHE_INVALID_KEY: Cache key cannot be empty');
    }

    // 添加到L1内存缓存
    _l1.put<T>(key, value, ttl: ttl);

    // 如果需要腾出空间，将淘汰的数据写入L2
    if (_l1.currentSize > _l1.maxSize) {
      await _evictLRU();
    }
  }

  @override
  T? get<T>(String key) {
    if (key.isEmpty) {
      throw ArgumentError('CACHE_INVALID_KEY: Cache key cannot be empty');
    }

    // T077: L1 内存缓存查找
    final l1Entry = _l1.get(key);
    if (l1Entry != null) {
      return l1Entry.value as T;
    }

    // T077: L2 磁盘缓存查找
    final l2Entry = _l2.get(key);
    if (l2Entry != null) {
      // 提升到L1内存缓存（热数据）
      _promoteToMemory<T>(key, l2Entry.value as T, l2Entry.expiresAt);
      return l2Entry.value as T;
    }

    _missCount++;
    return null;
  }

  /// T077: 提升数据到L1内存缓存
  void _promoteToMemory<T>(String key, T value, DateTime? expiresAt) {
    _l1.put<T>(key, value,
        ttl: expiresAt != null ? expiresAt.difference(DateTime.now()) : null);
  }

  @override
  Map<String, dynamic> getBatch(List<String> keys) {
    if (keys.isEmpty) {
      throw ArgumentError('CACHE_INVALID_KEY: Keys cannot be empty');
    }

    final result = <String, dynamic>{};
    for (final key in keys) {
      result[key] = get(key);
    }
    return result;
  }

  @override
  Future<void> remove(String key) async {
    if (key.isEmpty) {
      throw ArgumentError('CACHE_INVALID_KEY: Cache key cannot be empty');
    }
    _l1.remove(key);
    await _l2.delete(key);
  }

  @override
  Future<void> removeBatch(List<String> keys) async {
    if (keys.isEmpty) {
      throw ArgumentError('CACHE_INVALID_KEY: Keys cannot be empty');
    }
    for (final key in keys) {
      await remove(key);
    }
  }

  @override
  Future<void> clear() async {
    _l1.clear();
    await _l2.clear();
    _missCount = 0;
    developer.log('✅ 双层缓存已清空', name: 'CacheManager');
  }

  @override
  CacheStats getStats() {
    // T077: 记录磁盘缓存命中统计
    if (_l2.diskHitCount > 0) {
      developer.log(
        'L2磁盘缓存命中: ${_l2.diskHitCount}次',
        name: 'CacheManager',
      );
    }

    return CacheStats(
      hitCount: hitCount,
      missCount: missCount,
      hitRate: hitRate,
      currentSize: currentSize,
      maxSize: maxSize,
      entryCount: _l1.entryCount,
      evictedCount: _l1.evictedCount,
    );
  }

  @override
  Future<int> cleanExpired() async {
    var cleanedCount = _l1.cleanExpired().length;
    cleanedCount += (await _l2.cleanExpired()).length;
    return cleanedCount;
  }

  @override
  Future<int> evictLRU(int count) async {
    if (count <= 0) {
      throw ArgumentError('CACHE_INVALID_KEY: Count must be positive');
    }

    final evictedKeys = _l1.evictLRU(count);

    // 将淘汰的数据写入L2磁盘缓存
    for (final key in evictedKeys) {
      final l1Entry = _l1.get(key);
      if (l1Entry != null) {
        final l2Entry = DiskCacheEntry(
          value: l1Entry.value,
          expiresAt: l1Entry.expiresAt,
        );
        await _l2.put(key, l2Entry);
      }
    }

    return evictedKeys.length;
  }

  @override
  Future<void> warmUp(List<String> keys) async {
    if (keys.isEmpty) {
      throw ArgumentError('CACHE_INVALID_KEY: Keys cannot be empty');
    }

    // 预热策略：触摸所有指定的key，提升它们在LRU中的优先级
    for (final key in keys) {
      if (_l1.exists(key)) {
        _l1.warmUp(key);
      }
    }
  }

  @override
  bool exists(String key) {
    if (key.isEmpty) {
      throw ArgumentError('CACHE_INVALID_KEY: Cache key cannot be empty');
    }
    return _l1.exists(key) || _l2.exists(key);
  }

  /// T077: LRU淘汰策略，将淘汰的数据写入L2磁盘缓存
  Future<void> _evictLRU() async {
    const evictCount = 5; // 每次淘汰5个
    await evictLRU(evictCount);
  }

  /// 获取L2磁盘缓存命中次数
  int get diskHitCount => _l2.diskHitCount;

  /// 关闭缓存管理器
  Future<void> dispose() async {
    await _l2.close();
  }
}
