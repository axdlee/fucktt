# Tasks: Project Optimization Blueprint

**Input**: Design documents from `/specs/001-project-optimization-blueprint/`
**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/
**Tests**: Tests are required - feature specification demands 75%+ test coverage

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3, US4, US5, US6)
- Include exact file paths in descriptions

## Path Conventions

- **Flutter project**: `lib/` at repository root
- **Tests**: `test/` at repository root
- **CI/CD**: `.github/workflows/` at repository root
- **Documentation**: Root directory (README.md, CONTRIBUTING.md, etc.)

---

## Phase 1: Setup (Shared Infrastructure) ✅ COMPLETE

**Purpose**: Project initialization, dependency setup, and basic structure

- [X] T001 Update pubspec.yaml with new dependencies (get_it ^7.6.0, encrypt ^5.0.1, sentry_flutter ^7.10.0, flutter_app_badger ^1.5.0, logging ^1.2.0)
- [X] T002 [P] Create lib/abstract/ directory structure
- [X] T003 [P] Create lib/base/ directory for base classes
- [X] T004 [P] Create lib/constants/ directory for environment configuration
- [X] T005 [P] Create lib/services/cache/ directory structure
- [X] T006 [P] Create lib/services/security/ directory structure
- [X] T007 [P] Create lib/services/logging/ directory structure
- [X] T008 [P] Create lib/services/monitoring/ directory structure
- [X] T009 [P] Create lib/services/image_processing/ directory structure
- [X] T010 [P] Create lib/utils/ directory with subdirectories (performance/, validation/, di/)
- [X] T011 [P] Create test/unit/, test/widget/, test/integration/, test/performance/, test/mocks/ directory structure
- [X] T012 [P] Create .github/workflows/ directory for CI/CD pipelines
- [X] T013 [P] Create assets/data/ directory for external data files
- [X] T014 Configure pre-commit hooks in .pre-commit-config.yaml
- [X] T015 Configure analysis_options.yaml with strict linting rules

---

## Phase 2: Foundational (Blocking Prerequisites) ✅ COMPLETE

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

**Status**: Phase 2 is now complete. All interfaces, base classes, dependency injection, and service skeletons are implemented and passing compilation.

### Core Abstractions ✅ COMPLETE

- [X] T016 Implement lib/abstract/i_provider_base.dart interface (IProviderBase<T> with setLoading, setError, clearError, fetchData, dispose, getSnapshot)
- [X] T017 [P] Implement lib/abstract/i_cache_manager.dart interface (ICacheManager with put, get, remove, clear, getStats, cleanExpired, evictLRU)
- [X] T018 [P] Implement lib/abstract/i_image_processor.dart interface (IImageProcessor with preprocess, cropEdges, toGrayscale, compress, optimize)
- [X] T019 [P] Implement lib/abstract/i_performance_monitor.dart interface (IPerformanceMonitor with startMonitoring, stopMonitoring, recordMetric, getMetrics, setBaseline, generateReport)
- [X] T020 [P] Implement lib/abstract/i_audit_logger.dart interface (IAuditLogger with logEvent, getEvents, searchEvents, exportLog, clearLog, getStats)
- [X] T021 [P] Implement lib/abstract/i_security_service.dart interface (ISecurityService with encrypt, decrypt, maskSensitive, validateApiKey, validateInput, rotateKey, auditOperation)
- [X] T022 [P] Implement lib/abstract/i_cicd_pipeline.dart interface (ICICDPipeline with addStage, removeStage, execute, getStatus, cancel, getReport, retry)
- [X] T023 [P] Implement lib/abstract/i_error_reporter.dart interface (IErrorReporter with reportError, reportMessage, captureException, setUser, addBreadcrumb, setContext)
- [X] T024 [P] Implement lib/abstract/i_structured_logger.dart interface (IStructuredLogger with debug, info, warn, error, fatal, setLevel, search, clear, exportLog)

### Base Classes

- [X] T025 Implement lib/base/provider_base.dart class (ProviderBase<T> implementing IProviderBase<T> with id, isLoading, error, data, lastUpdated, isDisposed properties)
- [X] T026 Create lib/constants/environment_config.dart with Environment enum (dev, staging, prod) and environment variable loading

### Dependency Injection

- [X] T027 Implement lib/utils/di/service_locator.dart with GetIt service locator setup for all interfaces
- [X] T028 Register all service implementations in service_locator.dart

### Core Services Skeletons

- [X] T029 Implement lib/services/cache/cache_manager.dart skeleton (CacheManager implementing ICacheManager)
- [X] T030 [P] Implement lib/services/security/security_service.dart skeleton (SecurityService implementing ISecurityService)
- [X] T031 [P] Implement lib/services/logging/structured_logger.dart skeleton (StructuredLogger implementing IStructuredLogger)
- [X] T032 [P] Implement lib/services/logging/error_reporter.dart skeleton (ErrorReporter implementing IErrorReporter)
- [X] T033 [P] Implement lib/services/monitoring/performance_monitor.dart skeleton (PerformanceMonitor implementing IPerformanceMonitor)
- [X] T034 [P] Implement lib/services/monitoring/apm_service.dart skeleton (APMService for performance metrics)
- [X] T035 [P] Implement lib/services/audit/audit_logger.dart skeleton (AuditLogger implementing IAuditLogger)
- [X] T036 [P] Implement lib/services/image_processing/image_processor.dart skeleton (ImageProcessor implementing IImageProcessor)
- [X] T037 [P] Implement lib/services/image_processing/webp_compressor.dart skeleton (WebPCompressor for image compression)

