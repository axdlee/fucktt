# Data Model Design

**Feature**: Project Optimization Blueprint (001-project-optimization-blueprint)
**Version**: 1.0.0
**Status**: Design Phase
**Created**: 2026-01-10

---

## Overview

本文档定义项目优化蓝图所需的核心数据模型，包括架构重构、性能优化、质量保障、安全性增强、可观测性提升和技术债务清理等各个领域的实体及其关系。

**设计原则**:
- 遵循SOLID原则，确保单一职责、开闭原则、里氏替换、接口隔离、依赖倒置
- 支持领域驱动设计(DDD)，实体代表业务概念
- 确保数据完整性和一致性
- 支持高效查询和缓存策略
- 易于测试和维护

---

## Entity Relationship Diagram (ERD)

```
┌──────────────────┐       ┌──────────────────┐       ┌──────────────────┐
│   ProviderBase   │       │   CacheManager   │       │  ImageProcessor  │
│   (Abstract)     │       │                  │       │                  │
├──────────────────┤       ├──────────────────┤       ├──────────────────┤
│ - id: String     │       │ - maxSize: int   │       │ - pipelineSteps  │
│ - isLoading: bool│       │ - currentSize:   │       │ - compressionFmt│
│ - error: String? │       │   int            │       │ - qualityLevel   │
│ - data: T?       │       │ - hitCount: int  │       │                  │
├──────────────────┤       │ - missCount: int │       ├──────────────────┤
│ + setLoading()   │       ├──────────────────┤       │ + preprocess()   │
│ + setError()     │       │ + put(key,val)   │       │ + compress()     │
│ + clearError()   │       │ + get(key): T?   │       │ + optimize()     │
│ + dispose()      │       │ + remove(key)    │       │ + clearCache()   │
└──────────────────┘       │ + clear()        │       └──────────────────┘
         │                 │ + getStats()     │               │
         │                 └──────────────────┘               │
         │                         │                         │
         │                         │                         │
         │                         │                         │
┌──────────────────┐       ┌──────────────────┐       ┌──────────────────┐
│  Performance     │       │   AuditLogger    │       │ SecurityService  │
│  Monitor         │       │                  │       │                  │
├──────────────────┤       ├──────────────────┤       ├──────────────────┤
│ - metrics: List  │       │ - events: List   │       │ - encryptKey:    │
│   <Metric>       │       │   <AuditEvent>   │       │   String         │
│ - baseline:      │       │ - storagePath:   │       │ - cipher: Cipher │
│   MetricBaseline │       │   String         │       │ - logger:        │
│ - alerts: List   │       ├──────────────────┤       │   StructuredLogger
│   <Alert>        │       │ + logEvent()     │       ├──────────────────┤
├──────────────────┤       │ + getEvents()    │       │ + encrypt()      │
│ + startMonitor() │       │ + exportLog()    │       │ + decrypt()      │
│ + stopMonitor()  │       │ + clearLog()     │       │ + maskSensitive()│
│ + getMetrics()   │       │ + searchEvents() │       │ + validateKey()  │
│ + generateReport()│      └──────────────────┘       │ + rotateKey()     │
│ + compareBaseline()│                                 + auditOperation()
└──────────────────┘                                 └──────────────────┘
         │                                                    │
         │                                                    │
         │                                                    │
┌──────────────────┐                             ┌──────────────────┐
│  CICDPipeline    │                             │   ErrorReporter  │
│                  │                             │                  │
├──────────────────┤                             ├──────────────────┤
│ - stages: List   │                             │ - sentryDSN:     │
│   <Stage>        │                             │   String         │
│ - context:       │                             │ - environment:   │
│   PipelineContext│                             │   String         │
│ - status:        │                             │ - tags: Map      │
│   PipelineStatus │                             │   <String,String>│
├──────────────────┤                             ├──────────────────┤
│ + addStage()     │                             │ + reportError()  │
│ + execute()      │                             │ + reportMessage()│
│ + getStatus()    │                             │ + captureException()
│ + cancel()       │                             │ + setContext()   │
│ + getReport()    │                             │ + setUser()      │
└──────────────────┘                             └──────────────────┘
                                                         │
                                                         │
                                                         │
                                              ┌──────────────────┐
                                              │ StructuredLogger │
                                              │                  │
                                              ├──────────────────┤
                                              │ - minLevel:      │
                                              │   LogLevel       │
                                              │ - outputs: List  │
                                              │   <LogOutput>    │
                                              ├──────────────────┤
                                              │ + debug()        │
                                              │ + info()         │
                                              │ + warn()         │
                                              │ + error()        │
                                              │ + setLevel()     │
                                              └──────────────────┘
```

---

## Core Entities

### 1. ProviderBase (Abstract Base Class)

**描述**: Provider基类，封装通用状态管理逻辑，为所有Provider子类提供统一的加载状态、错误处理和生命周期管理。

**继承关系**:
```
ProviderBase (Abstract)
    ├── AppProvider extends ProviderBase<AppState>
    ├── AIProvider extends ProviderBase<AIState>
    ├── ValuesProvider extends ProviderBase<ValuesState>
    └── ContentProvider extends ProviderBase<ContentState>
```

**字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| id | String | 是 | Provider唯一标识符 | 非空, 格式: `{type}_{name}` |
| isLoading | bool | 是 | 加载状态标志位 | true/false |
| error | String? | 否 | 错误信息 | 最大长度500字符 |
| data | T? | 否 | 泛型数据对象 | 通过子类定义具体类型 |
| lastUpdated | DateTime | 是 | 最后更新时间戳 | 不能早于创建时间 |
| isDisposed | bool | 是 | 释放状态标志位 | true/false |

