// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 缓存统计信息
class CacheStats {
  final int hitCount;
  final int missCount;
  final double hitRate;
  final int currentSize;
  final int maxSize;
  final int entryCount;
  final int evictedCount;

  const CacheStats({
    required this.hitCount,
    required this.missCount,
    required this.hitRate,
    required this.currentSize,
    required this.maxSize,
    required this.entryCount,
    required this.evictedCount,
  });
}

/// 缓存管理接口
abstract class ICacheManager {
  /// 获取缓存最大容量(字节)
  int get maxSize;

  /// 获取当前使用容量(字节)
  int get currentSize;

  /// 获取缓存命中次数
  int get hitCount;

  /// 获取缓存未命中次数
  int get missCount;

  /// 获取缓存命中率
  double get hitRate;

  /// 存入缓存
  ///
  /// 参数 [key] 缓存键, 不能为空
  /// 参数 [value] 缓存值, 不能为null
  /// 参数 [ttl] 过期时间, 默认null(永不过期)
  /// 抛出 [ArgumentError] 如果key为空或value为null
  /// 抛出 [CacheFullException] 如果缓存已满且无法清理
  /// 返回 [Future<void>] 异步操作
  Future<void> put<T>(String key, T value, {Duration? ttl});

  /// 获取缓存
  ///
  /// 参数 [key] 缓存键
  /// 返回 [T?] 缓存值, 如果不存在返回null
  /// 抛出 [ArgumentError] 如果key为空
  T? get<T>(String key);

  /// 批量获取缓存
  ///
  /// 参数 [keys] 缓存键列表
  /// 返回 [Map<String, dynamic>] 缓存值映射
  /// 抛出 [ArgumentError] 如果keys为空
  Map<String, dynamic> getBatch(List<String> keys);

  /// 移除缓存
  ///
  /// 参数 [key] 缓存键
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果key为空
  Future<void> remove(String key);

  /// 批量移除缓存
  ///
  /// 参数 [keys] 缓存键列表
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果keys为空
  Future<void> removeBatch(List<String> keys);

  /// 清空所有缓存
  ///
  /// 返回 [Future<void>] 异步操作
  Future<void> clear();

  /// 获取缓存统计信息
  ///
  /// 返回 [CacheStats] 统计信息
  CacheStats getStats();

  /// 清理过期缓存
  ///
  /// 返回 [Future<int>] 清理的缓存条目数
  Future<int> cleanExpired();

  /// 清理最少使用的缓存
  ///
  /// 参数 [count] 清理的条目数
  /// 返回 [Future<int>] 实际清理的条目数
  /// 抛出 [ArgumentError] 如果count <= 0
  Future<int> evictLRU(int count);

  /// 预热缓存
  ///
  /// 参数 [keys] 需要预热的缓存键列表
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果keys为空
  Future<void> warmUp(List<String> keys);

  /// 检查缓存是否存在
  ///
  /// 参数 [key] 缓存键
  /// 返回 [bool] 是否存在
  /// 抛出 [ArgumentError] 如果key为空
  bool exists(String key);
}

/// 缓存已满异常
class CacheFullException implements Exception {
  final String message;

  CacheFullException(this.message);

  @override
  String toString() => 'CacheFullException: $message';
}
