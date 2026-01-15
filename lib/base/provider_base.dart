// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/foundation.dart';
import '../abstract/i_provider_base.dart';

/// Provider基类实现
///
/// 提供通用状态管理功能, 所有Provider应继承此类
abstract class ProviderBase<T> extends ChangeNotifier
    implements IProviderBase<T> {
  final String _id;
  bool _isLoading = false;
  String? _error;
  T? _data;
  DateTime _lastUpdated = DateTime.now();
  bool _isDisposed = false;

  /// 构造函数
  ProviderBase(this._id);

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
    if (_isDisposed) {
      throw StateError('PROVIDER_DISPOSED: Provider $_id has been disposed');
    }
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  @override
  void setError(String error) {
    if (_isDisposed) {
      throw StateError('PROVIDER_DISPOSED: Provider $_id has been disposed');
    }
    if (error.isEmpty) {
      throw ArgumentError('PROVIDER_INVALID_ERROR: Error cannot be empty');
    }
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void clearError() {
    if (_isDisposed) {
      throw StateError('PROVIDER_DISPOSED: Provider $_id has been disposed');
    }
    _error = null;
    notifyListeners();
  }

  @override
  void updateData(T data) {
    if (_isDisposed) {
      throw StateError('PROVIDER_DISPOSED: Provider $_id has been disposed');
    }
    _data = data;
    _lastUpdated = DateTime.now();
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  @override
  Future<void> fetchData() async {
    if (_isDisposed) {
      throw StateError('PROVIDER_DISPOSED: Provider $_id has been disposed');
    }
    setLoading(true);
    clearError();
    try {
      await fetchDataInternal();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  /// 子类应重写此方法实现数据获取逻辑
  @protected
  Future<void> fetchDataInternal();

  @override
  void dispose() {
    if (_isDisposed) {
      throw StateError(
          'PROVIDER_DISPOSED: Provider $_id has already been disposed');
    }
    _isDisposed = true;
    super.dispose();
  }

  @override
  ProviderSnapshot<T> getSnapshot() {
    if (_isDisposed) {
      throw StateError('PROVIDER_DISPOSED: Provider $_id has been disposed');
    }
    return ProviderSnapshot(
      id: _id,
      isLoading: _isLoading,
      error: _error,
      data: _data,
      lastUpdated: _lastUpdated,
      isDisposed: _isDisposed,
    );
  }
}