**关系**:
- **一对多**: 一个ProviderBase可以有多个AuditEvent(当发生错误或状态变化时)
- **依赖**: ProviderBase依赖StructuredLogger记录日志

**方法**:

```dart
abstract class ProviderBase<T> {
  /// 设置加载状态
  void setLoading(bool loading);

  /// 设置错误信息
  void setError(String error);

  /// 清除错误信息
  void clearError();

  /// 更新数据
  void updateData(T data);

  /// 获取数据(异步加载)
  Future<void> fetchData();

  /// 释放资源
  void dispose();

  /// 获取状态快照
  ProviderSnapshot<T> getSnapshot();
}
```

**状态转换**:
```
Created → Loading → Success/Error → Disposed
                     ↘  Loading (retry)
```

**验证规则**:
- `isLoading`和`data`不能同时为true和null
- `error`不能为空字符串
- `dispose()`只能调用一次

---

### 2. CacheManager

**描述**: 缓存管理器，实现LRU(Least Recently Used)缓存策略，管理内存缓存和磁盘缓存，支持自动清理和统计。

**字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| maxSize | int | 是 | 缓存最大容量(字节) | 1MB-100MB, 默认50MB |
| currentSize | int | 是 | 当前使用容量 | 不能超过maxSize |
| hitCount | int | 是 | 缓存命中次数 | >=0 |
| missCount | int | 是 | 缓存未命中次数 | >=0 |
| memoryCache | LRUCache<String, CacheEntry> | 是 | 内存LRU缓存 | - |
| diskCachePath | String | 是 | 磁盘缓存目录路径 | 有效的文件系统路径 |
| compressionEnabled | bool | 是 | 是否启用压缩 | true/false |
| ttlSeconds | int | 是 | 缓存过期时间(秒) | 0表示永不过期 |

**CacheEntry字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| key | String | 是 | 缓存键 | 非空, 唯一 |
| value | dynamic | 是 | 缓存值 | - |
| size | int | 是 | 值的大小(字节) | >0 |
| createdAt | DateTime | 是 | 创建时间 | - |
| lastAccessed | DateTime | 是 | 最后访问时间 | - |
| accessCount | int | 是 | 访问次数 | >=1 |
| ttl | Duration? | 否 | 过期时间 | - |

**关系**:
- **组合**: CacheManager包含多个CacheEntry
- **依赖**: CacheManager依赖StructuredLogger记录缓存操作日志
- **依赖**: CacheManager依赖SecurityService加密敏感数据缓存

**方法**:

```dart
class CacheManager {
  /// 存入缓存
  Future<void> put(String key, dynamic value, {Duration? ttl});

  /// 获取缓存
  T? get<T>(String key);

  /// 移除缓存
  Future<void> remove(String key);

  /// 清空所有缓存
  Future<void> clear();

  /// 获取缓存统计
  CacheStats getStats();

  /// 清理过期缓存
  Future<void> cleanExpired();

  /// 清理最少使用的缓存
  Future<void> evictLRU(int count);

  /// 预热缓存
  Future<void> warmUp(List<String> keys);
}
```

**CacheStats数据结构**:

```dart
class CacheStats {
  final int hitCount;
  final int missCount;
  final double hitRate;      // hitCount / (hitCount + missCount)
  final int currentSize;
  final int maxSize;
  final int entryCount;
  final int evictedCount;
}
```

**验证规则**:
- `maxSize`必须在1MB-100MB范围内
- 当`currentSize + newSize > maxSize`时, 必须先清理旧缓存
- TTL为0时表示永不过期, 否则超过ttl后自动失效

---

### 3. ImageProcessor

**描述**: 图像处理器, 实现图像预处理流水线, 包括边缘裁切、灰度转换、直方图均衡、小波去噪、WebP压缩等功能。

**字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| pipelineSteps | List<ImageProcessStep> | 是 | 处理步骤列表 | 至少包含一个步骤 |
| compressionFormat | CompressionFormat | 是 | 压缩格式 | WebP, JPEG, PNG |
| qualityLevel | int | 是 | 质量级别(0-100) | 0-100 |
| maxDimension | int | 是 | 最大尺寸(像素) | 100-8192 |
| enableCropping | bool | 是 | 是否启用边缘裁切 | true/false |
| enableDenoising | bool | 是 | 是否启用去噪 | true/false |
| enableHistogramEq | bool | 是 | 是否启用直方图均衡 | true/false |

**ImageProcessStep枚举**:

| 步骤 | 描述 | 参数 |
|------|------|------|
| CROP | 边缘裁切 | `padding: int` |
| GRAYSCALE | 灰度转换 | - |
| HISTOGRAM_EQUALIZE | 直方图均衡 | - |
| WAVELET_DENOISE | 小波去噪 | `threshold: double` |
| COMPRESS | 压缩 | `quality: int`, `format: CompressionFormat` |

**CompressionFormat枚举**:
- `WebP` - WebP格式(推荐, 文件小)
- `JPEG` - JPEG格式(兼容性好)
- `PNG` - PNG格式(无损)

**关系**:
- **依赖**: ImageProcessor依赖CacheManager缓存处理结果
- **依赖**: ImageProcessor依赖StructuredLogger记录处理日志
- **依赖**: ImageProcessor依赖PerformanceMonitor记录处理性能

**方法**:

```dart
class ImageProcessor {
  /// 预处理图像
  Future<Uint8List> preprocess(Uint8List imageData);

  /// 裁切边缘
  Uint8List cropEdges(Uint8List image, {int padding = 10});

  /// 转换为灰度图
  Uint8List toGrayscale(Uint8List image);

  /// 直方图均衡
  Uint8List histogramEqualize(Uint8List image);

  /// 小波去噪
  Uint8List waveletDenoise(Uint8List image, {double threshold = 0.1});

  /// 压缩图像
  Future<Uint8List> compress(Uint8List image, int quality);

  /// 优化图像(执行完整流水线)
  Future<ProcessedImageData> optimize(Uint8List imageData);
}
```