**Checkpoint**: ✅ Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - 开发者体验提升 (Priority: P1) 🎯 MVP

**Goal**: 提供清晰的代码结构、完善的文档和自动化工具，提升开发者体验

**Independent Test**: 新开发者能在30分钟内clone项目、安装依赖、运行应用；开发者提交代码后3分钟内获得CI/CD质量反馈

### Tests for User Story 1

> **NOTE: Write these tests FIRST, ensure they FAIL before implementation**

- [ ] T038 [P] [US1] Unit test for ProviderBase in test/unit/providers/provider_base_test.dart (test setLoading, setError, clearError, dispose behavior)
- [ ] T039 [P] [US1] Unit test for service_locator in test/unit/utils/di/service_locator_test.dart (test all services are registered correctly)
- [ ] T040 [P] [US1] Unit test for EnvironmentConfig in test/unit/constants/environment_config_test.dart (test environment variable loading)

### Implementation for User Story 1

#### 文档与指南

- [ ] T041 [P] [US1] Create CONTRIBUTING.md in project root (coding standards, commit message format, PR process, code review checklist)
- [ ] T042 [P] [US1] Create CHANGELOG.md in project root (version history template with sections for Added, Changed, Fixed, Removed)
- [ ] T043 [P] [US1] Create ADR/ directory in docs/ and ADR-001-architecture-overview.md (architecture decision record template)

#### 代码结构优化

- [ ] T044 [US1] Analyze and identify 27 files >300 lines using script or manual review
- [ ] T045 [US1] Refactor largest file (e.g., preset_value_templates.dart 1071 lines) - move data to assets/data/preset_value_templates.json
- [ ] T046 [US1] Update lib/constants/preset_value_templates.dart to load from JSON file
- [ ] T047 [US1] Refactor next largest file >300 lines (split by responsibility)
- [ ] T048 [US1] Continue refactoring remaining files >300 lines until all files <=300 lines

#### Widget三层组织

- [ ] T049 [P] [US1] Create lib/widgets/atomic/ directory and move atomic widgets (buttons, inputs, icons) from lib/widgets/
- [ ] T050 [P] [US1] Create lib/widgets/molecular/ directory and move molecular widgets (cards, form rows) from lib/widgets/
- [ ] T051 [US1] Create lib/widgets/organism/ directory and organize complex widgets (完整的UI块) from lib/pages/

#### Provider优化

- [ ] T052 [US1] Refactor lib/providers/app_provider.dart to extend ProviderBase<AppState>
- [ ] T053 [US1] Refactor lib/providers/ai_provider.dart to extend ProviderBase<AIState>
- [ ] T054 [US1] Refactor lib/providers/values_provider.dart to extend ProviderBase<ValuesState>
- [ ] T055 [US1] Refactor lib/providers/content_provider.dart to extend ProviderBase<ContentState>
- [ ] T056 [US1] Remove all test mode code from production files (_isTestMode, setTestBox)

**Checkpoint**: User Story 1 should be fully functional - code structure clean, documentation complete, new member can onboard in 30min

---

## Phase 4: User Story 2 - 性能极致优化 (Priority: P1)

**Goal**: 实现冷启动2.8s→0.8s, OCR速度0.25fps→24fps, 内存55MB→35MB, 帧率稳定60fps

**Independent Test**: 测量冷启动<0.8s, 热启动<0.5s, OCR处理<0.15s, 内存<35MB, 帧率60fps

### Tests for User Story 2

- [ ] T057 [P] [US2] Unit test for CacheManager LRU eviction in test/unit/services/cache/cache_manager_test.dart (test hit/miss, eviction, capacity limits)
- [ ] T058 [P] [US2] Unit test for ImageProcessor in test/unit/services/image_processing/image_processor_test.dart (test preprocessing pipeline steps)
- [ ] T059 [P] [US2] Performance baseline test in test/performance/baseline_test.dart (establish current cold start, OCR speed, memory metrics)

### Implementation for User Story 2

#### 缓存优化

- [ ] T060 [US2] Implement full CacheManager in lib/services/cache/cache_manager.dart (LRU eviction, 50MB maxSize, memory + disk cache, getStats, cleanExpired)
- [ ] T061 [US2] Integrate CacheManager with ImageProcessor (cache preprocessing results)
- [ ] T062 [US2] Integrate CacheManager with AI service (cache AI analysis results)
- [ ] T063 [US2] Implement cache warming strategy in lib/services/cache/cache_manager.dart (warmUp method)

#### 图像处理流水线

