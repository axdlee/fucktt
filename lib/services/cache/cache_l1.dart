// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads

import 'cache_models.dart';

/// L1 内存缓存管理器
///
/// 快速访问热数据，容量 20MB
class L1CacheManager {
  final Map<String, CacheEntry> _cache = {};
  final List<String> _accessOrder = [];

  /// L1 内存缓存大小限制: 20MB
  static const int memoryMaxSize = 20 * 1024 * 1024;

  int _hitCount = 0;
  int _evictedCount = 0;

  /// 获取当前缓存大小
  int get currentSize =>
      _cache.values.fold(0, (sum, entry) => sum + entry.size);

  /// 获取最大缓存大小
  int get maxSize => memoryMaxSize;

  /// 获取命中次数
  int get hitCount => _hitCount;

  /// 获取淘汰次数
  int get evictedCount => _evictedCount;

  /// 获取缓存条目数量
  int get entryCount => _cache.length;

  /// 获取缓存值
  CacheEntry? get(String key) {
    final entry = _cache[key];
    if (entry != null && !entry.isExpired) {
      _hitCount++;
      _updateAccessOrder(key);
      return entry;
    }

    // 内存缓存过期，移除
    if (entry != null) {
      _cache.remove(key);
      _accessOrder.remove(key);
    }

    return null;
  }

  /// 添加缓存值
  void put<T>(String key, T value, {Duration? ttl, int? size}) {
    // Remove existing entry if present
    if (_cache.containsKey(key)) {
      _cache.remove(key);
      _accessOrder.remove(key);
    }

    final entry = CacheEntry<T>(
      value: value,
      expiresAt: ttl != null ? DateTime.now().add(ttl) : null,
      size: size ?? _estimateSize(value),
    );

    _cache[key] = entry;
    _updateAccessOrder(key);
  }

  /// 移除缓存值
  void remove(String key) {
    _cache.remove(key);
    _accessOrder.remove(key);
  }

  /// 清空缓存
  void clear() {
    _cache.clear();
    _accessOrder.clear();
    _hitCount = 0;
    _evictedCount = 0;
  }

  /// 检查缓存是否存在
  bool exists(String key) {
    final entry = _cache[key];
    return entry != null && !entry.isExpired;
  }

  /// 更新访问顺序
  void _updateAccessOrder(String key) {
    _accessOrder.remove(key);
    _accessOrder.add(key);
  }

  /// 淘汰LRU缓存项
  List<String> evictLRU(int count) {
    final evictedKeys = <String>[];
    final evictedCount = count.clamp(0, _accessOrder.length);

    for (var i = 0; i < evictedCount; i++) {
      final key = _accessOrder.removeAt(0);
      final entry = _cache.remove(key);
      if (entry != null) {
        evictedKeys.add(key);
        _evictedCount++;
      }
    }

    return evictedKeys;
  }

  /// 清理过期缓存
  List<String> cleanExpired() {
    final expiredKeys = <String>[];

    for (final entry in _cache.entries) {
      if (entry.value.isExpired) {
        expiredKeys.add(entry.key);
      }
    }

    for (final key in expiredKeys) {
      _cache.remove(key);
      _accessOrder.remove(key);
    }

    return expiredKeys;
  }

  /// 预热缓存（更新访问顺序）
  void warmUp(String key) {
    if (exists(key)) {
      _updateAccessOrder(key);
    }
  }

  /// 估算对象大小
  int _estimateSize<T>(T value) {
    if (value is String) {
      return 24 + value.length;
    } else if (value is List) {
      final list = value as List;
      if (list.isNotEmpty && list.first is String) {
        final stringLength =
            (list as List<String>).fold<int>(0, (sum, s) => sum + s.length);
        return 32 + list.length * 8 + stringLength;
      } else {
        return 32 + list.length * 8;
      }
    } else if (value is Map) {
      final map = value as Map;
      return 32 + map.length * 24;
    } else if (value is int || value is double || value is bool) {
      return 8;
    } else {
      return 24 + value.toString().length;
    }
  }
}
