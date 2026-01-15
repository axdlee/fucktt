# ADR-001: Architecture Overview

## 状态
已接受

## 日期
2026-01-10

## 决策者
技术团队

## 背景

价值观内容过滤器是一个Flutter移动应用，需要：
1. 实时内容分析和过滤
2. 多AI服务集成
3. 本地数据持久化
4. 高性能的图像处理
5. 完善的日志和监控

需要一个清晰的架构设计来支持这些需求，同时保持代码的可维护性和可测试性。

## 决策

采用分层架构结合Provider模式，具体如下：

### 整体架构

```
┌─────────────────────────────────────────────────────────┐
│                  表现层 (Presentation)              │
│  ┌──────────────┐  ┌──────────────┐             │
│  │   Pages      │  │   Widgets    │             │
│  │ (Pages/)     │  │ (Widgets/)    │             │
│  └──────────────┘  └──────────────┘             │
└─────────────────────────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────┐
│               业务逻辑层 (Business Logic)              │
│  ┌──────────────┐  ┌──────────────┐             │
│  │  Providers   │  │   Models     │             │
│  │ (Providers/) │  │ (Models/)     │             │
│  └──────────────┘  └──────────────┘             │
└─────────────────────────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────┐
│                服务层 (Services)                     │
│  ┌──────────────────────────────────────────────┐    │
│  │ Storage, AI, Cache, Logging, Security,    │    │
│  │ Audit, ImageProcessing, OCR, Error         │    │
│  └──────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────┐
│                基础设施层 (Infrastructure)           │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ Base     │  │Abstract  │  │ Constants │   │
│  │ (base/)  │  │(abstract/)│  │(constants/)│  │
│  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────┘
```

### 核心设计模式

#### 1. Provider状态管理模式

**决策**: 使用Provider + ProviderBase<T>进行状态管理

**理由**:
- Flutter官方推荐
- 轻量级，学习曲线平缓
- 与Flutter生态系统深度集成
- 支持响应式更新

**实现**:
```dart
// 所有Provider继承ProviderBase<T>
class ContentProvider extends ProviderBase<ContentState> {
  // 状态封装在不可变的State模型中
  updateData(data!.copyWith(isLoading: true));
}
```

#### 2. Atomic Design模式

**决策**: 使用Atomic Design组织Widget

**理由**:
- 提高组件复用性
- 清晰的层次结构
- 易于测试和维护
- 支持独立开发

**目录结构**:
```
lib/widgets/
├── atomic/       # 原子组件 (Button, Input, Icon)
├── molecular/     # 分子组件 (Card, FormRow)
└── organism/      # 有机体组件 (完整的UI块)
```

#### 3. 依赖注入

**决策**: 使用GetIt进行服务定位

**理由**:
- 编译时安全
- 支持单例和延迟初始化
- 易于测试和Mock
- 减少构造函数参数传递

**实现**:
```dart
// lib/utils/di/service_locator.dart
GetIt.I.registerSingleton<ICacheManager>(CacheManager());
GetIt.I.registerLazySingleton<SecurityService>(() => SecurityService());
```

#### 4. 接口抽象

**决策**: 所有核心服务实现接口

**理由**:
- 降低耦合度
- 支持多种实现
- 易于测试和Mock
- 符合依赖倒置原则

**示例**:
```dart
// lib/abstract/i_cache_manager.dart
abstract class ICacheManager {
  Future<void> put(String key, dynamic value);
  Future<T?> get<T>(String key);
}

// lib/services/cache/cache_manager.dart
class CacheManager implements ICacheManager {
  // 具体实现
}
```

### 文件组织规范

#### 按功能分层

```
lib/
├── abstract/          # 抽象接口
│   ├── i_provider_base.dart
│   ├── i_cache_manager.dart
│   └── ...
├── base/             # 基础类
│   └── provider_base.dart
├── constants/        # 常量定义
│   └── environment_config.dart
├── models/          # 数据模型
│   ├── app_state.dart
│   ├── ai_state.dart
│   └── ...
├── providers/       # 状态管理
│   ├── app_provider.dart
│   ├── ai_provider.dart
│   └── ...
├── services/        # 业务服务
│   ├── cache/
│   ├── security/
│   ├── logging/
│   └── ...
├── utils/           # 工具类
│   ├── performance/
│   ├── validation/
│   └── di/
├── widgets/         # UI组件
│   ├── atomic/
│   ├── molecular/
│   └── organism/
└── pages/           # 页面
    ├── home_page.dart
    └── ...
```

#### 文件大小限制

**规则**: 所有文件必须 <= 300行

**理由**:
- 降低认知负荷
- 提高可读性
- 易于导航和搜索
- 促进职责分离