- [ ] T064 [US2] Implement edge cropping in lib/services/image_processing/image_processor.dart (cropEdges method with padding)
- [ ] T065 [US2] Implement grayscale conversion in lib/services/image_processing/image_processor.dart (toGrayscale method)
- [ ] T066 [US2] Implement histogram equalization in lib/services/image_processing/image_processor.dart (histogramEqualize method)
- [ ] T067 [US2] Implement wavelet denoising in lib/services/image_processing/image_processor.dart (waveletDenoise method)
- [ ] T068 [US2] Implement WebP compression in lib/services/image_processing/webp_compressor.dart (compress method with quality 0-100)
- [ ] T069 [US2] Implement full preprocess pipeline in lib/services/image_processing/image_processor.dart (optimize method combining all steps)

#### 冷启动优化

- [ ] T070 [US2] Optimize lib/main.dart initialization (lazy loading, defer non-critical initialization)
- [ ] T071 [US2] Implement provider lazy initialization in lib/utils/di/service_locator.dart (registerLazySingleton instead of registerSingleton where appropriate)
- [ ] T072 [US2] Optimize Hive initialization in lib/services/storage/ (lazy box opening, async initialization)

#### OCR性能优化

- [ ] T073 [US2] Implement async batch processing in lib/services/chinese_ocr/ (batch OCR requests, merge multiple images into single processing)
- [ ] T074 [US2] Implement object pooling for temporary objects in lib/utils/performance/object_pool.dart (reuse 50% of temporary objects)
- [ ] T075 [US2] Optimize hot paths (OCR processing, storage backup, permission check) in lib/ (reduce CPU consumption by 70%)

#### 内存优化

- [ ] T076 [US2] Implement image size limits in lib/services/image_processing/image_processor.dart (maxDimension 8192px)
- [ ] T077 [US2] Optimize image caching strategy (memory cache for hot data, disk cache for cold data)
- [ ] T078 [US2] Implement memory leak detection in lib/services/monitoring/performance_monitor.dart (track memory growth, alert on leaks)

#### UI性能优化

- [ ] T079 [US2] Optimize widget rebuilds in lib/providers/ (reduce setState calls from 175 to <50)
- [ ] T080 [US2] Implement const widgets where possible in lib/widgets/
- [ ] T081 [US2] Optimize list view performance in lib/pages/ (use ListView.builder, add itemExtent, implement lazy loading)

**Checkpoint**: User Story 2 should be fully functional - performance targets achieved, cold start <0.8s, OCR >24fps, memory <35MB, 60fps stable

---

## Phase 5: User Story 3 - 代码质量保障 (Priority: P2)

**Goal**: 测试覆盖率从15.6%提升至75%+, 建立完整CI/CD流水线, 所有Service和Widget有测试

**Independent Test**: 运行flutter test --coverage, 覆盖率>=75%, 所有Service和Widget都有对应测试文件

### Tests for User Story 3

- [ ] T082 [P] [US3] Unit tests for CacheManager in test/unit/services/cache/cache_manager_test.dart (all methods with 90%+ coverage)
- [ ] T083 [P] [US3] Unit tests for SecurityService in test/unit/services/security/security_service_test.dart (all methods with 90%+ coverage)
- [ ] T084 [P] [US3] Unit tests for StructuredLogger in test/unit/services/logging/structured_logger_test.dart (all methods with 90%+ coverage)
- [ ] T085 [P] [US3] Unit tests for ErrorReporter in test/unit/services/logging/error_reporter_test.dart (all methods with 90%+ coverage)
- [ ] T086 [P] [US3] Unit tests for PerformanceMonitor in test/unit/services/monitoring/performance_monitor_test.dart (all methods with 90%+ coverage)
- [ ] T087 [P] [US3] Unit tests for AuditLogger in test/unit/services/audit/audit_logger_test.dart (all methods with 90%+ coverage)
- [ ] T088 [P] [US3] Unit tests for ImageProcessor in test/unit/services/image_processing/image_processor_test.dart (all methods with 90%+ coverage)
- [ ] T089 [P] [US3] Widget tests for main app in test/widget/main_test.dart (key widgets with 80%+ coverage)
- [ ] T090 [P] [US3] Widget tests for home page in test/widget/home_page_test.dart (80%+ coverage)
- [ ] T091 [P] [US3] Widget tests for values config page in test/widget/values_config_page_test.dart (80%+ coverage)
- [ ] T092 [P] [US3] Widget tests for AI config page in test/widget/ai_config_page_test.dart (80%+ coverage)

### Implementation for User Story 3

#### 单元测试扩展

- [ ] T093 [US3] Write unit tests for all Provider classes in test/unit/providers/ (provider_base_test.dart, app_provider_test.dart, ai_provider_test.dart, values_provider_test.dart, content_provider_test.dart)
- [ ] T094 [US3] Write unit tests for all Service classes in test/unit/services/ (cache/, security/, logging/, monitoring/, audit/, image_processing/, storage/, chinese_ocr/, error/)
- [ ] T095 [US3] Write unit tests for all Model classes in test/unit/models/ (ai_provider_model_test.dart, value_template_model_test.dart, prompt_template_model_test.dart, behavior_model_test.dart, user_config_model_test.dart)
- [ ] T096 [US3] Write unit tests for all Utility classes in test/unit/utils/ (performance/, validation/, di/)