**ProcessedImageData数据结构**:

```dart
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
```

**验证规则**:
- `qualityLevel`必须在0-100范围内
- `maxDimension`必须在100-8192范围内
- 处理后的图像数据不能为空
- 压缩后的文件大小必须小于原始文件大小(当质量<100时)

---

### 4. PerformanceMonitor

**描述**: 性能监控器, 追踪内存使用、帧率、OCR性能、生成性能报告, 检测性能退化并触发告警。

**字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| metrics | List<Metric> | 是 | 指标列表 | - |
| baseline | MetricBaseline | 是 | 性能基线 | 必须先设置基线 |
| alerts | List<Alert> | 是 | 告警列表 | - |
| samplingRate | Duration | 是 | 采样间隔 | 100ms-10s |
| isRunning | bool | 是 | 监控运行状态 | true/false |
| maxMetricsCount | int | 是 | 最大指标数量 | 100-10000 |

**Metric数据结构**:

```dart
class Metric {
  final String name;           // 指标名称 (e.g., "memory_usage", "fps")
  final double value;          // 指标值
  final DateTime timestamp;    // 采集时间
  final String unit;           // 单位 (e.g., "MB", "fps", "ms")
  final Map<String, dynamic>? tags;  // 标签 (e.g., {"device": "pixel5"})
}
```

**MetricBaseline数据结构**:

```dart
class MetricBaseline {
  final String name;                  // 基线名称
  final Map<String, BaselineValue> values;  // 基线值
  final DateTime createdAt;           // 创建时间
  final Map<String, double> thresholds;  // 告警阈值
  final String? description;          // 描述

  BaselineValue getBaseline(String metricName);
}
```

**Alert数据结构**:

```dart
class Alert {
  final String id;                    // 告警ID
  final String metricName;            // 关联的指标名称
  final AlertSeverity severity;        // 严重级别
  final String message;               // 告警消息
  final double currentValue;          // 当前值
  final double threshold;             // 阈值
  final DateTime triggeredAt;          // 触发时间
  final AlertStatus status;            // 状态
  final Map<String, dynamic>? context; // 上下文信息
}
```

**AlertSeverity枚举**:
- `INFO` - 信息
- `WARNING` - 警告
- `ERROR` - 错误
- `CRITICAL` - 严重

**AlertStatus枚举**:
- `ACTIVE` - 活跃
- `ACKNOWLEDGED` - 已确认
- `RESOLVED` - 已解决

**关系**:
- **组合**: PerformanceMonitor包含多个Metric、Alert
- **依赖**: PerformanceMonitor依赖StructuredLogger记录性能日志
- **依赖**: PerformanceMonitor依赖ErrorReporter上报严重错误

**方法**:

```dart
class PerformanceMonitor {
  /// 开始监控
  Future<void> startMonitoring({Duration? samplingRate});

  /// 停止监控
  Future<void> stopMonitoring();

  /// 记录指标
  void recordMetric(String name, double value, String unit,
                    {Map<String, dynamic>? tags});

  /// 获取指标列表
  List<Metric> getMetrics({String? name, DateTime? start, DateTime? end});

  /// 设置性能基线
  void setBaseline(MetricBaseline baseline);

  /// 对比基线
  BaselineComparisonResult compareBaseline();

  /// 生成性能报告
  PerformanceReport generateReport({DateTimeRange? range});

  /// 检查告警
  void checkAlerts();
}
```

**PerformanceReport数据结构**:

```dart
class PerformanceReport {
  final DateTimeRange range;
  final Map<String, MetricSummary> summaries;
  final List<Alert> triggeredAlerts;
  final BaselineComparisonResult baselineComparison;
  final String? notes;
}
```

**MetricSummary数据结构**:

```dart
class MetricSummary {
  final String name;
  final double min;
  final double max;
  final double avg;
  final double median;
  final double stdDev;
  final int sampleCount;
}
```

**BaselineComparisonResult数据结构**:

```dart
class BaselineComparisonResult {
  final bool isWithinBaseline;
  final Map<String, MetricComparison> comparisons;
  final List<String> regressions;  // 性能退化的指标
  final List<String> improvements; // 性能提升的指标
}
```

**验证规则**:
- `samplingRate`必须在100ms-10s范围内
- `maxMetricsCount`必须在100-10000范围内
- 基线必须先设置才能对比
- 告警阈值必须合理(不能为0或负数)

---

### 5. AuditLogger

**描述**: 审计日志记录器, 记录安全事件并持久化到Hive数据库, 支持查询、导出和脱敏。

**字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| events | List<AuditEvent> | 是 | 审计事件列表 | - |
| storagePath | String | 是 | 存储路径 | 有效的Hive数据库路径 |
| maxSize | int | 是 | 最大事件数量 | 1000-100000 |
| retentionDays | int | 是 | 保留天数 | 1-365 |
| enableExport | bool | 是 | 是否启用导出 | true/false |
| enableMasking | bool | 是 | 是否启用敏感信息脱敏 | true/false |

**AuditEvent数据结构**:

```dart
class AuditEvent {
  final String id;                      // 事件ID (UUID)
  final DateTime timestamp;             // 时间戳
  final String eventType;               // 事件类型
  final String userId;                  // 用户ID
  final String action;                  // 操作
  final String? resource;               // 操作的资源
  final Map<String, dynamic>? context;  // 上下文信息
  final AuditEventStatus status;         // 状态
  final String? errorMessage;           // 错误消息
}
```

