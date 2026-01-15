// ignore_for_file: prefer_const_declarations
import 'dart:developer' as developer;
import 'package:permission_handler/permission_handler.dart' as ph;

import 'permission_cache.dart';

/// 标准权限处理器（存储、通知等通用权限）
class StandardPermissionHandler {
  /// 权限缓存
  final PermissionCache _cache;

  /// 构造函数
  StandardPermissionHandler({
    required PermissionCache cache,
  }) : _cache = cache;

  /// 检查存储权限
  Future<bool> checkStoragePermission() async {
    final type = 'storage';
    final action = 'check';

    // 检查缓存
    final cached = _cache.get(type, action);
    if (cached.hit) {
      return cached.isGranted;
    }

    try {
      final status = await ph.Permission.storage.status;
      final isGranted = status.isGranted;
      _cache.set(type, action, isGranted);
      developer.log('📦 存储权限检查结果: $isGranted');
      return isGranted;
    } catch (e) {
      developer.log('❌ 检查存储权限失败: $e');
      return false;
    }
  }

  /// 请求存储权限
  Future<bool> requestStoragePermission() async {
    final type = 'storage';
    final action = 'request';

    // 检查缓存
    final cached = _cache.get(type, action);
    if (cached.hit) {
      return cached.isGranted;
    }

    try {
      final status = await ph.Permission.storage.request();
      final isGranted = status.isGranted;
      _cache.set(type, action, isGranted);
      developer.log('📦 存储权限请求结果: $isGranted');
      return isGranted;
    } catch (e) {
      developer.log('❌ 请求存储权限失败: $e');
      return false;
    }
  }

  /// 检查通知权限
  Future<bool> checkNotificationPermission() async {
    final type = 'notification';
    final action = 'check';

    // 检查缓存
    final cached = _cache.get(type, action);
    if (cached.hit) {
      return cached.isGranted;
    }

    try {
      final status = await ph.Permission.notification.status;
      final isGranted = status.isGranted;
      _cache.set(type, action, isGranted);
      developer.log('🔔 通知权限检查结果: $isGranted');
      return isGranted;
    } catch (e) {
      developer.log('❌ 检查通知权限失败: $e');
      return false;
    }
  }

  /// 请求通知权限
  Future<bool> requestNotificationPermission() async {
    final type = 'notification';
    final action = 'request';

    // 检查缓存
    final cached = _cache.get(type, action);
    if (cached.hit) {
      return cached.isGranted;
    }

    try {
      final status = await ph.Permission.notification.request();
      final isGranted = status.isGranted;
      _cache.set(type, action, isGranted);
      developer.log('🔔 通知权限请求结果: $isGranted');
      return isGranted;
    } catch (e) {
      developer.log('❌ 请求通知权限失败: $e');
      return false;
    }
  }

  /// 打开应用设置页面
  Future<void> openAppSettings() async {
    try {
      await ph.openAppSettings();
      developer.log('⚙️ 打开应用设置');
    } catch (e) {
      developer.log('❌ 打开应用设置失败: $e');
    }
  }
}