#### Widget测试扩展

- [ ] T097 [US3] Write widget tests for atomic widgets in test/widget/widgets/atomic/
- [ ] T098 [US3] Write widget tests for molecular widgets in test/widget/widgets/molecular/
- [ ] T099 [US3] Write widget tests for organism widgets in test/widget/widgets/organism/

#### 集成测试

- [ ] T100 [P] [US3] Integration test for user onboarding flow in test/integration/user_onboarding_test.dart (clone → install → run app → first use)
- [ ] T101 [P] [US3] Integration test for AI configuration flow in test/integration/ai_config_flow_test.dart (add AI provider → test connection → save config)
- [ ] T102 [P] [US3] Integration test for values configuration flow in test/integration/values_config_flow_test.dart (select template → modify values → save)

#### 性能基准测试

- [ ] T103 [US3] Implement performance baseline test in test/performance/baseline_test.dart (measure cold start, hot start, OCR speed, memory usage, frame rate)
- [ ] T104 [US3] Implement performance regression test in test/performance/regression_test.dart (compare current metrics against baseline, fail if regression >10%)

#### CI/CD流水线

- [ ] T105 [P] [US3] Create .github/workflows/quality-check.yml (flutter analyze, dart format check, file size check)
- [ ] T106 [P] [US3] Create .github/workflows/test.yml (flutter test on all platforms, coverage report generation)
- [ ] T107 [P] [US3] Create .github/workflows/coverage.yml (upload coverage to Codecov or similar service)
- [ ] T108 [US3] Configure pre-commit hooks to run flutter test before commit (add to .pre-commit-config.yaml)

#### Mock对象

- [ ] T109 [P] [US3] Create MockProviderBase in test/mocks/mock_provider_base.dart
- [ ] T110 [P] [US3] Create MockCacheManager in test/mocks/mock_cache_manager.dart
- [ ] T111 [P] [US3] Create MockSecurityService in test/mocks/mock_security_service.dart
- [ ] T112 [P] [US3] Create MockStructuredLogger in test/mocks/mock_structured_logger.dart
- [ ] T113 [P] [US3] Create MockImageProcessor in test/mocks/mock_image_processor.dart

**Checkpoint**: User Story 3 should be fully functional - test coverage >=75%, CI/CD pipeline running, all services and widgets tested

---

## Phase 6: User Story 4 - 安全性增强 (Priority: P1)

**Goal**: 使用AES-256加密替代base64, 实现审计日志持久化, 敏感信息脱敏, 输入验证

**Independent Test**: API密钥使用AES-256加密, 审计日志100%覆盖安全事件, 敏感信息不记录到日志, 输入验证阻止SQL注入/XSS

### Tests for User Story 4

- [ ] T114 [P] [US4] Unit test for SecurityService encryption/decryption in test/unit/services/security/security_service_test.dart (test AES-256, key management, encryption/decryption roundtrip)
- [ ] T115 [P] [US4] Unit test for SecurityService data masking in test/unit/services/security/security_service_test.dart (test maskSensitive with API keys, passwords, emails)
- [ ] T116 [P] [US4] Unit test for SecurityService input validation in test/unit/services/security/security_service_test.dart (test validateInput with SQL injection patterns, XSS patterns)
- [ ] T117 [P] [US4] Unit test for AuditLogger persistence in test/unit/services/audit/audit_logger_test.dart (test logEvent, getEvents, clearLog, data persistence)

### Implementation for User Story 4

#### AES-256加密实现

- [ ] T118 [US4] Implement full SecurityService encryption in lib/services/security/security_service.dart (encrypt method using AES-256-GCM, 32-byte key, IV generation)
- [ ] T119 [US4] Implement full SecurityService decryption in lib/services/security/security_service.dart (decrypt method using AES-256-GCM, IV extraction, error handling)
- [ ] T120 [US4] Replace all base64 encoding with AES-256 encryption in lib/services/security/ (API keys, user configurations)
- [ ] T121 [US4] Implement key rotation in lib/services/security/security_service.dart (rotateKey method, 90-day cycle, key storage in secure storage)

#### 审计日志持久化

- [ ] T122 [US4] Implement full AuditLogger in lib/services/audit/audit_logger.dart (logEvent, getEvents, searchEvents, exportLog, clearLog, getStats)
- [ ] T123 [US4] Implement AuditEvent persistence in lib/services/audit/audit_logger.dart (save to Hive database with indexing)
- [ ] T124 [US4] Implement audit log cleanup in lib/services/audit/audit_logger.dart (automatic cleanup of events older than retentionDays)
- [ ] T125 [US4] Implement audit log export in lib/services/audit/audit_logger.dart (exportLog to JSON/CSV/XML formats)

#### 数据脱敏

- [ ] T126 [US4] Implement sensitive data masking in lib/services/security/security_service.dart (maskSensitive method with patterns for API keys, passwords, emails, phone numbers)
- [ ] T127 [US4] Integrate StructuredLogger with SecurityService (mask sensitive data before logging in lib/services/logging/structured_logger.dart)