**EventType枚举**:
- `AUTHENTICATION` - 身份验证
- `AUTHORIZATION` - 授权
- `DATA_ACCESS` - 数据访问
- `DATA_MODIFICATION` - 数据修改
- `CONFIG_CHANGE` - 配置变更
- `SECURITY_VIOLATION` - 安全违规
- `API_KEY_CHANGE` - API密钥变更
- `PERMISSION_CHANGE` - 权限变更

**AuditEventStatus枚举**:
- `SUCCESS` - 成功
- `FAILURE` - 失败
- `PENDING` - 待定

**关系**:
- **组合**: AuditLogger包含多个AuditEvent
- **依赖**: AuditLogger依赖Hive数据库持久化事件
- **依赖**: AuditLogger依赖SecurityService脱敏敏感信息

**方法**:

```dart
class AuditLogger {
  /// 记录事件
  Future<void> logEvent(AuditEvent event);

  /// 获取事件列表
  Future<List<AuditEvent>> getEvents({
    DateTime? start,
    DateTime? end,
    String? eventType,
    String? userId,
    int limit = 100,
    int offset = 0,
  });

  /// 搜索事件
  Future<List<AuditEvent>> searchEvents(String query);

  /// 导出日志
  Future<void> exportLog(String outputPath, {ExportFormat? format});

  /// 清空日志
  Future<void> clearLog({DateTime? before});

  /// 获取统计信息
  AuditStats getStats({DateTimeRange? range});
}
```

**AuditStats数据结构**:

```dart
class AuditStats {
  final int totalEvents;
  final Map<String, int> eventsByType;
  final Map<String, int> eventsByUser;
  final int successCount;
  final int failureCount;
  final DateTimeRange timeRange;
}
```

**ExportFormat枚举**:
- `JSON` - JSON格式
- `CSV` - CSV格式
- `XML` - XML格式

**验证规则**:
- `maxSize`必须在1000-100000范围内
- `retentionDays`必须在1-365范围内
- 过期事件必须自动清理
- 敏感信息(如API密钥、密码)必须脱敏后记录

---

### 6. SecurityService

**描述**: 安全服务, 实现数据加密/解密、数据脱敏、安全验证、审计日志, 使用AES-256算法保护敏感数据。

**字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| encryptKey | String | 是 | 加密密钥 | 32字节, Base64编码 |
| cipher | Cipher | 是 | 加密算法 | AES-256-CBC |
| logger | StructuredLogger | 是 | 日志记录器 | - |
| keyRotationDays | int | 是 | 密钥轮换周期(天) | 30-365 |
| enableKeyRotation | bool | 是 | 是否启用密钥轮换 | true/false |

**EncryptionMethod枚举**:
- `AES_256_CBC` - AES-256 CBC模式
- `AES_256_GCM` - AES-256 GCM模式(推荐)
- `AES_256_ECB` - AES-256 ECB模式

**ValidationRule数据结构**:

```dart
class ValidationRule {
  final String name;              // 规则名称
  final String pattern;           // 正则表达式
  final String? errorMessage;     // 错误消息
  final int? minLength;          // 最小长度
  final int? maxLength;          // 最大长度
}
```

**关系**:
- **依赖**: SecurityService依赖StructuredLogger记录安全日志
- **依赖**: SecurityService依赖AuditLogger记录安全事件

**方法**:

```dart
class SecurityService {
  /// 加密数据
  String encrypt(String plaintext, {String? key});

  /// 解密数据
  String decrypt(String ciphertext, {String? key});

  /// 脱敏敏感信息
  String maskSensitive(String data, {List<String>? patterns});

  /// 验证API密钥
  ValidationResult validateApiKey(String apiKey);

  /// 验证输入
  ValidationResult validateInput(String input, ValidationRule rule);

  /// 轮换密钥
  Future<void> rotateKey();

  /// 审计操作
  Future<void> auditOperation(String action, Map<String, dynamic>? context);
}
```

**ValidationResult数据结构**:

```dart
class ValidationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;
  final Map<String, dynamic>? metadata;
}
```

**ApiKeyStrength枚举**:
- `WEAK` - 弱密码
- `MEDIUM` - 中等强度
- `STRONG` - 强密码

**验证规则**:
- `encryptKey`必须是32字节(Base64编码后44字符)
- `keyRotationDays`必须在30-365范围内
- 敏感信息(如API密钥、密码)不能以明文记录到日志
- API密钥必须符合复杂度要求(至少16字符, 包含大小写字母、数字、特殊字符)

---

### 7. CICDPipeline

**描述**: CI/CD流水线, 自动化代码检查、测试、构建、部署, 支持并行执行、失败重试和报告生成。

**字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| stages | List<Stage> | 是 | 流水线阶段列表 | 至少包含一个阶段 |
| context | PipelineContext | 是 | 流水线上下文 | - |
| status | PipelineStatus | 是 | 流水线状态 | - |
| maxRetries | int | 是 | 最大重试次数 | 0-5 |
| timeout | Duration | 是 | 超时时间 | 5min-60min |
| webhookUrl | String? | 否 | Webhook通知URL | 有效的HTTP/HTTPS URL |

**Stage数据结构**:

```dart
class Stage {
  final String name;                    // 阶段名称
  final List<Job> jobs;                 // 任务列表
  final StageExecutionStrategy strategy; // 执行策略
  final Duration? timeout;               // 超时时间
  final List<String> dependsOn;         // 依赖的阶段
  final bool continueOnError;           // 失败后是否继续
}
```

**Job数据结构**:

