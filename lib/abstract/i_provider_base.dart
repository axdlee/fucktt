// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// Provider状态快照
class ProviderSnapshot<T> {
  final String id;
  final bool isLoading;
  final String? error;
  final T? data;
  final DateTime lastUpdated;
  final bool isDisposed;

  const ProviderSnapshot({
    required this.id,
    required this.isLoading,
    this.error,
    this.data,
    required this.lastUpdated,
    required this.isDisposed,
  });

  /// 从Provider创建快照
  factory ProviderSnapshot.fromProvider(IProviderBase<T> provider) {
    return ProviderSnapshot(
      id: provider.id,
      isLoading: provider.isLoading,
      error: provider.error,
      data: provider.data,
      lastUpdated: provider.lastUpdated,
      isDisposed: provider.isDisposed,
    );
  }
}

/// Provider基类接口
abstract class IProviderBase<T> {
  /// 获取Provider唯一标识符
  String get id;

  /// 获取加载状态
  bool get isLoading;

  /// 获取错误信息
  String? get error;

  /// 获取数据
  T? get data;

  /// 获取最后更新时间
  DateTime get lastUpdated;

  /// 获取释放状态
  bool get isDisposed;

  /// 设置加载状态
  ///
  /// 抛出 [StateError] 如果Provider已释放
  void setLoading(bool loading);

  /// 设置错误信息
  ///
  /// 参数 [error] 错误信息, 不能为空字符串
  /// 抛出 [StateError] 如果Provider已释放
  /// 抛出 [ArgumentError] 如果error为空字符串
  void setError(String error);

  /// 清除错误信息
  ///
  /// 抛出 [StateError] 如果Provider已释放
  void clearError();

  /// 更新数据
  ///
  /// 参数 [data] 新数据, 不能为null
  /// 抛出 [StateError] 如果Provider已释放
  /// 抛出 [ArgumentError] 如果data为null
  void updateData(T data);

  /// 异步获取数据
  ///
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [StateError] 如果Provider已释放
  /// 抛出 [Exception] 如果获取数据失败
  Future<void> fetchData();

  /// 释放资源
  ///
  /// 只能调用一次, 重复调用抛出 [StateError]
  void dispose();

  /// 获取状态快照
  ///
  /// 返回 [ProviderSnapshot<T>] 状态快照
  /// 抛出 [StateError] 如果Provider已释放
  ProviderSnapshot<T> getSnapshot();
}
