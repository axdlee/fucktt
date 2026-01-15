# ADR-001: 架构概览

## 状态

**已接受 (Accepted)**

## 上下文 (Context)

价值观内容过滤器是一个独立的移动应用，用于智能过滤《今日头条》中不符合用户个人价值观的内容。应用通过用户自配置的AI接口实现内容分析，需要处理：

- 多种AI服务商的集成
- 实时内容分析和过滤
- 本地数据持久化和加密
- 高性能的图像处理 (OCR)
- 复杂的状态管理
- 可观测性和错误上报

### 技术约束

- **平台**: Flutter 跨平台 (Android/iOS)
- **语言**: Dart 3.0.0+
- **框架版本**: Flutter 3.10.0+
- **性能目标**:
  - 冷启动 <0.8s
  - OCR 处理 >24fps
  - 内存使用 <35MB
  - 帧率稳定 60fps
- **质量目标**:
  - 测试覆盖率 ≥75%
  - 所有文件 ≤300 行

### 当前挑战

1. **代码质量**:
   - 文件过大 (最大1071行)
   - 缺乏统一的状态管理基类
   - 没有完整的错误处理机制

2. **性能问题**:
   - 冷启动慢 (2.8s)
   - OCR 处理慢 (0.25fps)
   - 内存占用高 (55MB)
   - UI 重建次数过多 (175次)

3. **可维护性**:
   - 缺少完善的文档
   - 没有统一的日志系统
   - 缺少性能监控
   - 没有审计日志

4. **安全性**:
   - 使用 base64 而非 AES-256 加密
   - 缺少输入验证
   - 敏感信息未脱敏

## 决策 (Decision)

采用 **分层架构 + 依赖注入 + 服务模式** 的架构设计：

### 1. 分层架构 (Layered Architecture)

```
┌─────────────────────────────────────────────────────────┐
│                    表现层 (UI Layer)                  │
│  ┌──────────────────────────────────────────────┐   │
│  │  Pages (页面)                              │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ HomePage     │  │ ValuesPage  │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ AIConfigPage │  │ ContentPage │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  └──────────────────────────────────────────────┘   │
│                                                     │
│  ┌──────────────────────────────────────────────┐   │
│  │  Widgets (组件)                            │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │  Atomic      │  │ Molecular   │     │   │
│  │  │  (buttons,  │  │ (cards,     │     │   │
│  │  │   inputs)   │  │  forms)     │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  │  ┌──────────────┐                      │   │
│  │  │  Organism    │                      │   │
│  │  │  (complex   │                      │   │
│  │  │   widgets)  │                      │   │
│  │  └──────────────┘                      │   │
│  └──────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│                  业务逻辑层 (Business Layer)          │
│  ┌──────────────────────────────────────────────┐   │
│  │  Providers (状态管理)                       │   │
│  │  ┌────────────────────────────────────┐    │   │
│  │  │ ProviderBase<T> (基类)          │    │   │
│  │  │   - id, isLoading, error          │    │   │
│  │  │   - data, lastUpdated             │    │   │
│  │  │   - isDisposed                  │    │   │
│  │  │   - setLoading, setError         │    │   │
│  │  │   - updateData, fetchData       │    │   │
│  │  └────────────────────────────────────┘    │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ AppProvider  │  │ AIProvider   │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ ValuesProv.  │  │ ContentProv. │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  └──────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│                  服务层 (Service Layer)              │
│  ┌──────────────────────────────────────────────┐   │
│  │  Core Services (核心服务)                  │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ CacheManager │  │ SecuritySrv │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ Logger      │  │ ErrorRep.   │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  └──────────────────────────────────────────────┘   │
│                                                     │
│  ┌──────────────────────────────────────────────┐   │
│  │  Infrastructure Services (基础设施服务)      │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ AuditLogger  │  │ ImageProc.  │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  └──────────────────────────────────────────────┘   │
│                                                     │
│  ┌──────────────────────────────────────────────┐   │
│  │  Business Services (业务服务)               │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ OCRService  │  │ AIManager   │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  └──────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│                数据层 (Data Layer)                  │
│  ┌──────────────────────────────────────────────┐   │
│  │  Models (数据模型)                         │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ UserModel    │  │ ValueModel  │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  └──────────────────────────────────────────────┘   │
│                                                     │
│  ┌──────────────────────────────────────────────┐   │
│  │  Storage (存储)                            │   │
│  │  ┌──────────────┐  ┌──────────────┐     │   │
│  │  │ Hive (local) │  │ Cache (mem) │     │   │
│  │  └──────────────┘  └──────────────┘     │   │
│  └──────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

### 2. 依赖注入 (Dependency Injection)

使用 **GetIt** 实现依赖注入：

```dart
final serviceLocator = GetIt.instance;

// 初始化
await setupServiceLocator(env: Environment.prod);

// 使用
final cacheManager = serviceLocator<ICacheManager>();
final securityService = serviceLocator<ISecurityService>();
```

**优点**:
- 解耦组件依赖
- 便于单元测试 (Mock 注入)
- 单例生命周期管理
- 懒加载支持

### 3. 接口优先设计 (Interface-First Design)

所有服务都通过接口定义，实现与接口分离：

```dart
// lib/abstract/i_cache_manager.dart
abstract class ICacheManager {
  Future<void> put(String key, dynamic value);
  Future<T?> get<T>(String key);
  Future<void> remove(String key);
}

