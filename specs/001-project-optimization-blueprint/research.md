# Research Phase: Project Optimization Blueprint

**Feature**: Project Optimization Blueprint
**Date**: 2026-01-10
**Status**: Completed

---

## Research Overview

本阶段研究了项目优化蓝图中的关键技术决策，包括依赖注入、加密库、错误上报、性能监控、日志系统、CI/CD工具等。

---

## Research Topics & Decisions

### 1. 依赖注入框架选择

**Topic**: 选择最适合Flutter项目的依赖注入框架

**Options Considered**:
- **Option A**: `get_it` (v7.6.0+) - 纯Dart实现，轻量级，编译时安全
- **Option B**: `Provider`内置依赖注入 - 使用Provider的value/listen机制
- **Option C**: `injectable` (v2.3.0+) - 基于get_it的代码生成
- **Option D**: `riverpod` (v2.4.0+) - 推荐给新项目，但迁移成本高

**Decision**: **Option A - get_it**

**Rationale**:
1. **轻量级**: get_it包体积小（~50KB），对移动应用友好
2. **编译时安全**: 使用代码生成确保类型安全
3. **易于集成**: 与现有Provider 6.1.1共存良好
4. **成熟稳定**: 广泛使用，社区活跃，文档完善
5. **迁移成本低**: 可以逐步迁移，不影响现有Provider架构
6. **性能优秀**: 解析速度快，运行时开销小

**Alternative Rejected Because**:
- Provider内置：已有Provider状态管理，直接实例化更简单
- injectable：增加代码生成复杂度，get_it已足够
- riverpod：迁移成本高，现有架构基于Provider

**Implementation Notes**:
```dart
// 使用get_it + Injectable代码生成
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final getIt = GetIt.instance;

@Injectable()
class SecurityService {
  // 依赖注入管理
}

void main() {
  configureDependencies(); // 自动生成
  runApp(MyApp());
}
```

---

### 2. 加密库选择（AES-256）

**Topic**: 选择行业标准AES-256加密库，替代base64

**Options Considered**:
- **Option A**: `encrypt` (v5.0.1+) - 基于PointyCastle，支持AES、RSA等
- **Option B**: `crypto` (v3.0.3+) - Flutter SDK内置，仅支持基础算法
- **Option C**: `flutter_secure_storage` (v9.0.0+) - 使用KeyChain/Keystore
- **Option D**: `hive`内置加密 - Hive TypeAdapter支持加密

**Decision**: **Option A - encrypt package**

**Rationale**:
1. **AES-256支持**: 原生支持AES-256-GCM模式
2. **跨平台**: 同时支持Android、iOS、Web
3. **API友好**: 简洁的API，易于使用
4. **成熟稳定**: PointyCastle是经过验证的密码学库
5. **符合需求**: 完全替换现有的base64实现
6. **性能**: 优化的本地实现，加密速度快

**Alternative Rejected Because**:
- crypto: 仅支持基础算法（SHA、HMAC），不支持AES加密模式
- flutter_secure_storage: 依赖平台KeyChain/Keystore，无法完全控制加密算法
- Hive内置: 加密能力有限，不支持自定义加密参数

**Implementation Notes**:
```dart
import 'package:encrypt/encrypt.dart';

class SecurityService {
  static final _key = Key.fromUtf8('32位密钥...');
  static final _iv = IV.fromLength(16);
  static final _encrypter = Encrypter(AES(_key));

  String encrypt(String data) {
    return _encrypter.encrypt(data, iv: _iv).base64;
  }

  String decrypt(String encrypted) {
    return _encrypter.decrypt64(encrypted, iv: _iv);
  }
}
```

---

### 3. 错误上报服务选择

**Topic**: 选择远程错误上报和崩溃追踪服务

**Options Considered**:
- **Option A**: `sentry_flutter` (v7.10.0+) - 完整的错误监控和性能追踪
- **Option B**: `firebase_crashlytics` - Google官方，但需要Firebase配置
- **Option C**: `bugsnag_flutter` - 不错的替代方案，但社区较小
- **Option D**: 自建错误上报 - 完全控制但维护成本高

**Decision**: **Option A - sentry_flutter**

**Rationale**:
1. **开源免费**: 开源项目有免费额度（足够个人项目使用）
2. **功能完整**: 错误上报、崩溃追踪、性能监控、用户反馈
3. **易于集成**: Flutter SDK原生支持，3分钟可集成
4. **丰富的上下文**: 自动收集设备信息、网络状态、用户轨迹
5. **离线缓存**: 离线时缓存错误，联网后上报
6. **Source Maps**: 支持Flutter Web的Source Maps，错误定位精准
7. **告警**: 支持邮件、Slack、Webhook等多种告警方式

