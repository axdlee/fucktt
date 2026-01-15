// ignore_for_file: prefer_final_fields, prefer_final_locals
// ignore_for_file: avoid_relative_lib_imports
// T109 [US3]: MockProviderBase
// 用途：为测试提供可控的ProviderBase模拟对象

import '../../lib/abstract/i_provider_base.dart';

/// MockProviderBase - 用于测试的Provider基类模拟
class MockProviderBase<T> implements IProviderBase<T> {
  String _id;
  bool _isLoading;
  String? _error;
  T? _data;
  DateTime _lastUpdated;
  bool _isDisposed;

  // 可配置的行为
  bool shouldThrowOnFetchData = false;
  Exception? fetchDataException;
  Future<void> Function()? onFetchData;

  MockProviderBase({
    String? id,
    bool isLoading = false,
    String? error,
    T? data,
    DateTime? lastUpdated,
    bool isDisposed = false,
  })  : _id = id ?? 'mock-provider',
        _isLoading = isLoading,
        _error = error,
        _data = data,
        _lastUpdated = lastUpdated ?? DateTime.now(),
        _isDisposed = isDisposed;

  @override
  String get id => _id;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get error => _error;

  @override
  T? get data => _data;

  @override
  DateTime get lastUpdated => _lastUpdated;

  @override
  bool get isDisposed => _isDisposed;

  @override
  void setLoading(bool loading) {
    _checkNotDisposed();
    _isLoading = loading;
    _lastUpdated = DateTime.now();
  }

  @override
  void setError(String error) {
    _checkNotDisposed();
    if (error.isEmpty) {
      throw ArgumentError('Error message cannot be empty');
    }
    _error = error;
    _isLoading = false;
    _lastUpdated = DateTime.now();
  }

  @override
  void clearError() {
    _checkNotDisposed();
    _error = null;
    _lastUpdated = DateTime.now();
  }

  @override
  void updateData(T data) {
    _checkNotDisposed();
    _data = data;
    _error = null;
    _isLoading = false;
    _lastUpdated = DateTime.now();
  }

  @override
  Future<void> fetchData() async {
    _checkNotDisposed();

    if (shouldThrowOnFetchData) {
      throw fetchDataException ?? Exception('Mock fetch data error');
    }

    setLoading(true);

    try {
      if (onFetchData != null) {
        await onFetchData!();
      } else {
        // 默认模拟延迟
        await Future.delayed(const Duration(milliseconds: 100));
      }

      setLoading(false);
    } catch (e) {
      setLoading(false);
      setError(e.toString());
      rethrow;
    }
  }

  @override
  void dispose() {
    if (_isDisposed) {
      throw StateError('Provider already disposed');
    }
    _isDisposed = true;
  }

  @override
  ProviderSnapshot<T> getSnapshot() {
    _checkNotDisposed();
    return ProviderSnapshot(
      id: _id,
      isLoading: _isLoading,
      error: _error,
      data: _data,
      lastUpdated: _lastUpdated,
      isDisposed: _isDisposed,
    );
  }

  void _checkNotDisposed() {
    if (_isDisposed) {
      throw StateError('Cannot call method on disposed Provider');
    }
  }

  // 测试辅助方法

  /// 重置为初始状态
  void reset({T? data}) {
    _isLoading = false;
    _error = null;
    _data = data;
    _lastUpdated = DateTime.now();
    _isDisposed = false;
    shouldThrowOnFetchData = false;
    fetchDataException = null;
    onFetchData = null;
  }

  /// 模拟加载成功
  void mockLoadSuccess(T data) {
    updateData(data);
  }

  /// 模拟加载失败
  void mockLoadFailure(String error) {
    setError(error);
  }

  /// 模拟异步操作
  Future<void> mockAsyncOperation(Duration delay,
      {T? data, String? error}) async {
    setLoading(true);
    await Future.delayed(delay);

    if (error != null) {
      setError(error);
    } else if (data != null) {
      updateData(data);
    } else {
      setLoading(false);
    }
  }
}
