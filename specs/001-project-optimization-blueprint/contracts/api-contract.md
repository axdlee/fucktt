# API Contract - Internal Service Interfaces

**Feature**: Project Optimization Blueprint (001-project-optimization-blueprint)
**Version**: 1.0.0
**Status**: Design Phase
**Created**: 2026-01-10

---

## Overview

本文档定义项目优化蓝图所需的内部服务接口契约。这些接口定义了各服务模块之间的通信协议、方法签名、参数约束和返回值格式。

**设计原则**:
- 遵循接口隔离原则(ISP), 接口职责单一
- 支持依赖注入和Mock测试
- 定义清晰的错误处理机制
- 确保类型安全和参数验证
- 支持异步操作和并发控制

**注意**: 本文档定义的是内部服务接口(并非REST/GraphQL API), 而是Dart服务层之间的接口契约。

---

## Service Interface Catalog

| 接口名称 | 描述 | 版本 | 状态 |
|----------|------|------|------|
| `IProviderBase<T>` | Provider基类接口 | 1.0.0 | Stable |
| `ICacheManager` | 缓存管理接口 | 1.0.0 | Stable |
| `IImageProcessor` | 图像处理接口 | 1.0.0 | Stable |
| `IPerformanceMonitor` | 性能监控接口 | 1.0.0 | Stable |
| `IAuditLogger` | 审计日志接口 | 1.0.0 | Stable |
| `ISecurityService` | 安全服务接口 | 1.0.0 | Stable |
| `ICICDPipeline` | CI/CD流水线接口 | 1.0.0 | Stable |
| `IErrorReporter` | 错误上报接口 | 1.0.0 | Stable |
| `IStructuredLogger` | 结构化日志接口 | 1.0.0 | Stable |

---

## Core Service Interfaces

### 1. IProviderBase<T>

**描述**: Provider基类接口, 定义通用状态管理契约。

**泛型参数**:
- `T` - 状态数据类型

**方法定义**:

```dart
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
```

**数据结构**:

```dart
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
```

**错误码**:

| 错误码 | 消息 | 描述 |
|--------|------|------|
| `PROVIDER_DISPOSED` | Provider has been disposed | Provider已释放 |
| `PROVIDER_INVALID_DATA` | Data cannot be null | 数据不能为null |
| `PROVIDER_INVALID_ERROR` | Error cannot be empty | 错误信息不能为空 |

---

### 2. ICacheManager

**描述**: 缓存管理接口, 定义LRU缓存操作契约。

**方法定义**:

```dart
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
```

**数据结构**:

```dart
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
```

**错误码**:

| 错误码 | 消息 | 描述 |
|--------|------|------|
| `CACHE_INVALID_KEY` | Cache key cannot be null or empty | 缓存键不能为空 |
| `CACHE_INVALID_VALUE` | Cache value cannot be null | 缓存值不能为null |
| `CACHE_FULL` | Cache is full and cannot evict more items | 缓存已满 |
| `CACHE_NOT_FOUND` | Cache entry not found | 缓存条目不存在 |

---

### 3. IImageProcessor

**描述**: 图像处理接口, 定义图像预处理流水线契约。

**方法定义**:

```dart
/// 图像处理接口
abstract class IImageProcessor {
  /// 获取处理步骤列表
  List<ImageProcessStep> get pipelineSteps;

  /// 获取压缩格式
  CompressionFormat get compressionFormat;

  /// 获取质量级别(0-100)
  int get qualityLevel;

  /// 获取最大尺寸(像素)
  int get maxDimension;

  /// 设置质量级别
  ///
  /// 参数 [level] 质量级别(0-100)
  /// 抛出 [ArgumentError] 如果level不在0-100范围内
  void setQualityLevel(int level);

  /// 设置最大尺寸
  ///
  /// 参数 [dimension] 最大尺寸(像素)
  /// 抛出 [ArgumentError] 如果dimension不在100-8192范围内
  void setMaxDimension(int dimension);

  /// 预处理图像
  ///
  /// 参数 [imageData] 原始图像数据
  /// 返回 [Future<Uint8List>] 处理后的图像数据
  /// 抛出 [ArgumentError] 如果imageData为空
  /// 抛出 [ImageProcessingException] 如果处理失败
  Future<Uint8List> preprocess(Uint8List imageData);

  /// 批量预处理图像
  ///
  /// 参数 [imageDataList] 原始图像数据列表
  /// 返回 [Future<List<Uint8List>>] 处理后的图像数据列表
  /// 抛出 [ArgumentError] 如果imageDataList为空
  /// 抛出 [ImageProcessingException] 如果处理失败
  Future<List<Uint8List>> preprocessBatch(List<Uint8List> imageDataList);

  /// 裁切边缘
  ///
  /// 参数 [image] 图像数据
  /// 参数 [padding] 边距(像素), 默认10
  /// 返回 [Uint8List] 裁切后的图像数据
  /// 抛出 [ArgumentError] 如果image为空
  Uint8List cropEdges(Uint8List image, {int padding = 10});

  /// 转换为灰度图
  ///
  /// 参数 [image] 图像数据
  /// 返回 [Uint8List] 灰度图数据
  /// 抛出 [ArgumentError] 如果image为空
  Uint8List toGrayscale(Uint8List image);

  /// 直方图均衡
  ///
  /// 参数 [image] 图像数据
  /// 返回 [Uint8List] 均衡后的图像数据
  /// 抛出 [ArgumentError] 如果image为空
  Uint8List histogramEqualize(Uint8List image);

  /// 小波去噪
  ///
  /// 参数 [image] 图像数据
  /// 参数 [threshold] 阈值, 默认0.1
  /// 返回 [Uint8List] 去噪后的图像数据
  /// 抛出 [ArgumentError] 如果image为空
  Uint8List waveletDenoise(Uint8List image, {double threshold = 0.1});

  /// 压缩图像
  ///
  /// 参数 [image] 图像数据
  /// 参数 [quality] 质量级别(0-100)
  /// 返回 [Future<Uint8List>] 压缩后的图像数据
  /// 抛出 [ArgumentError] 如果image为空或quality不在0-100范围内
  Future<Uint8List> compress(Uint8List image, int quality);

  /// 优化图像(执行完整流水线)
  ///
  /// 参数 [imageData] 原始图像数据
  /// 返回 [Future<ProcessedImageData>] 优化后的图像数据和元数据
  /// 抛出 [ArgumentError] 如果imageData为空
  /// 抛出 [ImageProcessingException] 如果处理失败
  Future<ProcessedImageData> optimize(Uint8List imageData);

  /// 获取图像尺寸
  ///
  /// 参数 [imageData] 图像数据
  /// 返回 [Size] 图像尺寸
  /// 抛出 [ArgumentError] 如果imageData为空
  /// 抛出 [ImageProcessingException] 如果无法解析
  Size getImageSize(Uint8List imageData);
}
```

**数据结构**:

```dart
/// 图像处理步骤
enum ImageProcessStep {
  crop,
  grayscale,
  histogramEqualize,
  waveletDenoise,
  compress,
}

/// 压缩格式
enum CompressionFormat {
  webp,
  jpeg,
  png,
}

/// 处理后的图像数据
class ProcessedImageData {
  final Uint8List data;
  final int width;
  final int height;
  final int originalSize;
  final int compressedSize;
  final double compressionRatio;
  final Duration processingTime;
  final List<ImageProcessStep> appliedSteps;
}

/// 图像尺寸
class Size {
  final int width;
  final int height;

  const Size({required this.width, required this.height});
}
```

**错误码**:

| 错误码 | 消息 | 描述 |
|--------|------|------|
| `IMAGE_INVALID_DATA` | Image data cannot be null | 图像数据不能为null |
| `IMAGE_INVALID_QUALITY` | Quality must be between 0 and 100 | 质量级别必须在0-100范围内 |
| `IMAGE_INVALID_SIZE` | Dimension must be between 100 and 8192 | 尺寸必须在100-8192范围内 |
| `IMAGE_PROCESSING_FAILED` | Image processing failed | 图像处理失败 |

---

### 4. IPerformanceMonitor

**描述**: 性能监控接口, 定义性能指标追踪和告警契约。

**方法定义**:

```dart
/// 性能监控接口
abstract class IPerformanceMonitor {
  /// 获取指标列表
  List<Metric> get metrics;

  /// 获取性能基线
  MetricBaseline? get baseline;

  /// 获取告警列表
  List<Alert> get alerts;

  /// 获取采样率
  Duration get samplingRate;

  /// 获取监控运行状态
  bool get isRunning;

  /// 开始监控
  ///
  /// 参数 [samplingRate] 采样间隔, 默认1秒
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [StateError] 如果监控已在运行
  Future<void> startMonitoring({Duration? samplingRate});

  /// 停止监控
  ///
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [StateError] 如果监控未运行
  Future<void> stopMonitoring();

  /// 记录指标
  ///
  /// 参数 [name] 指标名称, 不能为空
  /// 参数 [value] 指标值
  /// 参数 [unit] 单位, 不能为空
  /// 参数 [tags] 标签, 可选
  /// 抛出 [ArgumentError] 如果name或unit为空
  /// 抛出 [StateError] 如果监控未运行
  void recordMetric(String name, double value, String unit,
                    {Map<String, dynamic>? tags});

  /// 获取指标列表
  ///
  /// 参数 [name] 指标名称, 可选
  /// 参数 [start] 开始时间, 可选
  /// 参数 [end] 结束时间, 可选
  /// 返回 [List<Metric>] 指标列表
  List<Metric> getMetrics({String? name, DateTime? start, DateTime? end});

  /// 设置性能基线
  ///
  /// 参数 [baseline] 性能基线, 不能为null
  /// 抛出 [ArgumentError] 如果baseline为null
  void setBaseline(MetricBaseline baseline);

  /// 对比基线
  ///
  /// 返回 [BaselineComparisonResult] 对比结果
  /// 抛出 [StateError] 如果未设置基线
  BaselineComparisonResult compareBaseline();

  /// 生成性能报告
  ///
  /// 参数 [range] 时间范围, 可选
  /// 返回 [PerformanceReport] 性能报告
  /// 抛出 [StateError] 如果没有指标数据
  PerformanceReport generateReport({DateTimeRange? range});

  /// 检查告警
  ///
  /// 返回 [List<Alert>] 新触发的告警列表
  List<Alert> checkAlerts();

  /// 清除指标
  ///
  /// 参数 [before] 清除指定时间之前的指标, 可选
  /// 返回 [int] 清除的指标数量
  int clearMetrics({DateTime? before});
}
```