```dart
class Job {
  final String name;              // 任务名称
  final String command;            // 执行命令
  final Map<String, String> env;  // 环境变量
  final List<Artifact> artifacts;  // 产出物
  final int? timeout;             // 超时时间(秒)
  final int retries;              // 重试次数
}
```

**Artifact数据结构**:

```dart
class Artifact {
  final String name;        // 产出物名称
  final String path;        // 文件路径
  final ArtifactType type;  // 产出物类型
}
```

**PipelineContext数据结构**:

```dart
class PipelineContext {
  final String pipelineId;              // 流水线ID
  final String branch;                  // 分支名称
  final String commitSha;               // 提交SHA
  final String author;                  // 提交作者
  final DateTime startedAt;            // 开始时间
  final DateTime? completedAt;         // 完成时间
  final Map<String, dynamic> metadata; // 元数据
}
```

**PipelineStatus枚举**:
- `PENDING` - 待执行
- `RUNNING` - 运行中
- `SUCCEEDED` - 成功
- `FAILED` - 失败
- `CANCELLED` - 已取消
- `TIMEOUT` - 超时

**StageExecutionStrategy枚举**:
- `SEQUENTIAL` - 串行执行
- `PARALLEL` - 并行执行
- `MATRIX` - 矩阵执行(多维度组合)

**ArtifactType枚举**:
- `REPORT` - 报告文件
- `BINARY` - 二进制文件
- `LOG` - 日志文件
- `COVERAGE` - 覆盖率报告
- `DOCUMENTATION` - 文档文件

**关系**:
- **组合**: CICDPipeline包含多个Stage, Stage包含多个Job
- **依赖**: CICDPipeline依赖StructuredLogger记录流水线日志
- **依赖**: CICDPipeline依赖ErrorReporter上报流水线错误

**方法**:

```dart
class CICDPipeline {
  /// 添加阶段
  void addStage(Stage stage);

  /// 移除阶段
  void removeStage(String stageName);

  /// 执行流水线
  Future<PipelineResult> execute();

  /// 获取流水线状态
  PipelineStatus getStatus();

  /// 取消流水线
  Future<void> cancel();

  /// 获取流水线报告
  PipelineReport getReport();

  /// 重试失败的阶段
  Future<PipelineResult> retry({List<String>? stageNames});
}
```

**PipelineResult数据结构**:

```dart
class PipelineResult {
  final PipelineStatus status;
  final List<StageResult> stageResults;
  final Duration duration;
  final String? errorMessage;
  final List<Artifact> artifacts;
}
```

**StageResult数据结构**:

```dart
class StageResult {
  final String stageName;
  final StageStatus status;
  final List<JobResult> jobResults;
  final Duration duration;
  final String? errorMessage;
}
```

**PipelineReport数据结构**:

```dart
class PipelineReport {
  final String pipelineId;
  final PipelineStatus status;
  final DateTimeRange executionTime;
  final List<StageReport> stageReports;
  final Map<String, dynamic> metadata;
  final String summary;
}
```

**验证规则**:
- `stages`不能为空
- `maxRetries`必须在0-5范围内
- `timeout`必须在5min-60min范围内
- 阶段依赖关系不能形成循环
- Webhook URL必须是有效的HTTP/HTTPS URL

---

### 8. ErrorReporter

**描述**: 错误上报器, 集成Sentry, 自动上报错误和崩溃, 支持自定义上下文、用户信息和标签。

**字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| sentryDSN | String | 是 | Sentry DSN | 有效的Sentry DSN格式 |
| environment | String | 是 | 环境名称 | dev/staging/prod |
| tags | Map<String, String> | 是 | 标签 | - |
| enabled | bool | 是 | 是否启用 | true/false |
| beforeSend | Function? | 否 | 发送前回调 | - |
| sampleRate | double | 是 | 采样率 | 0.0-1.0 |

**UserContext数据结构**:

```dart
class UserContext {
  final String id;                       // 用户ID
  final String? username;                 // 用户名
  final String? email;                    // 邮箱
  final Map<String, dynamic>? extra;     // 额外信息
}
```

**Breadcrumb数据结构**:

```dart
class Breadcrumb {
  final String message;                  // 消息
  final BreadcrumbCategory category;      // 类别
  final BreadcrumbLevel level;            // 级别
  final DateTime timestamp;               // 时间戳
  final Map<String, dynamic>? data;      // 数据
}
```

**BreadcrumbCategory枚举**:
- `USER` - 用户操作
- `HTTP` - HTTP请求
- `NAVIGATION` - 页面导航
- `ERROR` - 错误
- `CUSTOM` - 自定义

**BreadcrumbLevel枚举**:
- `DEBUG`
- `INFO`
- `WARNING`
- `ERROR`

**关系**:
- **依赖**: ErrorReporter依赖StructuredLogger记录错误日志
- **依赖**: ErrorReporter依赖PerformanceMonitor上报错误性能数据

**方法**:

```dart
class ErrorReporter {
  /// 上报错误
  void reportError(Object error, StackTrace? stackTrace,
                    {Map<String, dynamic>? context});

  /// 上报消息
  void reportMessage(String message, {SentryLevel level = SentryLevel.INFO});

  /// 捕获异常
  void captureException(dynamic exception,
                        {StackTrace? stackTrace,
                         Map<String, dynamic>? context});

  /// 设置用户上下文
  void setUser(UserContext user);

  /// 添加面包屑
  void addBreadcrumb(Breadcrumb breadcrumb);

  /// 设置上下文
  void setContext(String key, Map<String, dynamic> value);

  /// 清除所有上下文
  void clearContexts();

  /// 设置采样率
  void setSampleRate(double rate);
}
```

