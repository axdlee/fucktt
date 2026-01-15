// ignore_for_file: prefer_const_declarations, prefer_const_constructors, prefer_final_locals, prefer_final_fields, curly_braces_in_flow_control_structures, unawaited_futures, use_build_context_synchronously, sort_child_properties_last, unnecessary_brace_in_string_interps, valid_regexps, prefer_single_quotes, dangling_library_doc_comments, unnecessary_library_name, prefer_null_aware_operators, depend_on_referenced_packages, avoid_print
/// 缓存管理模块
library performance_cache;

import 'performance_models.dart';
import 'dart:developer' as dev;

/// 缓存管理器
class PerformanceCacheManager {
  final Map<String, CacheItem> _memoryCache = {};
  static const int maxCacheSize = 100;
  static const Duration defaultCacheDuration = Duration(minutes: 10);

  /// 缓存数据
  void cacheData<T>(String key, T data, {Duration? duration}) {
    _memoryCache[key] = CacheItem(
      data: data,
      createdAt: DateTime.now(),
      duration: duration ?? defaultCacheDuration,
    );
  }

  /// 获取缓存数据
  T? getCachedData<T>(String key) {
    final item = _memoryCache[key];
    if (item == null) return null;

    final now = DateTime.now();
    if (now.difference(item.createdAt) > item.duration) {
      _memoryCache.remove(key);
      return null;
    }

    return item.data as T?;
  }

  /// 清理缓存
  void cleanupCache() {
    final now = DateTime.now();
    final keysToRemove = <String>[];

    _memoryCache.forEach((key, item) {
      if (now.difference(item.createdAt) > item.duration) {
        keysToRemove.add(key);
      }
    });

    for (final key in keysToRemove) {
      _memoryCache.remove(key);
    }

    // 如果缓存仍然过大，删除最老的项目
    if (_memoryCache.length > maxCacheSize) {
      final sortedEntries = _memoryCache.entries.toList()
        ..sort((a, b) => a.value.createdAt.compareTo(b.value.createdAt));

      final itemsToRemove = _memoryCache.length - maxCacheSize;
      for (int i = 0; i < itemsToRemove; i++) {
        _memoryCache.remove(sortedEntries[i].key);
      }
    }

    dev.log('🧹 缓存清理完成，当前缓存项: ${_memoryCache.length}');
  }

  /// 获取缓存大小
  int get cacheSize => _memoryCache.length;

  /// 清空所有缓存
  void clearAll() {
    _memoryCache.clear();
    dev.log('🗑️ 所有缓存已清空');
  }
}