**Alternative Rejected Because**:
- firebase_crashlytics: 需要完整Firebase配置，与项目"无后端"理念冲突
- bugsnag_flutter: 社区较小，文档和案例较少
- 自建错误上报: 维护成本高，需要处理数据存储、去重、聚合等

**Implementation Notes**:
```dart
import 'package:sentry_flutter/sentry_flutter.dart';

void main() async {
  await SentryFlutter.init(
    dsn: 'YOUR_DSN',
    environment: kReleaseMode ? 'prod' : 'dev',
    debug: !kReleaseMode,
  );
  runZonedGuarded(
    () => runApp(MyApp()),
    (error, stack) => Sentry.captureException(error, stackTrace: stack),
  );
}
```

---

### 4. APM性能监控选择

**Topic**: 选择应用性能监控（APM）工具

**Options Considered**:
- **Option A**: `flutter_app_badger` (v3.0.0+) - 专业的Flutter APM工具
- **Option B**: Sentry APM - Sentry内置性能监控
- **Option C**: Firebase Performance - Google官方，但需要Firebase
- **Option D**: 自定义PerformanceMonitor增强 - 基于现有PerformanceMonitor扩展

**Decision**: **Option A - flutter_app_badger + 自定义扩展**

**Rationale**:
1. **轻量级**: flutter_app_badger专为Flutter设计，体积小
2. **专业APM**: 提供FPS监控、内存监控、CPU使用率等核心指标
3. **可视化**: 提供实时监控仪表板和性能报告
4. **无第三方依赖**: 纯Flutter实现，不依赖外部服务
5. **灵活性**: 可以与现有PerformanceMonitor结合，增强功能
6. **免费**: 开源免费，适合个人项目

**Alternative Rejected Because**:
- Sentry APM: 需要Sentry付费计划（免费额度有限）
- Firebase Performance: 需要完整Firebase配置
- 仅自定义实现: 缺少专业APM的高级功能（如异常检测、趋势分析）

**Implementation Notes**:
```dart
import 'package:flutter_app_badger/flutter_app_badger.dart';

class EnhancedPerformanceMonitor extends PerformanceMonitor {
  @override
  void initialize() {
    super.initialize();
    FlutterAppBadger.init(
      showPerformanceOverlay: kDebugMode,
    );
  }

  @override
  void reportMetrics() {
    super.reportMetrics();
    // 集成flutter_app_badger的指标
    final fps = FlutterAppBadger.fps;
    final memory = FlutterAppBadger.memoryUsage;
    // 上报到Sentry或本地存储
  }
}
```

---

### 5. 日志系统选择

**Topic**: 选择结构化日志库，支持级别控制和远程上报

**Options Considered**:
- **Option A**: `logging` (v1.2.0+) - Dart官方推荐，标准库
- **Option B**: `logger` (v2.0.0+) - 流行度高，API友好
- **Option C**: `dev.log` (Dart SDK内置) - 已有使用，但功能有限
- **Option D**: 自定义StructuredLogger - 基于现有需求实现

**Decision**: **Option A - logging package**

**Rationale**:
1. **官方推荐**: Dart官方日志库，稳定可靠
2. **标准接口**: Level（DEBUG/INFO/WARNING/SEVERE/SHOUT）符合行业标准
3. **层级控制**: 支持按Logger层级控制日志输出
4. **格式化**: 支持自定义格式化器，易于集成远程上报
5. **性能**: 高性能，生产环境开销小
6. **兼容性**: 与dev.log兼容，平滑迁移

**Alternative Rejected Because**:
- logger: 功能类似，但logging是官方推荐
- dev.log: 功能有限，不支持层级控制和格式化
- 仅自定义实现: 缺少标准接口，增加维护成本

**Implementation Notes**:
```dart
import 'package:logging/logging.dart';

class StructuredLogger {
  static final _logger = Logger('ValueFilter');

  static void debug(String message, [Map<String, dynamic>? context]) {
    _logger.fine(message);
    if (context != null) {
      _logger.info('Context: $context');
    }
  }

  static void info(String message, [Map<String, dynamic>? context]) {
    _logger.info(message);
    if (context != null) {
      _logger.info('Context: $context');
    }
  }

  static void warn(String message, [Map<String, dynamic>? context]) {
    _logger.warning(message);
  }

  static void error(String message, [Object? error, StackTrace? stack]) {
    _logger.severe(message, error, stack);
    // 上报到Sentry
    Sentry.captureException(error, stackTrace: stack);
  }
}

// 在main.dart中配置
void main() {
  hierarchicalLoggingEnabled = true;
  Logger.root.level = kReleaseMode ? Level.INFO : Level.ALL;

  runApp(MyApp());
}
```