**SentryLevel枚举**:
- `DEBUG`
- `INFO`
- `WARNING`
- `ERROR`
- `FATAL`

**验证规则**:
- `sentryDSN`必须是有效的Sentry DSN格式
- `environment`必须是dev/staging/prod之一
- `sampleRate`必须在0.0-1.0范围内
- 面包屑最多保留100条

---

### 9. StructuredLogger

**描述**: 结构化日志记录器, 支持日志级别控制、格式化输出、远程上报、过滤和搜索。

**字段**:

| 字段名 | 类型 | 必需 | 描述 | 验证规则 |
|--------|------|------|------|----------|
| minLevel | LogLevel | 是 | 最小日志级别 | - |
| outputs | List<LogOutput> | 是 | 输出目标列表 | 至少一个输出 |
| format | LogFormat | 是 | 日志格式 | - |
| enableRemote | bool | 是 | 是否启用远程上报 | true/false |
| bufferSize | int | 是 | 缓冲区大小 | 100-10000 |

**LogLevel枚举**:
- `DEBUG` - 调试信息
- `INFO` - 一般信息
- `WARNING` - 警告信息
- `ERROR` - 错误信息
- `FATAL` - 致命错误

**LogFormat枚举**:
- `TEXT` - 文本格式
- `JSON` - JSON格式
- `PRETTY` - 美化格式

**LogOutput枚举**:
- `CONSOLE` - 控制台
- `FILE` - 文件
- `REMOTE` - 远程
- `DATABASE` - 数据库

**LogEntry数据结构**:

```dart
class LogEntry {
  final String id;                      // 日志ID (UUID)
  final DateTime timestamp;             // 时间戳
  final LogLevel level;                 // 日志级别
  final String message;                 // 消息
  final String? loggerName;             // 日志器名称
  final Map<String, dynamic>? context;  // 上下文
  final StackTrace? stackTrace;         // 堆栈跟踪
  final Map<String, String>? tags;      // 标签
}
```

**LogFilter数据结构**:

```dart
class LogFilter {
  final LogLevel? minLevel;
  final LogLevel? maxLevel;
  final String? loggerName;
  final DateTime? start;
  final DateTime? end;
  final Map<String, String>? tags;
  final String? messagePattern;        // 正则表达式
}
```

**关系**:
- **组合**: StructuredLogger包含多个LogEntry
- **依赖**: StructuredLogger依赖ErrorReporter上报ERROR及以上级别日志

**方法**:

```dart
class StructuredLogger {
  /// 记录调试日志
  void debug(String message, {Map<String, dynamic>? context,
                             StackTrace? stackTrace,
                             Map<String, String>? tags});

  /// 记录信息日志
  void info(String message, {Map<String, dynamic>? context,
                            StackTrace? stackTrace,
                            Map<String, String>? tags});

  /// 记录警告日志
  void warn(String message, {Map<String, dynamic>? context,
                            StackTrace? stackTrace,
                            Map<String, String>? tags});

  /// 记录错误日志
  void error(String message, {Map<String, dynamic>? context,
                             StackTrace? stackTrace,
                             Map<String, String>? tags,
                             Object? error});

  /// 记录致命错误日志
  void fatal(String message, {Map<String, dynamic>? context,
                             StackTrace? stackTrace,
                             Map<String, String>? tags,
                             Object? error});

  /// 设置最小日志级别
  void setLevel(LogLevel level);

  /// 添加输出目标
  void addOutput(LogOutput output);

  /// 搜索日志
  List<LogEntry> search(LogFilter filter);

  /// 清空日志
  void clear({DateTime? before});
}
```

**验证规则**:
- `minLevel`必须是DEBUG/INFO/WARNING/ERROR/FATAL之一
- `outputs`不能为空
- `bufferSize`必须在100-10000范围内
- ERROR及以上级别的日志必须自动上报到ErrorReporter

---

## Relationships Summary

| 实体 | 关系类型 | 目标实体 | 基数 | 描述 |
|------|----------|----------|------|------|
| ProviderBase | 依赖 | StructuredLogger | 1:N | Provider记录状态变化日志 |
| ProviderBase | 一对多 | AuditEvent | 1:N | Provider触发审计事件 |
| CacheManager | 组合 | CacheEntry | 1:N | CacheManager管理多个CacheEntry |
| CacheManager | 依赖 | StructuredLogger | 1:1 | 记录缓存操作日志 |
| CacheManager | 依赖 | SecurityService | 1:1 | 加密敏感数据缓存 |
| ImageProcessor | 依赖 | CacheManager | 1:1 | 缓存处理结果 |
| ImageProcessor | 依赖 | StructuredLogger | 1:1 | 记录处理日志 |
| ImageProcessor | 依赖 | PerformanceMonitor | 1:1 | 记录处理性能 |
| PerformanceMonitor | 组合 | Metric | 1:N | 包含多个指标 |
| PerformanceMonitor | 组合 | Alert | 1:N | 包含多个告警 |
| PerformanceMonitor | 依赖 | StructuredLogger | 1:1 | 记录性能日志 |
| PerformanceMonitor | 依赖 | ErrorReporter | 1:1 | 上报严重错误 |
| AuditLogger | 组合 | AuditEvent | 1:N | 包含多个审计事件 |
| AuditLogger | 依赖 | Hive Database | 1:1 | 持久化事件 |
| AuditLogger | 依赖 | SecurityService | 1:1 | 脱敏敏感信息 |
| SecurityService | 依赖 | StructuredLogger | 1:1 | 记录安全日志 |
| SecurityService | 依赖 | AuditLogger | 1:1 | 记录安全事件 |
| CICDPipeline | 组合 | Stage | 1:N | 包含多个阶段 |
| Stage | 组合 | Job | 1:N | 包含多个任务 |
| CICDPipeline | 依赖 | StructuredLogger | 1:1 | 记录流水线日志 |
| CICDPipeline | 依赖 | ErrorReporter | 1:1 | 上报流水线错误 |
| ErrorReporter | 依赖 | StructuredLogger | 1:1 | 记录错误日志 |
| ErrorReporter | 依赖 | PerformanceMonitor | 1:1 | 上报错误性能数据 |
| StructuredLogger | 组合 | LogEntry | 1:N | 包含多个日志条目 |
| StructuredLogger | 依赖 | ErrorReporter | 1:1 | 上报ERROR级别日志 |

