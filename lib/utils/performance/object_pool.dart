// ignore_for_file: use_super_parameters
import 'dart:collection';

/// 对象池 - 复用临时对象以减少GC压力
///
/// 适用于频繁创建和销毁的对象，如ByteBuffer、List等
class ObjectPool<T> {
  final Queue<T> _available = Queue<T>();
  final Set<T> _inUse = {};
  final T Function() _factory;
  final void Function(T)? _reset;
  final int _maxSize;

  int _createdCount = 0;

  ObjectPool({
    required T Function() factory,
    void Function(T)? reset,
    int maxSize = 50,
  })  : _factory = factory,
        _reset = reset,
        _maxSize = maxSize;

  /// 获取对象（从池中取出或创建新对象）
  T acquire() {
    T object;

    if (_available.isNotEmpty) {
      // 从池中取出可用对象
      object = _available.removeFirst();
    } else if (_createdCount < _maxSize) {
      // 创建新对象
      object = _factory();
      _createdCount++;
    } else {
      // 池已满，创建临时对象（不加入池）
      return _factory();
    }

    _inUse.add(object);
    return object;
  }

  /// 释放对象（归还到池中）
  void release(T object) {
    if (!_inUse.remove(object)) {
      // 对象不在使用中，忽略
      return;
    }

    // 重置对象状态
    _reset?.call(object);

    // 归还到池中
    if (_available.length < _maxSize) {
      _available.add(object);
    }
  }

  /// 批量释放对象
  void releaseAll(Iterable<T> objects) {
    for (final object in objects) {
      release(object);
    }
  }

  /// 清空池
  void clear() {
    _available.clear();
    _inUse.clear();
    _createdCount = 0;
  }

  /// 获取统计信息
  PoolStats get stats => PoolStats(
        available: _available.length,
        inUse: _inUse.length,
        created: _createdCount,
        maxSize: _maxSize,
      );
}

/// 对象池统计信息
class PoolStats {
  final int available;
  final int inUse;
  final int created;
  final int maxSize;

  PoolStats({
    required this.available,
    required this.inUse,
    required this.created,
    required this.maxSize,
  });

  /// 复用率（0-1）
  double get reuseRate {
    if (created == 0) return 0.0;
    return (created - available - inUse) / created;
  }

  @override
  String toString() {
    return 'PoolStats(available: $available, inUse: $inUse, created: $created, maxSize: $maxSize, reuseRate: ${(reuseRate * 100).toStringAsFixed(1)}%)';
  }
}

/// ByteBuffer对象池（专用于图像处理）
class ByteBufferPool extends ObjectPool<List<int>> {
  ByteBufferPool({int maxSize = 50})
      : super(
          factory: () => <int>[],
          reset: (buffer) => buffer.clear(),
          maxSize: maxSize,
        );

  /// 获取指定大小的缓冲区
  List<int> acquireWithSize(int size) {
    final buffer = acquire();
    if (buffer.length < size) {
      buffer.length = size;
    }
    return buffer;
  }
}

/// StringBuffer对象池（专用于文本拼接）
class StringBufferPool extends ObjectPool<StringBuffer> {
  StringBufferPool({int maxSize = 20})
      : super(
          factory: () => StringBuffer(),
          reset: (buffer) => buffer.clear(),
          maxSize: maxSize,
        );
}
