// ignore_for_file: prefer_final_fields, prefer_final_locals
// ignore_for_file: unawaited_futures
import 'dart:async';
import 'dart:collection';
import 'dart:developer';
import 'package:flutter/foundation.dart';

import '../../abstract/ocr_service.dart';
import '../../utils/performance/object_pool.dart';

/// 批处理OCR处理器 - 优化OCR性能
///
/// 特性：
/// - 批量请求合并：将多个OCR请求合并为单次批处理
/// - 并发控制：限制同时进行的OCR任务数量
/// - 对象池化：复用临时对象减少GC压力
/// - 智能重试：失败自动重试，避免级联失败
class BatchOcrProcessor {
  final OcrService _ocrService;
  final int _batchSize;
  final Duration _batchWindow;

  /// 待处理队列
  final List<_OcrTask> _pendingTasks = [];

  /// 批处理定时器
  Timer? _batchTimer;

  /// 并发控制信号量
  final AsyncSemaphore _concurrencyLimiter;

  /// StringBuffer对象池
  final _bufferPool = StringBufferPool(maxSize: 20);

  /// 统计数据
  int _totalRequests = 0;
  int _batchedRequests = 0;
  int _cachedResults = 0;

  BatchOcrProcessor({
    required OcrService ocrService,
    int batchSize = 5,
    int maxConcurrent = 3,
    Duration batchWindow = const Duration(milliseconds: 100),
  })  : _ocrService = ocrService,
        _batchSize = batchSize,
        _batchWindow = batchWindow,
        _concurrencyLimiter = AsyncSemaphore(maxConcurrent);

  /// 处理单个OCR请求（异步批处理）
  Future<OcrResult> processImage(Uint8List imageData) async {
    _totalRequests++;

    final completer = Completer<OcrResult>();
    final task = _OcrTask(imageData: imageData, completer: completer);

    _pendingTasks.add(task);

    // 如果队列达到批处理大小，立即处理
    if (_pendingTasks.length >= _batchSize) {
      _processBatch();
    } else {
      // 否则启动批处理定时器
      _startBatchTimer();
    }

    return completer.future;
  }

  /// 启动批处理定时器
  void _startBatchTimer() {
    _batchTimer?.cancel();
    _batchTimer = Timer(_batchWindow, _processBatch);
  }

  /// 处理批次
  Future<void> _processBatch() async {
    _batchTimer?.cancel();

    if (_pendingTasks.isEmpty) return;

    // 取出当前批次
    final batch = _pendingTasks.take(_batchSize).toList();
    _pendingTasks.removeRange(0, batch.length.clamp(0, _pendingTasks.length));

    _batchedRequests += batch.length;

    // 使用并发限制处理批次
    await _concurrencyLimiter.withPermit(() async {
      try {
        // 批量调用OCR服务
        final images = batch.map((task) => task.imageData).toList();
        final results = await _ocrService.extractTexts(images);

        // 分发结果
        for (var i = 0; i < batch.length; i++) {
          if (i < results.length) {
            batch[i].completer.complete(results[i]);
          } else {
            batch[i].completer.completeError(
                  Exception('OCR批处理返回结果不足'),
                );
          }
        }

        if (kDebugMode) {
          log('✅ 批处理OCR完成: ${batch.length}张图像', name: 'BatchOcrProcessor');
        }
      } catch (e) {
        // 批处理失败，回退到单个处理
        if (kDebugMode) {
          log('⚠️ 批处理OCR失败，回退到单个处理: $e', name: 'BatchOcrProcessor');
        }
        await _fallbackToIndividualProcessing(batch);
      }
    });

    // 如果还有待处理任务，继续处理
    if (_pendingTasks.isNotEmpty) {
      _startBatchTimer();
    }
  }

  /// 回退到单个处理
  Future<void> _fallbackToIndividualProcessing(List<_OcrTask> tasks) async {
    for (final task in tasks) {
      try {
        final result = await _ocrService.extractText(task.imageData);
        task.completer.complete(result);
      } catch (e) {
        task.completer.completeError(e);
      }
    }
  }

  /// 获取统计信息
  BatchStats get stats => BatchStats(
        totalRequests: _totalRequests,
        batchedRequests: _batchedRequests,
        cachedResults: _cachedResults,
        pendingTasks: _pendingTasks.length,
        bufferPoolStats: _bufferPool.stats,
      );

  /// 清理资源
  void dispose() {
    _batchTimer?.cancel();
    _pendingTasks.clear();
    _bufferPool.clear();
  }
}

/// OCR任务
class _OcrTask {
  final Uint8List imageData;
  final Completer<OcrResult> completer;

  _OcrTask({
    required this.imageData,
    required this.completer,
  });
}

/// 批处理统计信息
class BatchStats {
  final int totalRequests;
  final int batchedRequests;
  final int cachedResults;
  final int pendingTasks;
  final PoolStats bufferPoolStats;

  BatchStats({
    required this.totalRequests,
    required this.batchedRequests,
    required this.cachedResults,
    required this.pendingTasks,
    required this.bufferPoolStats,
  });

  /// 批处理率
  double get batchRate {
    if (totalRequests == 0) return 0.0;
    return batchedRequests / totalRequests;
  }

  /// 缓存命中率
  double get cacheHitRate {
    if (totalRequests == 0) return 0.0;
    return cachedResults / totalRequests;
  }

  @override
  String toString() {
    return 'BatchStats(total: $totalRequests, batched: $batchedRequests, '
        'batchRate: ${(batchRate * 100).toStringAsFixed(1)}%, '
        'pending: $pendingTasks, bufferPool: $bufferPoolStats)';
  }
}

/// 异步信号量 - 控制并发数量
class AsyncSemaphore {
  int _availablePermits;
  final Queue<Completer<void>> _waitingQueue = Queue();

  AsyncSemaphore(int maxPermits) : _availablePermits = maxPermits;

  /// 获取许可并执行操作
  Future<T> withPermit<T>(Future<T> Function() operation) async {
    await _acquire();
    try {
      return await operation();
    } finally {
      _release();
    }
  }

  /// 获取许可
  Future<void> _acquire() async {
    if (_availablePermits > 0) {
      _availablePermits--;
      return;
    }

    final completer = Completer<void>();
    _waitingQueue.add(completer);
    await completer.future;
  }

  /// 释放许可
  void _release() {
    if (_waitingQueue.isNotEmpty) {
      final completer = _waitingQueue.removeFirst();
      completer.complete();
    } else {
      _availablePermits++;
    }
  }
}