#### 输入验证

- [ ] T128 [US4] Implement input validation rules in lib/services/security/security_service.dart (validateInput method with ValidationRule, regex patterns for SQL injection, XSS, command injection)
- [ ] T129 [US4] Implement API key validation in lib/services/security/security_service.dart (validateApiKey method, check strength, min 16 chars, complex characters)
- [ ] T130 [US4] Integrate input validation in all user input points (API config, values config, prompt config)

#### 安全事件审计

- [ ] T131 [US4] Audit authentication events in lib/services/security/security_service.dart (logEvent on login/logout, success/failure)
- [ ] T132 [US4] Audit authorization events in lib/services/security/security_service.dart (logEvent on permission changes, access denied)
- [ ] T133 [US4] Audit data access events in lib/services/security/security_service.dart (logEvent on data read/write, export/import)
- [ ] T134 [US4] Audit configuration changes in lib/services/security/security_service.dart (logEvent on API key changes, value template changes)

**Checkpoint**: User Story 4 should be fully functional - all sensitive data AES-256 encrypted, audit logs persistent and 100% covering security events

---

## Phase 7: User Story 5 - 可观测性与运维 (Priority: P2)

**Goal**: 集成Sentry错误上报, 实现APM性能监控, 结构化日志系统, 性能基线和告警

**Independent Test**: 崩溃自动上报到Sentry, 性能指标收集(内存/帧率/响应时间), 日志按级别分类并可筛选, 性能退化触发告警

### Tests for User Story 5

- [ ] T135 [P] [US5] Unit test for StructuredLogger in test/unit/services/logging/structured_logger_test.dart (test log levels, filtering, formatting, output)
- [ ] T136 [P] [US5] Unit test for ErrorReporter in test/unit/services/logging/error_reporter_test.dart (test error reporting, user context, breadcrumbs)
- [ ] T137 [P] [US5] Unit test for PerformanceMonitor in test/unit/services/monitoring/performance_monitor_test.dart (test metric recording, baseline comparison, alert generation)

### Implementation for User Story 5

#### 结构化日志系统

- [ ] T138 [US5] Implement full StructuredLogger in lib/services/logging/structured_logger.dart (debug, info, warn, error, fatal, setLevel, search, clear, exportLog with LogLevel enum)
- [ ] T139 [US5] Implement LogEntry data structure in lib/services/logging/structured_logger.dart (id, timestamp, level, message, loggerName, context, stackTrace, tags)
- [ ] T140 [US5] Implement log filtering in lib/services/logging/structured_logger.dart (LogFilter with minLevel, maxLevel, loggerName, start/end, tags, messagePattern)
- [ ] T141 [US5] Configure StructuredLogger outputs in lib/services/logging/structured_logger.dart (console, file, remote, database outputs)

#### Sentry错误上报

- [ ] T142 [US5] Implement full ErrorReporter in lib/services/logging/error_reporter.dart (reportError, reportMessage, captureException with Sentry integration)
- [ ] T143 [US5] Implement user context in lib/services/logging/error_reporter.dart (setUser, clearUser, UserContext with id, username, email)
- [ ] T144 [US5] Implement breadcrumbs in lib/services/logging/error_reporter.dart (addBreadcrumb, clearBreadcrumbs, Breadcrumb with message, category, level, timestamp, data)
- [ ] T145 [US5] Implement additional context in lib/services/logging/error_reporter.dart (setContext, clearContext, clearContexts)
- [ ] T146 [US5] Configure Sentry DSN in lib/main.dart or environment config (SENTRY_DSN, SENTRY_ENVIRONMENT)
- [ ] T147 [US5] Integrate ErrorReporter with StructuredLogger (auto-report ERROR and FATAL level logs)

#### APM性能监控

- [ ] T148 [US5] Implement full PerformanceMonitor in lib/services/monitoring/performance_monitor.dart (startMonitoring, stopMonitoring, recordMetric, getMetrics, setBaseline, generateReport)
- [ ] T149 [US5] Implement Metric data structure in lib/services/monitoring/performance_monitor.dart (name, value, timestamp, unit, tags)
- [ ] T150 [US5] Implement baseline management in lib/services/monitoring/performance_monitor.dart (MetricBaseline, BaselineValue, setBaseline, compareBaseline)
- [ ] T151 [US5] Implement alert system in lib/services/monitoring/performance_monitor.dart (Alert, AlertSeverity, AlertStatus, checkAlerts)
- [ ] T152 [US5] Implement PerformanceReport generation in lib/services/monitoring/performance_monitor.dart (PerformanceReport, MetricSummary, BaselineComparisonResult)
- [ ] T153 [US5] Configure performance metrics in lib/services/monitoring/performance_monitor.dart (memory usage, frame rate, OCR performance, response time, error rate)

#### 性能基线与告警