---

### 6. Pre-commit工具选择

**Topic**: 选择Pre-commit钩子管理工具，确保代码质量

**Options Considered**:
- **Option A**: `pre-commit` (Python) - 跨平台，配置简单，生态丰富
- **Option B**: `husky` (Node.js) - 流行，但需要Node.js环境
- **Option C**: `lefthook` (Rust) - 极速，但生态较小
- **Option D**: Git原生hooks - 完全控制，但需要手动管理

**Decision**: **Option A - pre-commit framework**

**Rationale**:
1. **跨平台**: 支持Windows、macOS、Linux、跨平台
2. **简单易用**: YAML配置，易于理解和维护
3. **生态丰富**: 大量现成钩子（flutter、python、dart等）
4. **Flutter专用**: 有flutter-specific钩子（如flutter analyze、dart format）
5. **安装简单**: pip安装，一条命令配置
6. **兼容性**: 与Python 3.6+兼容，Flutter开发环境通常已包含

**Alternative Rejected Because**:
- husky: 需要Node.js环境，增加依赖
- lefthook: 生态较小，Flutter相关钩子较少
- Git原生: 需要手动管理每个钩子，维护成本高

**Implementation Notes**:
```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/dart-lang/dart-style-guide
    rev: master
    hooks:
      - id: dart-format
        name: Format Dart code
        entry: dart format
        language: system
        files: \.dart$

  - repo: https://github.com/Competent-Developer/pre-commit-hooks-flutter
    rev: master
    hooks:
      - id: flutter-analyze
        name: Flutter analyze
        entry: flutter analyze
        language: system
        files: \.dart$

  - repo: local
    hooks:
      - id: forbid-print
        name: Forbid print() statements
        entry: 'grep -r "print(" lib/ && exit 1'
        language: system

      - id: check-file-size
        name: Check file size (< 300 lines)
        entry: 'find lib -name "*.dart" -exec wc -l {} + | awk "$1 > 300 {print FILE; exit 1}" FILE={}'
        language: system
```

---

### 7. 图像压缩格式选择

**Topic**: 选择最优图像压缩格式，减少包体积和处理时间

**Options Considered**:
- **Option A**: WebP (v4.0.0+) - Google现代格式，体积小，兼容性好
- **Option B**: PNG (现有格式) - 通用但体积大
- **Option C**: JPEG - 适合照片，不适合图标/图形
- **Option D**: HEIC - Apple格式，Android兼容性差

**Decision**: **Option A - WebP**

**Rationale**:
1. **体积小**: 相比PNG减少25-35%体积，相比JPEG减少35-45%
2. **质量好**: 有损和无损模式，视觉质量接近PNG/JPEG
3. **兼容性**: Android 4.0+、iOS 14+、现代浏览器都支持
4. **处理快**: 编解码速度快，适合移动端
5. **支持透明度**: 支持alpha通道
6. **工具支持**: Flutter image包原生支持WebP

**Alternative Rejected Because**:
- PNG: 体积太大，不满足优化目标
- JPEG: 不支持透明度，不适合UI组件
- HEIC: Android兼容性差

**Implementation Notes**:
```dart
import 'package:image/image.dart';

class WebPCompressor {
  static Future<Uint8List> compressWebP(
    Uint8List imageBytes, {
    int quality = 85, // 0-100
  }) async {
    final image = decodeImage(imageBytes);
    final webp = encodeWebP(
      image!,
      quality: quality,
      method: 4, // mixed method
    );
    return webp;
  }
}
```

---

### 8. LRU缓存实现选择

**Topic**: 选择LRU缓存实现，优化OCR和AI结果缓存

**Options Considered**:
- **Option A**: `cached_network_image` - 专用网络图片缓存
- **Option B**: `flutter_cache_manager` - 通用文件缓存管理器
- **Option C**: 自定义LRU缓存 - 完全控制，轻量级
- **Option D**: Hive查询缓存 - 使用Hive索引功能

**Decision**: **Option C - 自定义LRU缓存 + Hive持久化**

**Rationale**:
1. **完全控制**: 可以精确控制缓存策略（TTL、大小限制、LRU算法）
2. **轻量级**: 仅实现LRU算法，不引入额外依赖
3. **两层缓存**: 内存缓存（快速）+ Hive持久化（持久）
4. **灵活**: 可以针对不同数据类型（OCR结果、AI响应）定制缓存策略
5. **性能**: 内存缓存命中率高，减少Hive查询
6. **学习成本低**: 实现简单，易于理解和维护

