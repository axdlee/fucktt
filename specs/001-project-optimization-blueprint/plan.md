# Implementation Plan: Project Optimization Blueprint

**Branch**: `001-project-optimization-blueprint` | **Date**: 2026-01-10 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-project-optimization-blueprint/spec.md`

## Summary

本实施计划基于全面的项目分析，将"价值观内容过滤器"Flutter应用从v1.0.0-alpha阶段优化提升至生产级v2.0.0成熟应用。

**核心优化方向**：
1. 🏗️ 架构重构 - 清理27个超大文件，引入Provider基类和依赖注入
2. ⚡ 性能优化 - 冷启动2.8s→0.8s，OCR速度提升96倍，内存降低36%
3. 🧪 质量保障 - 测试覆盖率15.6%→75%，建立完整CI/CD流水线
4. 🔒 安全性增强 - AES-256加密替代base64，实现审计日志持久化
5. 📊 可观测性 - 集成Sentry，实现APM监控和结构化日志
6. 🧹 技术债务清理 - 替换17个废弃API，清理重复代码

## Technical Context

**Language/Version**: Dart 3.0.0+, Flutter 3.10.0+

**Primary Dependencies**:
- 状态管理: Provider 6.1.1
- 本地存储: Hive 2.2.3, Hive Flutter 1.1.0
- 网络请求: Dio 5.4.0
- OCR/ML: Google ML Kit 0.20.0
- 路由管理: go_router 17.0.0
- 权限管理: permission_handler 12.0.1
- 图像处理: image 4.1.3
- 加密: crypto 3.0.3

**待引入依赖**:
- 依赖注入: get_it ^7.6.0 或 provider ^6.1.1
- 加密增强: encrypt ^5.0.1 (AES-256)
- 错误上报: sentry_flutter ^7.10.0
- 性能监控: flutter_app_badger ^3.0.0 (APM)
- 日志: logging ^1.2.0
- 预提交钩子: pre_commit ^0.1.0

**Storage**:
- Hive NoSQL数据库（本地持久化）
- Shared Preferences（轻量级配置）
- 文件系统（图像缓存、日志、审计日志）

**Testing**:
- flutter_test（Flutter SDK内置）
- mockito ^5.4.3（Mock对象）
- test（Dart SDK内置）
- integration_test（Flutter集成测试）

**Target Platform**:
- Android 8.0+ (API Level 26+)
- iOS 13.0+
- 理论支持Web（需验证）

**Project Type**: Mobile Application (跨平台Flutter应用)

**Performance Goals**:
- 冷启动时间: <0.8秒（当前2.8秒）
- 热启动时间: <0.5秒（当前14秒）
- OCR处理速度: >24fps（当前0.25fps）
- 平均内存占用: <35MB（当前55MB）
- 应用包体积: <12.7MB（当前17.8MB）
- 帧率: 稳定60fps，掉帧率<1%

**Constraints**:
- 必须在中低端设备（2GB内存）上流畅运行
- 包体积不能超过15MB
- 必须向后兼容，提供平滑升级路径
- 测试覆盖率必须达到75%以上才能发布
- 优化期间不新增功能（功能冻结）

**Scale/Scope**:
- 代码规模: 79个Dart文件，30,299行代码
- 优化范围: 6大方向，38个功能需求
- 开发周期: 6个月（1-2名开发者）
- 目标版本: v2.0.0

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

由于constitution.md为空模板，本计划遵循以下核心原则：

### I. SOLID原则
- **单一职责原则**: 每个类和文件职责单一（目标：所有文件<300行）
- **开闭原则**: 通过Provider基类和依赖注入支持扩展，无需修改现有代码
- **里氏替换原则**: 子类可完全替换父类
- **接口隔离原则**: Provider和Service接口精简，不包含不必要的方法
- **依赖倒置原则**: 依赖抽象（ProviderBase、ServiceInterface）而非具体实现

### II. 性能优先
- 性能优化优先于功能扩展
- 建立性能基线和回归测试
- 关键路径优化（OCR、存储、权限检查）

### III. 质量保障
- 测试覆盖率必须达到75%以上
- 所有代码必须通过CI/CD检查
- 禁止提交未经测试的新功能

### IV. 安全第一
- 敏感数据必须使用AES-256加密
- 审计日志100%覆盖安全事件
- 定期安全审计和渗透测试

### V. 可观测性
- 所有错误必须上报到远程服务
- 关键指标必须被监控（内存、帧率、响应时间）
- 日志必须结构化并支持级别控制

### VI. 技术债务管理
- 及时清理超大文件和废弃API
- 避免代码重复（重复率<5%）
- 统一代码风格和命名规范

**Gate Check**: ✅ PASSED - 所有核心原则已定义且符合项目优化目标

## Project Structure

### Documentation (this feature)

```text
specs/001-project-optimization-blueprint/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
│   └── api-contract.md # API接口定义（内部服务接口）
└── checklists/         # Quality checklists
    └── requirements.md  # Specification quality checklist