**处理超大文件**:
- 按职责拆分多个类
- 提取辅助方法到工具类
- 使用组合而非继承

### 状态管理设计

#### State模型

**决策**: 每个Provider有对应的不可变State模型

**理由**:
- 状态不可变，易于追踪变化
- 避免意外的状态修改
- 支持时间旅行调试
- 清晰的状态结构

**示例**:
```dart
class ContentState {
  final List<ContentAnalysisResult> analysisHistory;
  final bool isAnalyzing;
  final bool isInitialized;

  const ContentState({
    required this.analysisHistory,
    required this.isAnalyzing,
    required this.isInitialized,
  });

  ContentState copyWith({...}) => ContentState(...);
}
```

#### 状态更新流程

```
UI触发 → Provider方法 → updateData() → State改变 → notifyListeners() → UI重建
```

### 性能优化策略

#### 1. 缓存分层

```
┌─────────────────┐
│  Memory Cache   │ (热数据，快速访问)
├─────────────────┤
│   Disk Cache    │ (温数据，持久化)
├─────────────────┤
│  Network Fetch  │ (冷数据，远程获取)
└─────────────────┘
```

#### 2. 图像处理流水线

```
原始图像 → 边缘裁剪 → 灰度转换 → 直方图均衡化 → 小波去噪 → 压缩
```

#### 3. Widget优化

- 使用`const`构造函数
- 避免不必要的`setState`
- 使用`ListView.builder`
- 实现懒加载

### 安全架构

#### 1. 数据加密

- API密钥使用AES-256加密存储
- 敏感配置使用`flutter_secure_storage`
- 传输数据使用HTTPS

#### 2. 输入验证

- 所有用户输入进行验证
- 防止SQL注入和XSS攻击
- 使用正则表达式进行模式匹配

#### 3. 审计日志

- 记录所有安全事件
- 登录/登出
- 权限变更
- 数据访问

### 可观测性架构

#### 1. 结构化日志

```dart
logger.info('User login', context: {
  'userId': user.id,
  'timestamp': DateTime.now(),
});
```

#### 2. 错误上报

- 集成Sentry
- 自动上报未捕获异常
- 收集用户上下文和面包屑

#### 3. 性能监控

- 冷启动时间
- 内存使用
- 帧率
- OCR处理速度

## 后果

### 积极影响

1. **可维护性**: 清晰的分层和职责分离
2. **可测试性**: 接口抽象和依赖注入支持Mock
3. **可扩展性**: 模块化设计易于添加新功能
4. **可读性**: 文件大小限制和命名规范提高代码可读性
5. **性能**: 缓存和优化策略确保高性能

### 消极影响

1. **学习曲线**: 新团队成员需要理解架构模式
2. **初期成本**: 需要建立基础设施（接口、基础类等）
3. **过度设计**: 对于小功能可能显得复杂

### 缓解措施

1. **完善文档**: README、CONTRIBUTING、ADR记录架构决策
2. **代码示例**: 提供典型的实现模式示例
3. **导师制**: 新成员由经验丰富的开发者指导
4. **渐进式采用**: 优先在核心功能中使用，逐步推广

## 替代方案

### 方案A: Redux/Bloc

**优点**:
- 单向数据流，状态可预测
- 强大的调试工具
- 适合复杂应用

**缺点**:
- 样板代码多
- 学习曲线陡峭
- 对于简单应用过度设计

**选择原因**: Provider更轻量，适合本项目需求

### 方案B: Riverpod

**优点**:
- 类型安全
- 支持异步状态
- 编译时错误检测

**缺点**:
- 生态系统较新
- 文档较少
- Flutter官方未推荐

**选择原因**: Provider是Flutter官方推荐，生态系统成熟

### 方案C: 单体架构（无分层）

**优点**:
- 简单直接
- 无额外抽象层

**缺点**:
- 难以维护和测试
- 代码耦合度高
- 不适合长期发展

**选择原因**: 需要支持长期发展和团队协作

## 实施计划

1. ✅ Phase 1: 基础设施（目录结构、接口、基础类）
2. ✅ Phase 2: 核心架构（ProviderBase、依赖注入、服务框架）
3. 🔄 Phase 3: User Story 1（代码结构、文档）
4. 📋 Phase 4-8: 实现各用户故事（性能、测试、安全等）
5. 📋 Phase 9: 最终检查和优化

## 相关决策

- [ADR-002] 状态管理选型（待定）
- [ADR-003] 测试策略（待定）
- [ADR-004] 部署流程（待定）

## 参考资料

- [Flutter官方架构指南](https://flutter.dev/docs/development/data-and-backend/state-mgmt/simple)
- [Atomic Design](http://atomicdesign.bradfrost.com/)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)
