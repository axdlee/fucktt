// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
import 'dart:developer' as developer;
import 'package:flutter/services.dart';

import 'permission_cache.dart';

/// Android平台专用权限处理器
class AndroidPermissionHandler {
  /// 原生通信通道
  final MethodChannel _channel;

  /// 权限缓存
  final PermissionCache _cache;

  /// 构造函数
  AndroidPermissionHandler({
    required MethodChannel channel,
    required PermissionCache cache,
  })  : _channel = channel,
        _cache = cache;

  /// 检查是否为Android平台
  Future<bool> _isAndroid() async {
    try {
      final result = await _channel.invokeMethod('isAndroid');
      return result == true;
    } catch (e) {
      developer.log('⚠️ 检测平台失败: $e');
      return false;
    }
  }

  /// 检查无障碍权限
  Future<bool> checkAccessibilityPermission() async {
    // 非Android平台直接返回true
    if (!(await _isAndroid())) {
      return true;
    }

    final type = 'accessibility';
    final action = 'check';

    // 检查缓存
    final cached = _cache.get(type, action);
    if (cached.hit) {
      return cached.isGranted;
    }

    try {
      final result =
          await _channel.invokeMethod<bool>('checkAccessibilityPermission') ??
              false;
      _cache.set(type, action, result);
      developer.log('♿ 无障碍权限检查结果: $result');
      return result;
    } catch (e) {
      developer.log('❌ 检查无障碍权限失败: $e');
      return false;
    }
  }

  /// 请求无障碍权限
  Future<bool> requestAccessibilityPermission() async {
    // 非Android平台直接返回true
    if (!(await _isAndroid())) {
      return true;
    }

    final type = 'accessibility';
    final action = 'request';

    // 检查缓存
    final cached = _cache.get(type, action);
    if (cached.hit) {
      return cached.isGranted;
    }

    try {
      final result =
          await _channel.invokeMethod<bool>('requestAccessibilityPermission') ??
              false;
      _cache.set(type, action, result);
      developer.log('♿ 无障碍权限请求结果: $result');
      return result;
    } catch (e) {
      developer.log('❌ 请求无障碍权限失败: $e');
      return false;
    }
  }

  /// 检查悬浮窗权限
  Future<bool> checkOverlayPermission() async {
    // 非Android平台直接返回true
    if (!(await _isAndroid())) {
      return true;
    }

    final type = 'overlay';
    final action = 'check';

    // 检查缓存
    final cached = _cache.get(type, action);
    if (cached.hit) {
      return cached.isGranted;
    }

    try {
      final result =
          await _channel.invokeMethod<bool>('checkOverlayPermission') ?? false;
      _cache.set(type, action, result);
      developer.log('🪟 悬浮窗权限检查结果: $result');
      return result;
    } catch (e) {
      developer.log('❌ 检查悬浮窗权限失败: $e');
      return false;
    }
  }

  /// 请求悬浮窗权限
  Future<bool> requestOverlayPermission() async {
    // 非Android平台直接返回true
    if (!(await _isAndroid())) {
      return true;
    }

    final type = 'overlay';
    final action = 'request';

    // 检查缓存
    final cached = _cache.get(type, action);
    if (cached.hit) {
      return cached.isGranted;
    }

    try {
      final result =
          await _channel.invokeMethod<bool>('requestOverlayPermission') ??
              false;
      _cache.set(type, action, result);
      developer.log('🪟 悬浮窗权限请求结果: $result');
      return result;
    } catch (e) {
      developer.log('❌ 请求悬浮窗权限失败: $e');
      return false;
    }
  }

  /// 打开无障碍设置页面
  Future<void> openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
      developer.log('⚙️ 打开无障碍设置成功');
    } catch (e) {
      developer.log('❌ 打开无障碍设置失败: $e');
    }
  }

  /// 打开悬浮窗设置页面
  Future<void> openOverlaySettings() async {
    try {
      await _channel.invokeMethod('openOverlaySettings');
      developer.log('⚙️ 打开悬浮窗设置成功');
    } catch (e) {
      developer.log('❌ 打开悬浮窗设置失败: $e');
    }
  }
}
