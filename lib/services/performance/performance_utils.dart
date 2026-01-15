// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads

import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/storage_service.dart';
import '../../utils/di/service_locator.dart';
import '../../abstract/i_cache_manager.dart';

import 'performance_cache.dart';

/// 性能工具管理器
///
/// 负责系统设置优化、数据预加载等功能
class PerformanceUtils {
  /// 优化系统设置
  Future<void> optimizeSystemSettings() async {
    try {
      // 设置系统UI样式
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      );

      // 优化屏幕方向
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } catch (e) {
      if (kDebugMode) {
        log('系统设置优化失败: $e');
      }
    }
  }

  /// 预加载数据
  Future<void> preloadData(PerformanceCacheManager cacheManager) async {
    try {
      // 预加载用户配置
      await _preloadUserConfig(cacheManager);

      // 预加载AI提供商配置
      await _preloadAIProviders(cacheManager);

      // 预加载价值观模板
      await _preloadValueTemplates(cacheManager);

      // 缓存预热策略：触发CacheManager预热常用缓存键
      await _warmUpCache();

      if (kDebugMode) {
        log('🚀 数据预加载完成');
      }
    } catch (e) {
      if (kDebugMode) {
        log('❌ 数据预加载失败: $e');
      }
    }
  }

  /// 缓存预热策略
  ///
  /// 在应用启动时预热常用的缓存项，提升后续访问性能
  Future<void> _warmUpCache() async {
    try {
      final cacheManager = serviceLocator<ICacheManager>();

      // 收集需要预热的缓存键
      final hotKeys = <String>[];

      // 1. 预热用户配置相关的缓存
      hotKeys.add('user_config');

      // 2. 预热AI提供商相关的缓存
      hotKeys.add('ai_providers');

      // 3. 预热价值观模板相关的缓存
      hotKeys.add('value_templates');

      // 4. 如果有其他已存在的缓存键，也添加到预热列表
      // 例如：最近使用的AI模型、图像预处理配置等

      // 执行缓存预热
      if (hotKeys.isNotEmpty) {
        await cacheManager.warmUp(hotKeys);

        if (kDebugMode) {
          log('🔥 缓存预热完成: ${hotKeys.length} 个热键');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        log('❌ 缓存预热失败: $e');
      }
      // 预热失败不影响应用启动
    }
  }

  /// 预加载用户配置
  Future<void> _preloadUserConfig(PerformanceCacheManager cacheManager) async {
    const key = 'user_config';
    if (cacheManager.getCachedData(key) == null) {
      try {
        final box = await StorageService.settingsBox;
        final config = box.toMap();
        cacheManager.cacheData(key, config);
      } catch (e) {
        if (kDebugMode) log('预加载用户配置失败: $e');
      }
    }
  }

  /// 预加载AI提供商
  Future<void> _preloadAIProviders(PerformanceCacheManager cacheManager) async {
    const key = 'ai_providers';
    if (cacheManager.getCachedData(key) == null) {
      try {
        final box = await StorageService.aiProviderBox;
        final providers = box.values.toList();
        cacheManager.cacheData(key, providers);
      } catch (e) {
        if (kDebugMode) log('预加载AI提供商失败: $e');
      }
    }
  }

  /// 预加载价值观模板
  Future<void> _preloadValueTemplates(
      PerformanceCacheManager cacheManager) async {
    const key = 'value_templates';
    if (cacheManager.getCachedData(key) == null) {
      try {
        final box = await StorageService.valueTemplateBox;
        final templates = box.values.toList();
        cacheManager.cacheData(key, templates);
      } catch (e) {
        if (kDebugMode) log('预加载价值观模板失败: $e');
      }
    }
  }
}
