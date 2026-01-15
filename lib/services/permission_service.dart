// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer' as developer;
import 'package:flutter/services.dart';

import 'permission_type.dart';
import 'permission_cache.dart';
import 'android_permission_handler.dart';
import 'standard_permission_handler.dart';

/// 权限服务 - 统一管理应用权限
class PermissionService {
  /// 单例实例
  static final PermissionService _instance = PermissionService._internal();

  /// 工厂构造函数
  factory PermissionService() => _instance;

  /// 私有构造函数
  PermissionService._internal();

  /// 原生通信通道
  final MethodChannel _channel =
      const MethodChannel('com.valuefilter/permissions');

  /// 权限缓存
  late final PermissionCache _cache;

  /// Android平台专用权限处理器
  late final AndroidPermissionHandler _androidHandler;

  /// 标准权限处理器
  late final StandardPermissionHandler _standardHandler;

  /// 初始化服务
  void init() {
    _cache = PermissionCache();
    _androidHandler = AndroidPermissionHandler(
      channel: _channel,
      cache: _cache,
    );
    _standardHandler = StandardPermissionHandler(cache: _cache);
    developer.log('✅ PermissionService 初始化完成');
  }

  /// 检查所有权限
  Future<Map<PermissionType, bool>> checkAllPermissions() async {
    developer.log('🔍 开始检查所有权限...');

    final results = <PermissionType, bool>{};

    for (final type in PermissionTypeUtils.requiredPermissions) {
      results[type] = await checkPermission(type);
    }

    developer.log('📊 权限检查完成: $results');
    return results;
  }

  /// 请求所有权限
  Future<Map<PermissionType, bool>> requestAllPermissions() async {
    developer.log('📝 开始请求所有权限...');

    final results = <PermissionType, bool>{};

    for (final type in PermissionTypeUtils.requiredPermissions) {
      results[type] = await requestPermission(type);
    }

    developer.log('📊 权限请求完成: $results');
    return results;
  }

  /// 请求单个权限
  Future<bool> requestPermission(PermissionType type) async {
    switch (type) {
      case PermissionType.accessibility:
        return await _androidHandler.requestAccessibilityPermission();
      case PermissionType.overlay:
        return await _androidHandler.requestOverlayPermission();
      case PermissionType.storage:
        return await _standardHandler.requestStoragePermission();
      case PermissionType.notification:
        return await _standardHandler.requestNotificationPermission();
      case PermissionType.camera:
        // 相机权限暂未实现
        return false;
    }
  }

  /// 检查单个权限
  Future<bool> checkPermission(PermissionType type) async {
    switch (type) {
      case PermissionType.accessibility:
        return await _androidHandler.checkAccessibilityPermission();
      case PermissionType.overlay:
        return await _androidHandler.checkOverlayPermission();
      case PermissionType.storage:
        return await _standardHandler.checkStoragePermission();
      case PermissionType.notification:
        return await _standardHandler.checkNotificationPermission();
      case PermissionType.camera:
        // 相机权限暂未实现
        return false;
    }
  }

  /// 打开无障碍设置页面
  Future<void> openAccessibilitySettings() async {
    await _androidHandler.openAccessibilitySettings();
  }

  /// 打开悬浮窗设置页面
  Future<void> openOverlaySettings() async {
    await _androidHandler.openOverlaySettings();
  }

  /// 打开应用设置页面
  Future<void> openAppSettings() async {
    await _standardHandler.openAppSettings();
  }

  /// 获取权限说明文本
  String getPermissionDescription(PermissionType type) {
    return type.description;
  }

  /// 获取权限名称
  String getPermissionName(PermissionType type) {
    return type.name;
  }

  /// 检查权限是否为必须的
  bool isPermissionRequired(PermissionType type) {
    return type.isRequired;
  }

  /// 获取所有需要的权限
  List<PermissionType> getRequiredPermissions() {
    return PermissionTypeUtils.requiredPermissions;
  }

  /// 检查是否所有必须权限都已获得
  Future<bool> hasAllRequiredPermissions() async {
    final permissions = await checkAllPermissions();
    return PermissionTypeUtils.hasAllRequiredPermissions(permissions);
  }

  /// 清除权限缓存
  void clearCache() {
    _cache.clearAll();
    developer.log('🗑️ 权限缓存已清除');
  }
}