**数据结构**:

```dart
/// 性能指标
class Metric {
  final String name;
  final double value;
  final DateTime timestamp;
  final String unit;
  final Map<String, dynamic>? tags;

  const Metric({
    required this.name,
    required this.value,
    required this.timestamp,
    required this.unit,
    this.tags,
  });
}

/// 性能基线
class MetricBaseline {
  final String name;
  final Map<String, BaselineValue> values;
  final DateTime createdAt;
  final Map<String, double> thresholds;
  final String? description;

  BaselineValue getBaseline(String metricName) {
    return values[metricName]!;
  }
}

/// 基线值
class BaselineValue {
  final double min;
  final double max;
  final double avg;
  final double stdDev;

  const BaselineValue({
    required this.min,
    required this.max,
    required this.avg,
    required this.stdDev,
  });
}

/// 告警
class Alert {
  final String id;
  final String metricName;
  final AlertSeverity severity;
  final String message;
  final double currentValue;
  final double threshold;
  final DateTime triggeredAt;
  final AlertStatus status;
  final Map<String, dynamic>? context;

  void acknowledge();
  void resolve();
}

/// 告警严重程度
enum AlertSeverity {
  info,
  warning,
  error,
  critical,
}

/// 告警状态
enum AlertStatus {
  active,
  acknowledged,
  resolved,
}

/// 性能报告
class PerformanceReport {
  final DateTimeRange range;
  final Map<String, MetricSummary> summaries;
  final List<Alert> triggeredAlerts;
  final BaselineComparisonResult baselineComparison;
  final String? notes;
}

/// 指标汇总
class MetricSummary {
  final String name;
  final double min;
  final double max;
  final double avg;
  final double median;
  final double stdDev;
  final int sampleCount;
}

/// 基线对比结果
class BaselineComparisonResult {
  final bool isWithinBaseline;
  final Map<String, MetricComparison> comparisons;
  final List<String> regressions;
  final List<String> improvements;
}

/// 指标对比
class MetricComparison {
  final double current;
  final double baseline;
  final double deviation;
  final bool isWithinThreshold;
  final String? message;
}

/// 时间范围
class DateTimeRange {
  final DateTime start;
  final DateTime end;

  const DateTimeRange({required this.start, required this.end});
}
```

**错误码**:

| 错误码 | 消息 | 描述 |
|--------|------|------|
| `PERF_MONITOR_ALREADY_RUNNING` | Performance monitor is already running | 监控已在运行 |
| `PERF_MONITOR_NOT_RUNNING` | Performance monitor is not running | 监控未运行 |
| `PERF_INVALID_METRIC` | Metric name or unit cannot be null | 指标名称或单位不能为null |
| `PERF_NO_BASELINE` | No baseline has been set | 未设置基线 |
| `PERF_NO_METRICS` | No metrics available | 没有指标数据 |

---

### 5. IAuditLogger

**描述**: 审计日志接口, 定义安全事件记录和查询契约。

**方法定义**:

```dart
/// 审计日志接口
abstract class IAuditLogger {
  /// 获取存储路径
  String get storagePath;

  /// 获取最大事件数量
  int get maxSize;

  /// 获取保留天数
  int get retentionDays;

  /// 记录事件
  ///
  /// 参数 [event] 审计事件, 不能为null
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果event为null
  /// 抛出 [AuditLogFullException] 如果日志已满
  Future<void> logEvent(AuditEvent event);

  /// 批量记录事件
  ///
  /// 参数 [events] 审计事件列表, 不能为空
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果events为空
  /// 抛出 [AuditLogFullException] 如果日志已满
  Future<void> logEventBatch(List<AuditEvent> events);

  /// 获取事件列表
  ///
  /// 参数 [start] 开始时间, 可选
  /// 参数 [end] 结束时间, 可选
  /// 参数 [eventType] 事件类型, 可选
  /// 参数 [userId] 用户ID, 可选
  /// 参数 [limit] 限制数量, 默认100
  /// 参数 [offset] 偏移量, 默认0
  /// 返回 [Future<List<AuditEvent>>] 事件列表
  Future<List<AuditEvent>> getEvents({
    DateTime? start,
    DateTime? end,
    String? eventType,
    String? userId,
    int limit = 100,
    int offset = 0,
  });

  /// 搜索事件
  ///
  /// 参数 [query] 搜索查询, 不能为空
  /// 返回 [Future<List<AuditEvent>>] 匹配的事件列表
  /// 抛出 [ArgumentError] 如果query为空
  Future<List<AuditEvent>> searchEvents(String query);

  /// 导出日志
  ///
  /// 参数 [outputPath] 输出路径, 不能为空
  /// 参数 [format] 导出格式, 默认JSON
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果outputPath为空
  /// 抛出 [FileSystemException] 如果导出失败
  Future<void> exportLog(String outputPath, {ExportFormat? format});

  /// 清空日志
  ///
  /// 参数 [before] 清除指定时间之前的事件, 可选
  /// 返回 [Future<void>] 异步操作
  Future<void> clearLog({DateTime? before});

  /// 获取统计信息
  ///
  /// 参数 [range] 时间范围, 可选
  /// 返回 [AuditStats] 统计信息
  AuditStats getStats({DateTimeRange? range});

  /// 获取事件数量
  ///
  /// 参数 [eventType] 事件类型, 可选
  /// 返回 [Future<int>] 事件数量
  Future<int> getCount({String? eventType});
}
```

**数据结构**:

```dart
/// 审计事件
class AuditEvent {
  final String id; // UUID
  final DateTime timestamp;
  final String eventType;
  final String userId;
  final String action;
  final String? resource;
  final Map<String, dynamic>? context;
  final AuditEventStatus status;
  final String? errorMessage;

  const AuditEvent({
    required this.id,
    required this.timestamp,
    required this.eventType,
    required this.userId,
    required this.action,
    this.resource,
    this.context,
    required this.status,
    this.errorMessage,
  });
}

/// 事件类型
enum AuditEventType {
  authentication,
  authorization,
  dataAccess,
  dataModification,
  configChange,
  securityViolation,
  apiKeyChange,
  permissionChange,
}

/// 事件状态
enum AuditEventStatus {
  success,
  failure,
  pending,
}

/// 统计信息
class AuditStats {
  final int totalEvents;
  final Map<String, int> eventsByType;
  final Map<String, int> eventsByUser;
  final int successCount;
  final int failureCount;
  final DateTimeRange timeRange;
}

/// 导出格式
enum ExportFormat {
  json,
  csv,
  xml,
}
```

**错误码**:

| 错误码 | 消息 | 描述 |
|--------|------|------|
| `AUDIT_INVALID_EVENT` | Audit event cannot be null | 审计事件不能为null |
| `AUDIT_LOG_FULL` | Audit log is full | 审计日志已满 |
| `AUDIT_INVALID_QUERY` | Query cannot be empty | 查询不能为空 |
| `AUDIT_EXPORT_FAILED` | Failed to export audit log | 导出失败 |

---

### 6. ISecurityService

**描述**: 安全服务接口, 定义数据加密/解密、脱敏、验证契约。

**方法定义**:

```dart
/// 安全服务接口
abstract class ISecurityService {
  /// 获取加密密钥
  String get encryptKey;

  /// 获取密钥轮换周期(天)
  int get keyRotationDays;

  /// 获取是否启用密钥轮换
  bool get enableKeyRotation;

  /// 加密数据
  ///
  /// 参数 [plaintext] 明文, 不能为空
  /// 参数 [key] 加密密钥, 可选, 默认使用默认密钥
  /// 返回 [String] 密文
  /// 抛出 [ArgumentError] 如果plaintext为空
  /// 抛出 [SecurityException] 如果加密失败
  String encrypt(String plaintext, {String? key});

  /// 解密数据
  ///
  /// 参数 [ciphertext] 密文, 不能为空
  /// 参数 [key] 解密密钥, 可选, 默认使用默认密钥
  /// 返回 [String] 明文
  /// 抛出 [ArgumentError] 如果ciphertext为空
  /// 抛出 [SecurityException] 如果解密失败或密钥错误
  String decrypt(String ciphertext, {String? key});

  /// 脱敏敏感信息
  ///
  /// 参数 [data] 原始数据, 不能为空
  /// 参数 [patterns] 脱敏模式, 可选, 默认使用内置模式
  /// 返回 [String] 脱敏后的数据
  /// 抛出 [ArgumentError] 如果data为空
  String maskSensitive(String data, {List<String>? patterns});

  /// 验证API密钥
  ///
  /// 参数 [apiKey] API密钥, 不能为空
  /// 返回 [ValidationResult] 验证结果
  /// 抛出 [ArgumentError] 如果apiKey为空
  ValidationResult validateApiKey(String apiKey);

  /// 验证输入
  ///
  /// 参数 [input] 输入数据, 不能为空
  /// 参数 [rule] 验证规则, 不能为null
  /// 返回 [ValidationResult] 验证结果
  /// 抛出 [ArgumentError] 如果input为空或rule为null
  ValidationResult validateInput(String input, ValidationRule rule);

  /// 轮换密钥
  ///
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [SecurityException] 如果轮换失败
  Future<void> rotateKey();

  /// 审计操作
  ///
  /// 参数 [action] 操作名称, 不能为空
  /// 参数 [context] 上下文信息, 可选
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果action为空
  Future<void> auditOperation(String action, Map<String, dynamic>? context);

  /// 生成随机密钥
  ///
  /// 返回 [String] 随机密钥(Base64编码)
  String generateKey();

  /// 验证密钥格式
  ///
  /// 参数 [key] 密钥, 不能为空
  /// 返回 [bool] 是否有效
  /// 抛出 [ArgumentError] 如果key为空
  bool validateKeyFormat(String key);
}
```

**数据结构**:

```dart
/// 加密算法
enum EncryptionMethod {
  aes256Cbc,
  aes256Gcm,
  aes256Ecb,
}

/// 验证规则
class ValidationRule {
  final String name;
  final String pattern;
  final String? errorMessage;
  final int? minLength;
  final int? maxLength;

  const ValidationRule({
    required this.name,
    required this.pattern,
    this.errorMessage,
    this.minLength,
    this.maxLength,
  });
}

/// 验证结果
class ValidationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;
  final Map<String, dynamic>? metadata;

  const ValidationResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
    this.metadata,
  });
}

/// 密钥强度
enum ApiKeyStrength {
  weak,
  medium,
  strong,
}
```

**错误码**:

| 错误码 | 消息 | 描述 |
|--------|------|------|
| `SECURITY_INVALID_INPUT` | Input cannot be null | 输入不能为null |
| `SECURITY_ENCRYPTION_FAILED` | Encryption failed | 加密失败 |
| `SECURITY_DECRYPTION_FAILED` | Decryption failed or invalid key | 解密失败或密钥无效 |
| `SECURITY_KEY_ROTATION_FAILED` | Key rotation failed | 密钥轮换失败 |
| `SECURITY_INVALID_KEY_FORMAT` | Invalid key format | 密钥格式无效 |

---

### 7. ICICDPipeline

**描述**: CI/CD流水线接口, 定义自动化构建、测试、部署契约。

**方法定义**:

```dart
/// CI/CD流水线接口
abstract class ICICDPipeline {
  /// 获取流水线状态
  PipelineStatus get status;

  /// 获取最大重试次数
  int get maxRetries;

  /// 获取超时时间
  Duration get timeout;

  /// 获取Webhook URL
  String? get webhookUrl;

  /// 添加阶段
  ///
  /// 参数 [stage] 阶段, 不能为null
  /// 抛出 [ArgumentError] 如果stage为null或名称重复
  void addStage(Stage stage);

  /// 移除阶段
  ///
  /// 参数 [stageName] 阶段名称, 不能为空
  /// 抛出 [ArgumentError] 如果stageName为空或阶段不存在
  /// 抛出 [StateError] 如果流水线正在运行
  void removeStage(String stageName);

  /// 获取阶段
  ///
  /// 参数 [stageName] 阶段名称
  /// 返回 [Stage?] 阶段, 不存在返回null
  /// 抛出 [ArgumentError] 如果stageName为空
  Stage? getStage(String stageName);

  /// 执行流水线
  ///
  /// 返回 [Future<PipelineResult>] 执行结果
  /// 抛出 [StateError] 如果流水线已在运行
  /// 抛出 [PipelineException] 如果执行失败
  Future<PipelineResult> execute();

  /// 获取流水线状态
  ///
  /// 返回 [PipelineStatus] 当前状态
  PipelineStatus getStatus();

  /// 取消流水线
  ///
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [StateError] 如果流水线未运行
  Future<void> cancel();

  /// 获取流水线报告
  ///
  /// 返回 [PipelineReport] 流水线报告
  /// 抛出 [StateError] 如果流水线未完成
  PipelineReport getReport();

  /// 重试失败的阶段
  ///
  /// 参数 [stageNames] 阶段名称列表, 可选, 默认重试所有失败阶段
  /// 返回 [Future<PipelineResult>] 重试结果
  /// 抛出 [StateError] 如果流水线未完成
  Future<PipelineResult> retry({List<String>? stageNames});

  /// 获取执行日志
  ///
  /// 返回 [List<PipelineLogEntry>] 执行日志
  List<PipelineLogEntry> getExecutionLogs();
}
```