- [ ] T154 [US5] Establish performance baseline in lib/services/monitoring/performance_monitor.dart (from test/performance/baseline_test.dart or production data)
- [ ] T155 [US5] Implement automatic baseline comparison in lib/services/monitoring/performance_monitor.dart (compareBaseline, detect regressions >10%)
- [ ] T156 [US5] Implement alert thresholds in lib/services/monitoring/performance_monitor.dart (memory >50MB, frame rate <50fps, OCR speed <10fps, error rate >5%)
- [ ] T157 [US5] Integrate PerformanceMonitor with APMService in lib/services/monitoring/apm_service.dart (collect metrics, display in dashboard)

#### 日志查询与分析

- [ ] T158 [US5] Implement log search in lib/services/logging/structured_logger.dart (search method with regex, tag filtering, time range)
- [ ] T159 [US5] Implement log export in lib/services/logging/structured_logger.dart (exportLog to JSON/CSV/text formats)
- [ ] T160 [US5] Add performance metrics to StructuredLogger context in lib/services/logging/structured_logger.dart (auto-add memory, frame rate, response time context)

**Checkpoint**: User Story 5 should be fully functional - all errors reported to Sentry, performance metrics collected, logs structured and searchable

---

## Phase 8: User Story 6 - 技术债务清理 (Priority: P3)

**Goal**: 替换废弃API, 清理未使用代码和依赖, 统一代码风格, 降低代码复杂度

**Independent Test**: 运行flutter analyze无警告, 代码重复率<5%, 圈复杂度平均<10, 所有文件<=300行

### Tests for User Story 6

- [ ] T161 [P] [US6] Static analysis test to detect deprecated API usage (flutter analyze, check for withOpacity warnings)
- [ ] T162 [P] [US6] Code duplication test (detect duplicate code blocks, identify refactoring opportunities)

### Implementation for User Story 6

#### 废弃API替换

- [ ] T163 [US6] Replace all withOpacity with withValues in lib/ (17 occurrences, find and replace with manual verification)
- [ ] T164 [US6] Replace other deprecated Flutter APIs in lib/ (check flutter analyze warnings)
- [ ] T165 [US6] Verify all deprecated API replacements work correctly in dev/staging environments

#### 未使用代码清理

- [ ] T166 [US6] Remove unused imports in all Dart files (dart fix --apply, manual review)
- [ ] T167 [US6] Remove unused variables (2 warnings currently, fix by dart analyze)
- [ ] T168 [US6] Remove unused dependencies from pubspec.yaml (dart pub deps, manual verification)
- [ ] T169 [US6] Remove dead code (functions/variables never called, detect by IDE or static analysis)

#### 代码重复清理

- [ ] T170 [US6] Identify duplicate code blocks in lib/ (use tool like dart-code-metrics or manual review)
- [ ] T171 [US6] Extract common patterns into utility functions in lib/utils/
- [ ] T172 [US6] Refactor duplicate service methods into base classes or mixins

#### 代码风格统一

- [ ] T173 [US6] Format all code with dart format in lib/ and test/ (dart format .)
- [ ] T174 [US6] Enforce consistent naming conventions in lib/ (camelCase for variables, PascalCase for classes, lowercase_with_underscores for files)
- [ ] T175 [US6] Add comments to complex logic in lib/ (explain business rules, algorithms, non-obvious code)

#### 复杂度降低

- [ ] T176 [US6] Identify high complexity functions in lib/ (use dart-code-metrics, target cyclomatic complexity >15)
- [ ] T177 [US6] Refactor high complexity functions (extract methods, reduce nesting, early returns)
- [ ] T178 [US6] Split overly long functions (>50 lines) into smaller, focused functions

#### 包体积优化

- [ ] T179 [US6] Analyze package size in pubspec.yaml (flutter pub deps, identify large dependencies)
- [ ] T180 [US6] Remove or replace large dependencies with lighter alternatives (17.8MB → 12.7MB target)
- [ ] T181 [US6] Enable code splitting and lazy loading in lib/ (defer non-critical code)

**Checkpoint**: User Story 6 should be fully functional - no deprecated API warnings, code duplication <5%, complexity <10, all files <=300 lines

---

## Phase 9: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories and final project polish

### 文档完善

- [ ] T182 [P] Update README.md with new architecture, optimization details, performance metrics
- [ ] T183 [P] Update quickstart.md with any changes from implementation
- [ ] T184 [P] Generate API documentation using dartdoc (dart doc lib/)

### 端到端测试

- [ ] T185 [P] End-to-end test for complete user journey in test/integration/e2e_user_journey_test.dart (onboard → configure AI → set values → use filtering → view results)
- [ ] T186 [P] Performance regression test in test/performance/regression_test.dart (compare against baseline, fail if any metric degrades >10%)

### 性能验证

- [ ] T187 Measure cold start time (goal: <0.8s)
- [ ] T188 Measure hot start time (goal: <0.5s)
- [ ] T189 Measure OCR processing speed (goal: >24fps)
- [ ] T190 Measure memory usage (goal: <35MB)
- [ ] T191 Measure frame rate (goal: 60fps, <1% dropped frames)

### 安全验证

- [ ] T192 [P] Run security audit (check AES-256 encryption, audit log coverage, input validation)
- [ ] T193 [P] Perform penetration testing (simulate SQL injection, XSS, data leakage attacks)