---

## Data Validation Rules

### 通用验证规则

1. **字符串验证**:
   - 非空字符串不能为空或仅包含空白字符
   - 最大长度限制必须遵守
   - ID字段必须符合UUID格式

2. **数值验证**:
   - 数值必须在指定范围内
   - 百分比值必须在0-100范围内
   - 时间戳必须合法(不能在未来, 不能早于1970年)

3. **日期时间验证**:
   - 创建时间不能晚于修改时间
   - 截止时间必须晚于开始时间
   - 保留期限必须为正数

4. **集合验证**:
   - 集合不能为null(可以为空)
   - 集合元素不能为null
   - 集合不能包含重复元素

### 特定实体验证规则

#### ProviderBase
- `isLoading`和`data`不能同时为true和null
- `error`不能为空字符串
- `dispose()`只能调用一次

#### CacheManager
- `maxSize`必须在1MB-100MB范围内
- 当`currentSize + newSize > maxSize`时, 必须先清理旧缓存
- TTL为0时表示永不过期

#### ImageProcessor
- `qualityLevel`必须在0-100范围内
- `maxDimension`必须在100-8192范围内
- 处理后的图像数据不能为空

#### PerformanceMonitor
- `samplingRate`必须在100ms-10s范围内
- `maxMetricsCount`必须在100-10000范围内
- 基线必须先设置才能对比

#### AuditLogger
- `maxSize`必须在1000-100000范围内
- `retentionDays`必须在1-365范围内
- 过期事件必须自动清理

#### SecurityService
- `encryptKey`必须是32字节(Base64编码后44字符)
- `keyRotationDays`必须在30-365范围内
- 敏感信息不能以明文记录到日志

#### CICDPipeline
- `stages`不能为空
- `maxRetries`必须在0-5范围内
- `timeout`必须在5min-60min范围内
- 阶段依赖关系不能形成循环

#### ErrorReporter
- `sentryDSN`必须是有效的Sentry DSN格式
- `environment`必须是dev/staging/prod之一
- `sampleRate`必须在0.0-1.0范围内

#### StructuredLogger
- `minLevel`必须是DEBUG/INFO/WARNING/ERROR/FATAL之一
- `outputs`不能为空
- `bufferSize`必须在100-10000范围内

---

## State Transitions

### ProviderBase状态机

```
        [Created]
            │
            ▼
        [Loading] ───► [Error]
            │               │
            │               ▼
            ▼           [Loading]
        [Success]           │
            │               │
            └───────────────┘
                    │
                    ▼
               [Disposed]
```

### CICDPipeline状态机

```
        [Pending]
            │
            ▼
        [Running] ───► [Failed]
            │               │
            │               ▼
            ▼           [Running]
      [Succeeded]           │
            │               │
            └───────────────┘
                    │
        ┌───────────┼───────────┐
        ▼           ▼           ▼
    [Cancelled]  [Timeout]  [Completed]
```

### Alert状态机

```
        [Active]
            │
            ├──────► [Acknowledged]
            │               │
            │               ▼
            │           [Resolved]
            │
            └──────► [Resolved]
```

---

## Indexing Strategy

### CacheManager索引
- `CacheEntry.key` - 唯一索引
- `CacheEntry.lastAccessed` - 用于LRU淘汰

### PerformanceMonitor索引
- `Metric.name + timestamp` - 复合索引, 用于时间序列查询
- `Alert.metricName + status` - 复合索引, 用于活跃告警查询

### AuditLogger索引
- `AuditEvent.timestamp` - 用于时间范围查询
- `AuditEvent.eventType` - 用于事件类型筛选
- `AuditEvent.userId` - 用于用户筛选
- 复合索引: `(timestamp, eventType, userId)` - 优化常用查询

### StructuredLogger索引
- `LogEntry.timestamp` - 用于时间范围查询
- `LogEntry.level` - 用于级别筛选
- `LogEntry.loggerName` - 用于日志器筛选
- 复合索引: `(timestamp, level, loggerName)` - 优化常用查询

---

## Data Migration Strategy

### 向后兼容性

1. **版本1.0.0-alpha → 2.0.0**:
   - 将base64编码的敏感数据迁移到AES-256加密
   - 将旧的审计日志格式迁移到新结构
   - 将旧的缓存格式迁移到新的LRU缓存结构

2. **迁移步骤**:
   ```
   1. 检测旧版本数据格式
   2. 备份现有数据
   3. 创建新数据结构
   4. 逐条迁移数据
   5. 验证迁移结果
   6. 清理旧数据结构
   7. 更新版本标记
   ```

3. **回滚策略**:
   - 保留旧数据备份直到下次启动成功
   - 如果迁移失败, 自动回滚到旧版本
   - 记录详细的迁移日志用于排查问题

---

## Performance Considerations

### 缓存策略

1. **Memory Cache**:
   - 使用LRU算法管理内存缓存
   - 设置合理的容量上限(50MB)
   - 实现自动清理和淘汰机制