**数据结构**:

```dart
/// 流水线状态
enum PipelineStatus {
  pending,
  running,
  succeeded,
  failed,
  cancelled,
  timeout,
}

/// 阶段
class Stage {
  final String name;
  final List<Job> jobs;
  final StageExecutionStrategy strategy;
  final Duration? timeout;
  final List<String> dependsOn;
  final bool continueOnError;

  const Stage({
    required this.name,
    required this.jobs,
    required this.strategy,
    this.timeout,
    this.dependsOn = const [],
    this.continueOnError = false,
  });
}

/// 任务
class Job {
  final String name;
  final String command;
  final Map<String, String> env;
  final List<Artifact> artifacts;
  final int? timeout;
  final int retries;

  const Job({
    required this.name,
    required this.command,
    this.env = const {},
    this.artifacts = const [],
    this.timeout,
    this.retries = 0,
  });
}

/// 产出物
class Artifact {
  final String name;
  final String path;
  final ArtifactType type;

  const Artifact({
    required this.name,
    required this.path,
    required this.type,
  });
}

/// 阶段执行策略
enum StageExecutionStrategy {
  sequential,
  parallel,
  matrix,
}

/// 产出物类型
enum ArtifactType {
  report,
  binary,
  log,
  coverage,
  documentation,
}

/// 流水线结果
class PipelineResult {
  final PipelineStatus status;
  final List<StageResult> stageResults;
  final Duration duration;
  final String? errorMessage;
  final List<Artifact> artifacts;
}

/// 阶段结果
class StageResult {
  final String stageName;
  final StageStatus status;
  final List<JobResult> jobResults;
  final Duration duration;
  final String? errorMessage;
}

/// 阶段状态
enum StageStatus {
  pending,
  running,
  succeeded,
  failed,
  skipped,
}

/// 任务结果
class JobResult {
  final String jobName;
  final JobStatus status;
  final Duration duration;
  final String? output;
  final String? errorMessage;
}

/// 任务状态
enum JobStatus {
  pending,
  running,
  succeeded,
  failed,
}

/// 流水线报告
class PipelineReport {
  final String pipelineId;
  final PipelineStatus status;
  final DateTimeRange executionTime;
  final List<StageReport> stageReports;
  final Map<String, dynamic> metadata;
  final String summary;
}

/// 阶段报告
class StageReport {
  final String stageName;
  final StageStatus status;
  final Duration duration;
  final List<JobReport> jobReports;
  final String? notes;
}

/// 任务报告
class JobReport {
  final String jobName;
  final JobStatus status;
  final Duration duration;
  final List<Artifact> artifacts;
  final String? logs;
  final String? errorMessage;
}

/// 流水线日志条目
class PipelineLogEntry {
  final DateTime timestamp;
  final String level;
  final String message;
  final String? stageName;
  final String? jobName;
  final Map<String, dynamic>? context;
}
```

**错误码**:

| 错误码 | 消息 | 描述 |
|--------|------|------|
| `PIPELINE_ALREADY_RUNNING` | Pipeline is already running | 流水线已在运行 |
| `PIPELINE_NOT_RUNNING` | Pipeline is not running | 流水线未运行 |
| `PIPELINE_STAGE_NOT_FOUND` | Stage not found | 阶段不存在 |
| `PIPELINE_STAGE_DUPLICATE` | Stage with this name already exists | 阶段名称重复 |
| `PIPELINE_EXECUTION_FAILED` | Pipeline execution failed | 流水线执行失败 |
| `PIPELINE_CYCLE_DEPENDENCY` | Circular dependency detected in stages | 检测到循环依赖 |

---

### 8. IErrorReporter

**描述**: 错误上报接口, 定义错误和崩溃上报契约。

**方法定义**:

```dart
/// 错误上报接口
abstract class IErrorReporter {
  /// 获取Sentry DSN
  String get sentryDSN;

  /// 获取环境名称
  String get environment;

  /// 获取标签
  Map<String, String> get tags;

  /// 获取是否启用
  bool get enabled;

  /// 获取采样率
  double get sampleRate;

  /// 设置是否启用
  ///
  /// 参数 [enabled] 是否启用
  void setEnabled(bool enabled);

  /// 设置采样率
  ///
  /// 参数 [rate] 采样率(0.0-1.0)
  /// 抛出 [ArgumentError] 如果rate不在0.0-1.0范围内
  void setSampleRate(double rate);

  /// 上报错误
  ///
  /// 参数 [error] 错误对象, 不能为null
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [context] 上下文信息, 可选
  /// 抛出 [ArgumentError] 如果error为null
  /// 抛出 [ErrorReporterException] 如果上报失败
  void reportError(Object error, StackTrace? stackTrace,
                    {Map<String, dynamic>? context});

  /// 上报消息
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [level] 日志级别, 默认INFO
  /// 参数 [context] 上下文信息, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void reportMessage(String message,
                      {SentryLevel level = SentryLevel.info,
                       Map<String, dynamic>? context});

  /// 捕获异常
  ///
  /// 参数 [exception] 异常对象, 不能为null
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [context] 上下文信息, 可选
  /// 抛出 [ArgumentError] 如果exception为null
  /// 抛出 [ErrorReporterException] 如果捕获失败
  void captureException(dynamic exception,
                        {StackTrace? stackTrace,
                         Map<String, dynamic>? context});

  /// 设置用户上下文
  ///
  /// 参数 [user] 用户上下文, 不能为null
  /// 抛出 [ArgumentError] 如果user为null
  void setUser(UserContext user);

  /// 清除用户上下文
  void clearUser();

  /// 添加面包屑
  ///
  /// 参数 [breadcrumb] 面包屑, 不能为null
  /// 抛出 [ArgumentError] 如果breadcrumb为null
  void addBreadcrumb(Breadcrumb breadcrumb);

  /// 清除面包屑
  void clearBreadcrumbs();

  /// 设置上下文
  ///
  /// 参数 [key] 键, 不能为空
  /// 参数 [value] 值, 不能为null
  /// 抛出 [ArgumentError] 如果key或value为null
  void setContext(String key, Map<String, dynamic> value);

  /// 清除指定上下文
  ///
  /// 参数 [key] 键, 不能为空
  /// 抛出 [ArgumentError] 如果key为空
  void clearContext(String key);

  /// 清除所有上下文
  void clearContexts();
}
```

**数据结构**:

```dart
/// 用户上下文
class UserContext {
  final String id;
  final String? username;
  final String? email;
  final Map<String, dynamic>? extra;

  const UserContext({
    required this.id,
    this.username,
    this.email,
    this.extra,
  });
}

/// 面包屑
class Breadcrumb {
  final String message;
  final BreadcrumbCategory category;
  final BreadcrumbLevel level;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  Breadcrumb({
    required this.message,
    required this.category,
    this.level = BreadcrumbLevel.info,
    DateTime? timestamp,
    this.data,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// 面包屑类别
enum BreadcrumbCategory {
  user,
  http,
  navigation,
  error,
  custom,
}

/// 面包屑级别
enum BreadcrumbLevel {
  debug,
  info,
  warning,
  error,
}

/// Sentry级别
enum SentryLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}
```

**错误码**:

| 错误码 | 消息 | 描述 |
|--------|------|------|
| `ERROR_REPORTER_INVALID_INPUT` | Input cannot be null | 输入不能为null |
| `ERROR_REPORTER_SAMPLE_RATE` | Sample rate must be between 0.0 and 1.0 | 采样率必须在0.0-1.0范围内 |
| `ERROR_REPORTER_DISABLED` | Error reporter is disabled | 错误上报已禁用 |
| `ERROR_REPORTER_SEND_FAILED` | Failed to send error report | 发送失败 |

---

### 9. IStructuredLogger

**描述**: 结构化日志接口, 定义日志记录、搜索、过滤契约。

**方法定义**:

```dart
/// 结构化日志接口
abstract class IStructuredLogger {
  /// 获取最小日志级别
  LogLevel get minLevel;

  /// 获取日志格式
  LogFormat get format;

  /// 获取是否启用远程上报
  bool get enableRemote;

  /// 获取缓冲区大小
  int get bufferSize;

  /// 设置最小日志级别
  ///
  /// 参数 [level] 日志级别, 不能为null
  /// 抛出 [ArgumentError] 如果level为null
  void setLevel(LogLevel level);

  /// 设置日志格式
  ///
  /// 参数 [format] 日志格式, 不能为null
  /// 抛出 [ArgumentError] 如果format为null
  void setFormat(LogFormat format);

  /// 设置是否启用远程上报
  ///
  /// 参数 [enabled] 是否启用
  void setRemoteEnabled(bool enabled);

  /// 记录调试日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void debug(String message, {Map<String, dynamic>? context,
                             StackTrace? stackTrace,
                             Map<String, String>? tags});

  /// 记录信息日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void info(String message, {Map<String, dynamic>? context,
                            StackTrace? stackTrace,
                            Map<String, String>? tags});

  /// 记录警告日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void warn(String message, {Map<String, dynamic>? context,
                            StackTrace? stackTrace,
                            Map<String, String>? tags});

  /// 记录错误日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 参数 [error] 错误对象, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void error(String message, {Map<String, dynamic>? context,
                             StackTrace? stackTrace,
                             Map<String, String>? tags,
                             Object? error});

  /// 记录致命错误日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 参数 [error] 错误对象, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void fatal(String message, {Map<String, dynamic>? context,
                             StackTrace? stackTrace,
                             Map<String, String>? tags,
                             Object? error});

  /// 搜索日志
  ///
  /// 参数 [filter] 过滤器, 不能为null
  /// 返回 [List<LogEntry>] 日志条目列表
  /// 抛出 [ArgumentError] 如果filter为null
  List<LogEntry> search(LogFilter filter);

  /// 清空日志
  ///
  /// 参数 [before] 清除指定时间之前的日志, 可选
  /// 返回 [int] 清除的日志条目数
  int clear({DateTime? before});

  /// 获取日志条目数量
  ///
  /// 参数 [filter] 过滤器, 可选
  /// 返回 [int] 日志条目数量
  int getCount({LogFilter? filter});

  /// 导出日志
  ///
  /// 参数 [outputPath] 输出路径, 不能为空
  /// 参数 [format] 导出格式, 默认JSON
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果outputPath为空
  /// 抛出 [FileSystemException] 如果导出失败
  Future<void> exportLog(String outputPath, {LogExportFormat? format});
}
```