```

### Source Code (repository root)

```text
# 现有结构保持不变（优化在现有结构基础上改进）
lib/
├── abstract/              # 抽象接口层（新增：ProviderBase, ServiceBase）
├── base/                  # 基础类（已存在：ServiceBase, provider_base.dart）
│   └── provider_base.dart  # Provider基类（新增通用状态管理逻辑）
├── constants/             # 常量定义（新增：环境配置常量）
│   ├── app_constants.dart   # 现有常量
│   └── environment_config.dart  # 新增：环境配置（dev/staging/prod）
├── models/                # 数据模型（保持不变）
├── providers/             # 状态管理（新增：ProviderBase基类继承）
│   ├── base/             # Provider基类目录（新增）
│   │   ├── stateful_provider.dart  # 封装通用状态管理
│   │   └── provider_mixin.dart     # Provider混入类
│   ├── app_provider.dart    # 继承ProviderBase
│   ├── ai_provider.dart     # 继承ProviderBase
│   ├── values_provider.dart # 继承ProviderBase（已优化）
│   └── content_provider.dart # 继承ProviderBase
├── services/              # 业务服务层（新增：CacheManager, AuditLogger等）
│   ├── cache/            # 新增：缓存服务模块
│   │   └── cache_manager.dart  # LRU缓存管理器
│   ├── security/         # 现有：安全服务
│   │   └── security_service.dart  # 优化：AES-256加密，审计日志持久化
│   ├── logging/          # 新增：日志服务模块
│   │   ├── structured_logger.dart  # 结构化日志
│   │   └── error_reporter.dart    # Sentry错误上报
│   ├── monitoring/        # 新增：监控服务模块
│   │   ├── performance_monitor.dart  # 性能监控（增强）
│   │   └── apm_service.dart       # APM服务
│   ├── chinese_ocr/      # 现有：中文OCR（保持）
│   ├── storage/          # 现有：存储服务（保持）
│   ├── error/            # 现有：错误处理（保持）
│   └── image_processing/  # 新增：图像处理模块
│       ├── image_processor.dart  # 图像预处理流水线
│       └── webp_compressor.dart  # WebP压缩
├── utils/                 # 工具类（新增：性能工具、验证工具）
│   ├── performance/       # 新增：性能工具
│   ├── validation/        # 新增：输入验证工具
│   └── di/               # 新增：依赖注入配置
│       └── service_locator.dart  # get_it依赖注入容器
├── widgets/               # UI组件（重构：三层组织）
│   ├── atomic/          # 原子组件（按钮、输入框等）- 扩展
│   ├── molecular/       # 分子组件（卡片、表单等）- 扩展
│   └── organism/        # 有机体组件（完整UI块）- 新增
└── pages/                 # 页面（优化：拆分超大文件）
    └── [保持现有结构，拆分超大文件]

test/
├── unit/               # 单元测试（扩展）
├── widget/             # Widget测试（扩展）
├── integration/        # 集成测试（新增）
├── performance/        # 性能基准测试（新增）
└── mocks/             # Mock对象（扩展）

assets/
├── prompts/            # 保持
└── data/              # 新增：外部数据文件（如JSON配置）

.github/
└── workflows/          # 新增：CI/CD流水线配置
    ├── quality-check.yml  # 代码质量检查
    ├── test.yml          # 自动化测试
    └── coverage.yml      # 覆盖率报告