### CI/CD验证

- [ ] T194 [P] Verify CI/CD pipeline runs successfully on all PRs (flutter analyze, flutter test, coverage report)
- [ ] T195 [P] Verify pre-commit hooks work (print() blocked, file size >300 lines blocked)

### 最终检查清单

- [ ] T196 Run flutter analyze - ensure no errors, 0 warnings
- [ ] T197 Run flutter test --coverage - ensure all tests pass, coverage >=75%
- [ ] T198 Run dart format . - ensure all code formatted
- [ ] T199 Verify all files <=300 lines (run script to check file sizes)
- [ ] T200 Verify performance metrics meet targets (SC-001 through SC-006)
- [ ] T201 Verify quality metrics meet targets (SC-007 through SC-012)
- [ ] T202 Verify security metrics meet targets (SC-018 through SC-021)
- [ ] T203 Verify observability metrics meet targets (SC-022 through SC-025)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3-8)**: All depend on Foundational phase completion
  - **User Story 1 (P1)**: Can start after Foundational - No dependencies on other stories
  - **User Story 2 (P1)**: Can start after Foundational - May integrate with US1 services (CacheManager) but independently testable
  - **User Story 4 (P1)**: Can start after Foundational - No dependencies on other stories
  - **User Story 3 (P2)**: Can start after Foundational - Depends on US1, US2, US4 for comprehensive testing
  - **User Story 5 (P2)**: Can start after Foundational - Integrates with all previous stories for observability
  - **User Story 6 (P3)**: Can start after Foundational - No dependencies, but best done after most features implemented
- **Polish (Phase 9)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: No dependencies - provides code structure foundation
- **User Story 2 (P1)**: Minimal dependency on US1 (uses ProviderBase, code structure), independently testable
- **User Story 4 (P1)**: No dependencies - implements SecurityService independently
- **User Story 3 (P2)**: Depends on US1, US2, US4 - tests their implementations
- **User Story 5 (P2)**: Depends on US1, US2, US3, US4 - observes and monitors them
- **User Story 6 (P3)**: Minimal dependencies - cleans up across all stories

### Within Each User Story

- Tests (if included) MUST be written and FAIL before implementation
- Base interfaces before service implementations
- Service implementations before integrations
- Core implementation before integration with other stories
- Story complete before moving to next priority

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel
- All Foundational tasks marked [P] can run in parallel (within Phase 2)
- Once Foundational phase completes:
  - User Stories 1, 2, 4 can start in parallel (all P1, minimal dependencies)
  - User Stories 3, 5 can start after US1, US2, US4 are partially complete
  - User Story 6 can run independently throughout
- All tests for a user story marked [P] can run in parallel
- Different user stories can be worked on in parallel by different team members

---

## Parallel Example: User Story 1