**数据结构**:

```dart
/// 日志级别
enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

/// 日志格式
enum LogFormat {
  text,
  json,
  pretty,
}

/// 日志输出目标
enum LogOutput {
  console,
  file,
  remote,
  database,
}

/// 日志条目
class LogEntry {
  final String id; // UUID
  final DateTime timestamp;
  final LogLevel level;
  final String message;
  final String? loggerName;
  final Map<String, dynamic>? context;
  final StackTrace? stackTrace;
  final Map<String, String>? tags;

  const LogEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.message,
    this.loggerName,
    this.context,
    this.stackTrace,
    this.tags,
  });
}

/// 日志过滤器
class LogFilter {
  final LogLevel? minLevel;
  final LogLevel? maxLevel;
  final String? loggerName;
  final DateTime? start;
  final DateTime? end;
  final Map<String, String>? tags;
  final String? messagePattern; // 正则表达式

  const LogFilter({
    this.minLevel,
    this.maxLevel,
    this.loggerName,
    this.start,
    this.end,
    this.tags,
    this.messagePattern,
  });
}

/// 日志导出格式
enum LogExportFormat {
  json,
  csv,
  text,
}
```

**错误码**:

| 错误码 | 消息 | 描述 |
|--------|------|------|
| `LOG_INVALID_MESSAGE` | Log message cannot be empty | 日志消息不能为空 |
| `LOG_INVALID_FILTER` | Filter cannot be null | 过滤器不能为null |
| `LOG_INVALID_LEVEL` | Log level cannot be null | 日志级别不能为null |
| `LOG_EXPORT_FAILED` | Failed to export log | 导出失败 |

---

## Error Handling Convention

### 错误分类

| 类别 | 描述 | 异常类型 |
|------|------|----------|
| 参数错误 | 参数为空或格式错误 | `ArgumentError` |
| 状态错误 | 对象状态不允许操作 | `StateError` |
| 业务错误 | 业务逻辑异常 | `*Exception` |
| IO错误 | 文件或网络IO异常 | `FileSystemException`, `SocketException` |
| 安全错误 | 加密或解密失败 | `SecurityException` |

### 错误上报策略

1. **FATAL级别**: 立即上报, 最高优先级
2. **ERROR级别**: 上报, 高优先级
3. **WARNING级别**: 记录日志, 不上报
4. **INFO及以下**: 不上报

### 错误码规范

错误码格式: `{模块}_{错误类型}_{具体错误}`

示例:
- `CACHE_INVALID_KEY` - 缓存模块, 参数错误, 键无效
- `PERF_MONITOR_ALREADY_RUNNING` - 性能监控模块, 状态错误, 已在运行

---

## Versioning Policy

### 接口版本控制

1. **主版本号变更**:
   - 删除方法
   - 修改方法签名
   - 修改返回值类型
   - 修改错误码

2. **次版本号变更**:
   - 新增方法
   - 新增可选参数
   - 新增错误码

3. **修订号变更**:
   - 修复bug
   - 优化性能
   - 更新文档

### 向后兼容性

- 主版本号变更不保证向后兼容
- 次版本号变更保证向后兼容
- 修订号变更保证向后兼容

---

## Testing Requirements

### 接口测试

每个接口实现必须提供:
1. 单元测试 - 测试所有方法
2. 边界测试 - 测试参数边界
3. 错误测试 - 测试所有错误情况
4. 集成测试 - 测试接口交互

### Mock测试

每个接口必须提供Mock实现用于测试:
- 便于单元测试
- 隔离外部依赖
- 加快测试速度

---

**Document Version**: 1.0.0
**Last Updated**: 2026-01-10
**Next Review**: After Phase 1 completion