2. **Disk Cache**:
   - 使用WebP格式压缩图像数据
   - 实现分层缓存策略(热数据在内存, 冷数据在磁盘)
   - 定期清理过期缓存

### 批量操作

1. **批量写入**:
   - 审计日志支持批量写入(100条/批)
   - 性能指标支持批量上报(10条/批)
   - 减少数据库IO操作

2. **批量查询**:
   - 实现分页查询机制
   - 支持多条件复合查询
   - 使用索引优化查询性能

### 异步处理

1. **后台任务**:
   - 图像处理在后台Isolate中执行
   - 数据加密/解密在后台Isolate中执行
   - 性能监控采集在独立Isolate中执行

2. **事件驱动**:
   - 使用Stream实现事件通知
   - 实现事件总线模式
   - 避免轮询开销

---

## Security Considerations

### 数据加密

1. **敏感数据**:
   - API密钥使用AES-256加密存储
   - 用户配置使用AES-256加密存储
   - 审计日志中的敏感信息脱敏处理

2. **密钥管理**:
   - 密钥存储在设备安全区域(Android KeyStore/iOS Keychain)
   - 定期轮换密钥(默认90天)
   - 支持密钥导出和导入(用于备份)

### 访问控制

1. **权限检查**:
   - 所有敏感操作必须检查权限
   - 实现最小权限原则
   - 记录所有权限变更到审计日志

2. **输入验证**:
   - 所有用户输入必须验证
   - 防止SQL注入、XSS等攻击
   - 实现白名单验证策略

### 审计追踪

1. **审计事件**:
   - 记录所有安全相关操作
   - 记录失败的操作尝试
   - 保留审计日志至少90天

2. **合规性**:
   - 符合GDPR、CCPA等隐私法规
   - 支持数据导出和删除请求
   - 定期进行安全审计

---

## Testing Strategy

### 单元测试

- 所有实体类必须有单元测试
- 测试覆盖所有边界条件
- 测试覆盖所有验证规则
- 测试覆盖所有状态转换

### 集成测试

- 测试实体之间的交互
- 测试数据持久化和恢复
- 测试缓存一致性
- 测试并发访问场景

### 性能测试

- 测试缓存命中率和响应时间
- 测试并发读写性能
- 测试大数据量处理能力
- 测试内存占用和GC频率

---

## Appendix: Data Dictionary

### ProviderBase

| 字段名 | 数据类型 | 长度 | 默认值 | 描述 |
|--------|----------|------|--------|------|
| id | String | 50 | - | Provider唯一标识符 |
| isLoading | bool | - | false | 加载状态 |
| error | String | 500 | null | 错误信息 |
| data | T | - | null | 数据对象 |
| lastUpdated | DateTime | - | DateTime.now() | 最后更新时间 |
| isDisposed | bool | - | false | 释放状态 |

### CacheManager

| 字段名 | 数据类型 | 长度 | 默认值 | 描述 |
|--------|----------|------|--------|------|
| maxSize | int | - | 52428800 (50MB) | 缓存最大容量 |
| currentSize | int | - | 0 | 当前使用容量 |
| hitCount | int | - | 0 | 命中次数 |
| missCount | int | - | 0 | 未命中次数 |
| diskCachePath | String | 255 | ./cache | 磁盘缓存路径 |
| compressionEnabled | bool | - | true | 是否启用压缩 |
| ttlSeconds | int | - | 0 | 缓存过期时间(0=永不过期) |

### PerformanceMonitor

| 字段名 | 数据类型 | 长度 | 默认值 | 描述 |
|--------|----------|------|--------|------|
| samplingRate | Duration | - | 1s | 采样间隔 |
| isRunning | bool | - | false | 监控状态 |
| maxMetricsCount | int | - | 10000 | 最大指标数量 |

### AuditLogger

| 字段名 | 数据类型 | 长度 | 默认值 | 描述 |
|--------|----------|------|--------|------|
| storagePath | String | 255 | ./audit | 存储路径 |
| maxSize | int | - | 10000 | 最大事件数量 |
| retentionDays | int | - | 90 | 保留天数 |
| enableExport | bool | - | true | 是否启用导出 |
| enableMasking | bool | - | true | 是否启用脱敏 |

### SecurityService

| 字段名 | 数据类型 | 长度 | 默认值 | 描述 |
|--------|----------|------|--------|------|
| encryptKey | String | 44 | - | 加密密钥(Base64编码) |
| keyRotationDays | int | - | 90 | 密钥轮换周期 |
| enableKeyRotation | bool | - | true | 是否启用密钥轮换 |

### CICDPipeline

| 字段名 | 数据类型 | 长度 | 默认值 | 描述 |
|--------|----------|------|--------|------|
| maxRetries | int | - | 3 | 最大重试次数 |
| timeout | Duration | - | 30min | 超时时间 |
| webhookUrl | String | 512 | null | Webhook通知URL |

### ErrorReporter

| 字段名 | 数据类型 | 长度 | 默认值 | 描述 |
|--------|----------|------|--------|------|
| sentryDSN | String | 256 | - | Sentry DSN |
| environment | String | 20 | prod | 环境名称 |
| enabled | bool | - | true | 是否启用 |
| sampleRate | double | - | 1.0 | 采样率 |

### StructuredLogger

| 字段名 | 数据类型 | 长度 | 默认值 | 描述 |
|--------|----------|------|--------|------|
| minLevel | LogLevel | - | INFO | 最小日志级别 |
| format | LogFormat | - | JSON | 日志格式 |
| enableRemote | bool | - | true | 是否启用远程上报 |
| bufferSize | int | - | 1000 | 缓冲区大小 |

---

**Document Version**: 1.0.0
**Last Updated**: 2026-01-10
**Next Review**: After Phase 1 completion