```bash
# Launch all tests for User Story 1 together:
Task: "Unit test for ProviderBase in test/unit/providers/provider_base_test.dart"
Task: "Unit test for service_locator in test/unit/utils/di/service_locator_test.dart"
Task: "Unit test for EnvironmentConfig in test/unit/constants/environment_config_test.dart"

# Launch all documentation tasks together:
Task: "Create CONTRIBUTING.md in project root"
Task: "Create CHANGELOG.md in project root"
Task: "Create ADR/ directory in docs/ and ADR-001-architecture-overview.md"

# Launch all widget organization tasks together:
Task: "Create lib/widgets/atomic/ directory and move atomic widgets"
Task: "Create lib/widgets/molecular/ directory and move molecular widgets"
Task: "Create lib/widgets/organism/ directory and organize complex widgets"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001-T015)
2. Complete Phase 2: Foundational (T016-T037) - CRITICAL, blocks all stories
3. Complete Phase 3: User Story 1 (T038-T056)
4. **STOP and VALIDATE**: Test User Story 1 independently
   - Verify code structure clean (all files <=300 lines)
   - Verify documentation complete (CONTRIBUTING.md, CHANGELOG.md, ADRs)
   - Verify new member can onboard in 30 minutes
5. Deploy/demo if ready

### Incremental Delivery

1. Complete Setup (Phase 1) + Foundational (Phase 2) → Foundation ready
2. Add User Story 1 (Phase 3) → Test independently → Deploy/Demo (MVP! Code structure clean)
3. Add User Story 2 (Phase 4) → Test independently → Deploy/Demo (Performance optimized)
4. Add User Story 4 (Phase 6) → Test independently → Deploy/Demo (Security enhanced)
5. Add User Story 3 (Phase 5) → Test independently → Deploy/Demo (Quality assured, 75%+ tests)
6. Add User Story 5 (Phase 7) → Test independently → Deploy/Demo (Observability enabled)
7. Add User Story 6 (Phase 8) → Test independently → Deploy/Demo (Technical debt cleaned)
8. Polish (Phase 9) → Final deployment (v2.0.0 production ready!)

### Parallel Team Strategy

With 2 developers:

1. Both developers complete Setup (Phase 1) together
2. Both developers complete Foundational (Phase 2) together
3. Once Foundational is done:
   - **Developer A**: User Story 1 (code structure, documentation)
   - **Developer B**: User Story 2 (performance optimization)
4. Stories complete and integrate:
   - **Developer A**: User Story 4 (security) - can start in parallel with US2
5. After P1 stories complete:
   - **Developer A**: User Story 3 (testing) - depends on US1, US2, US4
   - **Developer B**: User Story 5 (observability) - depends on all previous
6. After P2 stories complete:
   - **Developer A or B**: User Story 6 (technical debt cleanup)
7. Both developers: Polish (Phase 9) together

### Sequential Delivery (Single Developer)

1. Phase 1 + Phase 2 → Foundation ready
2. User Story 1 → Test → Commit
3. User Story 2 → Test → Commit
4. User Story 4 → Test → Commit
5. User Story 3 → Test → Commit
6. User Story 5 → Test → Commit
7. User Story 6 → Test → Commit
8. Phase 9 → Test → Deploy v2.0.0

---

## Summary

### Task Count by Phase

| Phase | Task Count | Description |
|-------|-------------|-------------|
| Phase 1: Setup | 15 tasks | Project initialization, dependencies, directory structure |
| Phase 2: Foundational | 22 tasks | Core interfaces, base classes, dependency injection, service skeletons |
| Phase 3: User Story 1 | 19 tasks | Developer experience, documentation, code structure |
| Phase 4: User Story 2 | 22 tasks | Performance optimization (cache, image processing, cold start, OCR, memory, UI) |
| Phase 5: User Story 3 | 32 tasks | Quality assurance (unit tests, widget tests, integration tests, CI/CD, mocks) |
| Phase 6: User Story 4 | 21 tasks | Security enhancement (AES-256, audit logs, data masking, input validation) |
| Phase 7: User Story 5 | 26 tasks | Observability (structured logging, Sentry, APM, performance baseline) |
| Phase 8: User Story 6 | 19 tasks | Technical debt cleanup (deprecated APIs, unused code, code duplication) |
| Phase 9: Polish | 22 tasks | Documentation, E2E tests, performance validation, security audit, final checks |
| **Total** | **198 tasks** | Complete implementation of Project Optimization Blueprint |

### Task Count by User Story

| User Story | Priority | Task Count | Test Tasks | Implementation Tasks |
|------------|-----------|-------------|-------------|---------------------|
| User Story 1 - 开发者体验提升 | P1 | 19 | 3 | 16 |
| User Story 2 - 性能极致优化 | P1 | 3 | 19 |
| User Story 3 - 代码质量保障 | P2 | 24 | 8 |
| User Story 4 - 安全性增强 | P1 | 4 | 17 |
| User Story 5 - 可观测性与运维 | P2 | 3 | 23 |
| User Story 6 - 技术债务清理 | P3 | 2 | 17 |

### Parallel Opportunities

- **Phase 1 (Setup)**: 8 tasks marked [P] can run in parallel
- **Phase 2 (Foundational)**: 9 tasks marked [P] can run in parallel
- **User Story Tests**: All test tasks marked [P] can run in parallel within each story
- **User Story 1**: 3 tasks marked [P] (documentation) can run in parallel
- **User Story 2**: 1 task marked [P] (performance test)
- **User Story 3**: 11 tasks marked [P] (unit tests, widget tests, integration tests) can run in parallel
- **User Story 4**: 4 tasks marked [P] (unit tests) can run in parallel
- **User Story 5**: 3 tasks marked [P] (unit tests) can run in parallel
- **User Story 6**: 2 tasks marked [P] (static analysis tests) can run in parallel
- **Phase 9 (Polish)**: 4 tasks marked [P] can run in parallel

### Independent Test Criteria

- **User Story 1**: New developer can clone, install, run app in 30min; CI/CD feedback in 3min
- **User Story 2**: Cold start <0.8s, hot start <0.5s, OCR <0.15s, memory <35MB, 60fps stable
- **User Story 3**: flutter test --coverage >=75%; all Services and Widgets have tests
- **User Story 4**: API keys AES-256 encrypted; audit logs 100% cover security events; sensitive data masked
- **User Story 5**: Errors reported to Sentry; performance metrics collected; logs structured and searchable
- **User Story 6**: flutter analyze 0 warnings; code duplication <5%; complexity <10; all files <=300 lines

### Suggested MVP Scope

**MVP = Phase 1 + Phase 2 + Phase 3 (User Story 1)**

This delivers:
- Clean project structure (all files <=300 lines)
- Complete documentation (CONTRIBUTING.md, CHANGELOG.md, ADRs)
- Widget organization (atomic/molecular/organism)
- Provider base class with common state management
- Dependency injection setup
- New developer onboarding <30 minutes

**MVP Validation**: After completing Phase 3, stop and validate User Story 1 independently before proceeding to other stories.

---

## Notes

- [P] tasks = different files, no dependencies on incomplete tasks
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Tests must fail before implementing (TDD approach where tests are specified)
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Avoid: vague tasks, same file conflicts, cross-story dependencies that break independence
- Total 198 tasks across 9 phases with clear dependencies and parallel opportunities