// lib/services/cache/cache_manager.dart
class CacheManager implements ICacheManager {
  @override
  Future<void> put(String key, dynamic value) { ... }
}
```

### 4. Provider 统一基类 (Provider Base)

创建统一的 Provider 基类，封装通用状态管理逻辑：

```dart
abstract class ProviderBase<T> extends ChangeNotifier
    implements IProviderBase<T> {
  // 统一的状态属性
  bool _isLoading = false;
  String? _error;
  T? _data;

  // 统一的方法
  void setLoading(bool loading);
  void setError(String error);
  void clearError();
  void updateData(T data);
  Future<void> fetchData();

  // 子类实现数据获取
  @protected
  Future<void> fetchDataInternal();
}
```

### 5. 组件三层组织 (Widget Organization)

采用 **Atomic Design** 原则组织组件：

```
lib/widgets/
├── atomic/          # 原子组件 (按钮、输入框、图标)
│   ├── button.dart
│   ├── text_input.dart
│   └── icon.dart
├── molecular/        # 分子组件 (卡片、表单行)
│   ├── card.dart
│   └── form_row.dart
└── organism/         # 组织组件 (完整的 UI 块)
    ├── header_bar.dart
    └── content_list.dart
```

### 6. 服务模式 (Service Pattern)

每个功能领域都有独立的服务：

```dart
lib/services/
├── cache/          # 缓存服务
│   └── cache_manager.dart
├── security/        # 安全服务
│   └── security_service.dart
├── logging/        # 日志服务
│   ├── structured_logger.dart
│   └── error_reporter.dart
├── monitoring/      # 监控服务
│   ├── performance_monitor.dart
│   └── apm_service.dart
├── audit/          # 审计服务
│   └── audit_logger.dart
└── image_processing/ # 图像处理服务
    ├── image_processor.dart
    └── webp_compressor.dart
```

## 后果 (Consequences)

### 优点 (Positive Consequences)

1. **可维护性**:
   - 清晰的分层架构，职责明确
   - 统一的 Provider 基类减少重复代码
   - 接口优先设计便于扩展和测试

2. **可测试性**:
   - 依赖注入便于 Mock 注入
   - 接口隔离便于单元测试
   - 服务独立，可单独测试

3. **性能**:
   - GetIt 单例减少对象创建开销
   - LRU Cache 减少重复计算
   - 懒加载减少启动时间

4. **可扩展性**:
   - 新增服务只需实现接口并注册
   - 组件按原子、分子、组织分层，便于复用
   - Provider 基类统一状态管理逻辑

5. **代码质量**:
   - 文件长度限制 (≤300行) 避免过度复杂
   - 统一的日志和错误处理
   - 完整的审计追踪

### 负面后果 (Negative Consequences)

1. **学习曲线**:
   - 新开发者需要理解分层架构和依赖注入
   - 接口优先设计增加初始开发复杂度

2. **文件数量**:
   - 接口和实现分离导致文件数量增加
   - 组件分层可能导致目录结构较深

3. **过度设计风险**:
   - 对于简单功能可能引入不必要的抽象
   - 需要权衡接口粒度

### 缓解措施

1. **文档完善**:
   - CONTRIBUTING.md 提供开发指南
   - ADR 记录重要架构决策
   - 代码注释解释设计意图

2. **渐进式采用**:
   - 新功能遵循架构规范
   - 现有代码逐步重构
   - 通过 CI/CD 强制执行规范

3. **工具支持**:
   - Pre-commit hooks 检查代码质量
   - Linting 规则强制代码风格
   - 自动化测试覆盖

## 实现计划

### Phase 1: Setup ✅
- 配置依赖注入 (GetIt)
- 定义所有服务接口
- 创建基础目录结构
- 配置 Pre-commit hooks

### Phase 2: Foundational ✅
- 实现 Provider 基类
- 实现环境配置
- 创建所有服务骨架

### Phase 3: User Story 1 (Current)
- 完善文档 (CONTRIBUTING.md, CHANGELOG.md, ADR)
- 编写单元测试
- 重构大文件 (≤300行)
- 组织 Widgets (atomic/molecular/organism)
- 重构 Providers 使用 Provider 基类

### Phase 4-8: User Stories 2-6
- 性能优化 (缓存、图像处理)
- 安全增强 (AES-256、输入验证)
- 可观测性 (日志、监控)
- 代码质量保障 (测试覆盖率 75%+)
- 技术债务清理

## 相关决策

- [ADR-002] 待定 - Provider 状态管理策略
- [ADR-003] 待定 - 缓存策略
- [ADR-004] 待定 - 错误处理模式

## 参考资料

- [Flutter Architecture - Layered Architecture](https://flutter.dev/docs/development/data-and-backend/state-mgmt/options)
- [GetIt Service Locator](https://pub.dev/packages/get_it)
- [Atomic Design by Brad Frost](http://atomicdesign.bradfrost.com/)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)
- [Clean Architecture by Robert C. Martin](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