**Alternative Rejected Because**:
- cached_network_image: 专用网络图片缓存，不适用OCR/AI结果
- flutter_cache_manager: 功能过于复杂，引入不必要依赖
- 仅Hive查询: 缺少LRU淘汰策略，可能导致缓存膨胀

**Implementation Notes**:
```dart
import 'dart:collection';

class LRUCache<K, V> {
  final int maxSize;
  final LinkedHashMap<K, V> _cache;

  LRUCache({required this.maxSize})
      : _cache = LinkedHashMap();

  V? get(K key) {
    if (_cache.containsKey(key)) {
      final value = _cache.remove(key);
      _cache[key] = value; // Move to end (most recently used)
      return value;
    }
    return null;
  }

  void put(K key, V value) {
    if (_cache.containsKey(key)) {
      _cache.remove(key);
    } else if (_cache.length >= maxSize) {
      _cache.remove(_cache.keys.first); // Remove least recently used
    }
    _cache[key] = value;
  }

  void clear() {
    _cache.clear();
  }

  int get length => _cache.length;
}

// CacheManager集成两层缓存
class CacheManager {
  final LRUCache<String, dynamic> _memoryCache;
  final Box<dynamic> _persistentCache;

  Future<dynamic> get(String key) async {
    // 先查内存缓存
    final cached = _memoryCache.get(key);
    if (cached != null) return cached;

    // 再查持久化缓存
    final persisted = await _persistentCache.get(key);
    if (persisted != null) {
      _memoryCache.put(key, persisted);
    }
    return persisted;
  }
}
```

---

### 9. CI/CD工具链选择

**Topic**: 选择CI/CD工具链，自动化代码检查、测试、部署

**Options Considered**:
- **Option A**: GitHub Actions - 免费，配置简单，生态丰富
- **Option B**: GitLab CI - 免费，但需要GitLab服务器
- **Option C**: CircleCI - 免费，但配置较复杂
- **Option D**: Jenkins - 完全控制，但维护成本高

**Decision**: **Option A - GitHub Actions**

**Rationale**:
1. **GitHub集成**: 代码托管在GitHub，Actions原生集成
2. **免费额度**: 公开项目无限免费，私有项目2000分钟/月
3. **YAML配置**: 简单易懂，易于维护
4. **Marketplace**: 大量现成Actions（flutter、coverage等）
5. **可视化**: 界面友好，实时查看构建状态
6. **并行执行**: 支持并行job，加快构建速度
7. **环境**: 支持多环境（dev/staging/prod）

**Alternative Rejected Because**:
- GitLab CI: 项目在GitHub，迁移成本高
- CircleCI: 配置复杂，免费额度有限
- Jenkins: 维护成本高，不适合小型团队

**Implementation Notes**:
```yaml
# .github/workflows/quality-check.yml
name: Quality Checks

on: [push, pull_request]

jobs:
  quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'

      - name: Get dependencies
        run: flutter pub get

      - name: Analyze code
        run: flutter analyze --no-fatal-infos

      - name: Format code
        run: dart format --output=none --set-exit-if-changed lib/

      - name: Run tests
        run: flutter test --coverage

      - name: Check coverage
        run: flutter test --coverage && lcov --summary coverage/lcov.info
```

---

## Summary of Decisions

| Decision | Chosen Option | Key Benefit |
|-----------|----------------|--------------|
| 依赖注入 | get_it | 轻量级、编译时安全、易于集成 |
| 加密库 | encrypt (AES-256) | 标准、跨平台、性能好 |
| 错误上报 | sentry_flutter | 开源免费、功能完整、易于集成 |
| APM监控 | flutter_app_badger | 专业、轻量、可视化好 |
| 日志系统 | logging package | 官方推荐、标准接口、性能好 |
| Pre-commit | pre-commit framework | 跨平台、简单、生态丰富 |
| 图像压缩 | WebP | 体积小、质量好、兼容性好 |
| LRU缓存 | 自定义LRU + Hive | 完全控制、两层缓存、灵活 |
| CI/CD | GitHub Actions | 免费、简单、集成好 |

---

## Next Steps

✅ **Phase 0 完成**: 所有技术决策已确定，可以进入Phase 1设计和实施。

**Phase 1任务**:
1. 生成data-model.md - 定义核心数据模型
2. 生成contracts/api-contract.md - 定义内部服务接口
3. 生成quickstart.md - 快速开始指南
4. 更新agent上下文 - 添加新技术栈信息
