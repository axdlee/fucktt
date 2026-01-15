// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads

import 'dart:developer' as developer;

import 'package:hive_flutter/hive_flutter.dart';

import 'cache_models.dart';

/// L2 磁盘缓存管理器
///
/// 持久化冷数据，容量 100MB
class L2CacheManager {
  Box? _diskCache;

  /// L2 磁盘缓存是否已初始化
  bool _diskCacheInitialized = false;

  int _diskHitCount = 0;

  /// 获取磁盘缓存命中次数
  int get diskHitCount => _diskHitCount;

  /// 是否已初始化
  bool get isInitialized => _diskCacheInitialized;

  /// 初始化磁盘缓存
  Future<void> init() async {
    if (_diskCacheInitialized) return;

    try {
      _diskCache = await Hive.openBox('cache_l2');
      _diskCacheInitialized = true;
      developer.log('✅ L2磁盘缓存已初始化', name: 'L2CacheManager');
    } catch (e) {
      developer.log('⚠️ L2磁盘缓存初始化失败: $e', name: 'L2CacheManager');
      rethrow;
    }
  }

  /// 获取缓存值
  DiskCacheEntry? get(String key) {
    if (!_diskCacheInitialized || _diskCache == null) return null;

    try {
      final diskData = _diskCache!.get(key);
      if (diskData != null && diskData is Map<String, dynamic>) {
        final entry = DiskCacheEntry.fromMap(diskData);
        if (entry.isExpired) {
          delete(key);
          return null;
        }
        _diskHitCount++;
        return entry;
      }
    } catch (e) {
      developer.log('⚠️ L2磁盘缓存读取失败: $e', name: 'L2CacheManager');
    }

    return null;
  }

  /// 添加缓存值
  Future<void> put(String key, DiskCacheEntry entry) async {
    if (!_diskCacheInitialized || _diskCache == null) return;

    try {
      await _diskCache!.put(key, entry.toMap());
    } catch (e) {
      developer.log('⚠️ L2磁盘缓存写入失败: $e', name: 'L2CacheManager');
    }
  }

  /// 删除缓存值
  Future<void> delete(String key) async {
    if (!_diskCacheInitialized || _diskCache == null) return;

    try {
      await _diskCache!.delete(key);
    } catch (e) {
      developer.log('⚠️ L2磁盘缓存删除失败: $e', name: 'L2CacheManager');
    }
  }

  /// 清空所有缓存
  Future<void> clear() async {
    if (!_diskCacheInitialized || _diskCache == null) return;

    try {
      await _diskCache!.clear();
      _diskHitCount = 0;
      developer.log('✅ L2磁盘缓存已清空', name: 'L2CacheManager');
    } catch (e) {
      developer.log('⚠️ L2磁盘缓存清空失败: $e', name: 'L2CacheManager');
    }
  }

  /// 检查缓存是否存在
  bool exists(String key) {
    if (!_diskCacheInitialized || _diskCache == null) return false;

    final entry = get(key);
    return entry != null && !entry.isExpired;
  }

  /// 清理过期缓存
  Future<List<String>> cleanExpired() async {
    if (!_diskCacheInitialized || _diskCache == null) return [];

    final expiredKeys = <String>[];

    try {
      for (final key in _diskCache!.keys) {
        final diskData = _diskCache!.get(key);
        if (diskData != null && diskData is Map<String, dynamic>) {
          final entry = DiskCacheEntry.fromMap(diskData);
          if (entry.isExpired) {
            expiredKeys.add(key as String);
          }
        }
      }

      for (final key in expiredKeys) {
        await _diskCache!.delete(key);
      }

      if (expiredKeys.isNotEmpty) {
        developer.log(
          '✅ 清理L2磁盘缓存过期数据: ${expiredKeys.length}条',
          name: 'L2CacheManager',
        );
      }
    } catch (e) {
      developer.log('⚠️ L2磁盘缓存清理失败: $e', name: 'L2CacheManager');
    }

    return expiredKeys;
  }

  /// 获取所有键
  List<dynamic> get keys {
    if (!_diskCacheInitialized || _diskCache == null) return [];
    return _diskCache!.keys.toList();
  }

  /// 关闭磁盘缓存
  Future<void> close() async {
    if (_diskCache != null) {
      await _diskCache!.close();
      _diskCache = null;
      _diskCacheInitialized = false;
      _diskHitCount = 0;
    }
  }
}
