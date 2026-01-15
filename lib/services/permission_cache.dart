// ignore_for_file: unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last
import 'dart:developer' as developer;

/// 权限缓存管理器
class PermissionCache {
  /// 缓存有效期（秒）
  static const int _cacheValiditySeconds = 30;

  /// 权限结果缓存：权限类型 -> (是否已授权, 过期时间戳)
  final Map<String, ({bool isGranted, int expiryTimestamp})> _cache = {};

  /// 获取缓存键
  String _getCacheKey(String type, String action) {
    return '$type:$action';
  }

  /// 检查缓存是否有效
  bool _isCacheValid(int expiryTimestamp) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return now <= expiryTimestamp;
  }

  /// 获取缓存结果
  /// 返回: (是否已授权, 是否缓存命中)
  ({bool isGranted, bool hit}) get(String type, String action) {
    final key = _getCacheKey(type, action);
    final cached = _cache[key];

    if (cached == null) {
      return (isGranted: false, hit: false);
    }

    if (!_isCacheValid(cached.expiryTimestamp)) {
      _cache.remove(key);
      return (isGranted: false, hit: false);
    }

    developer.log('✅ 权限缓存命中: $type - $action');
    return (isGranted: cached.isGranted, hit: true);
  }

  /// 设置缓存
  void set(String type, String action, bool isGranted) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final expiry = now + _cacheValiditySeconds;
    final key = _getCacheKey(type, action);

    _cache[key] = (isGranted: isGranted, expiryTimestamp: expiry);
    developer.log(
        '📦 权限缓存设置: $type - $action = $isGranted (有效${_cacheValiditySeconds}秒)');
  }

  /// 清除指定权限的缓存
  void clear(String type) {
    _cache.removeWhere((key, value) => key.startsWith('$type:'));
    developer.log('🗑️ 权限缓存清除: $type');
  }

  /// 清除所有缓存
  void clearAll() {
    _cache.clear();
    developer.log('🗑️ 所有权限缓存已清除');
  }

  /// 获取缓存大小
  int get size => _cache.length;

  /// 检查是否为空
  bool get isEmpty => _cache.isEmpty;
}