```

**Structure Decision**: 保留现有分层架构，重点优化和扩展：
1. 在现有结构基础上新增抽象层（ProviderBase）
2. 扩展services层，新增cache、logging、monitoring模块
3. 重构widgets层，按atomic/molecular/organism三层组织
4. 新增.github/workflows目录，建立CI/CD流水线
5. 保持models、pages、providers的现有结构，仅优化内容

## Complexity Tracking

> 本优化计划遵循SOLID、KISS、DRY、YAGNI原则，无需违反宪法原则。

| Violation | Why Needed | Simpler Alternative Rejected Because |
|------------|-------------|----------------------------------|
| N/A | N/A | 所有优化基于现有架构，保持简洁性和可维护性 |

**说明**: 本计划专注于质量提升和性能优化，不引入不必要的复杂性。所有新增模块（缓存、日志、监控）都是成熟实践的标准实现。

---

## Phase 1 Constitution Re-evaluation

**Date**: 2026-01-10
**Phase**: Design & Contracts (Phase 1)
**Status**: ✅ PASSED

### Design Decisions Evaluated

#### 1. Data Model Design (data-model.md)

| Principle | Decision | Compliance | Notes |
|-----------|-----------|-------------|-------|
| **SOLID - Single Responsibility** | 每个实体单一职责 | ✅ PASS | ProviderBase仅负责状态管理，CacheManager仅负责缓存等 |
| **SOLID - Open/Closed** | 支持扩展，不修改现有结构 | ✅ PASS | 通过抽象接口实现扩展 |
| **SOLID - Liskov Substitution** | ProviderBase可被子类替换 | ✅ PASS | 所有子类遵循基类契约 |
| **SOLID - Interface Segregation** | 接口职责单一 | ✅ PASS | 接口定义在contracts/api-contract.md中 |
| **SOLID - Dependency Inversion** | 依赖抽象而非具体实现 | ✅ PASS | 使用I*接口依赖注入 |
| **KISS** | 设计简洁直观 | ✅ PASS | 数据模型清晰，字段定义明确 |
| **DRY** | 避免重复 | ✅ PASS | 使用继承和组合减少重复 |
| **YAGNI** | 只实现必需功能 | ✅ PASS | 所有字段和关系都有实际用途 |

#### 2. API Contract Design (contracts/api-contract.md)

| Principle | Decision | Compliance | Notes |
|-----------|-----------|-------------|-------|
| **SOLID - Interface Segregation** | 9个独立接口，职责单一 | ✅ PASS | 每个接口专注于特定领域 |
| **SOLID - Dependency Inversion** | 高层模块依赖抽象接口 | ✅ PASS | 所有服务通过I*接口通信 |
| **KISS** | 方法签名清晰，易于理解 | ✅ PASS | 参数和返回值定义明确 |
| **DRY** | 避免重复定义 | ✅ PASS | 使用泛型和继承减少重复 |
| **YAGNI** | 只定义必需方法 | ✅ PASS | 无冗余方法 |

#### 3. Quickstart Guide (quickstart.md)

| Principle | Decision | Compliance | Notes |
|-----------|-----------|-------------|-------|
| **KISS** | 开发流程简洁清晰 | ✅ PASS | 15-30分钟完成首次设置 |
| **DRY** | 提供代码模板复用 | ✅ PASS | Common Tasks章节提供可复用代码 |
| **YAGNI** | 只覆盖核心场景 | ✅ PASS | 聚焦常用开发任务 |

### Overall Assessment

**Constitution Compliance**: ✅ PASSED

**Summary**:
- Phase 1设计完全遵循项目宪法原则
- 没有发现任何违反SOLID、KISS、DRY、YAGNI原则的设计决策
- 所有设计决策都基于现有架构，保持简洁性和可维护性
- 新增模块（缓存、日志、监控）采用成熟实践，符合行业标准
- 接口设计支持依赖注入，便于测试和扩展
- 文档清晰完整，降低新开发者上手门槛

**Risk Assessment**: LOW
- 所有设计决策都是低风险，易于实现和测试
- 没有引入未经验证的新技术或实验性架构
- 依赖库都是成熟、稳定的开源项目

**Recommendation**: PROCEED TO PHASE 2 (Implementation Tasks Generation)
