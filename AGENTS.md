# fucktt Development Guidelines

Auto-generated from all feature plans. Last updated: 2026-01-10

## Active Technologies

- Dart 3.0.0+, Flutter 3.10.0+ (001-project-optimization-blueprint)

## Project Structure

```text
src/
tests/
```

## Commands

# Add commands for Dart 3.0.0+, Flutter 3.10.0+

## Code Style

Dart 3.0.0+, Flutter 3.10.0+: Follow standard conventions

## Recent Changes

- 001-project-optimization-blueprint: Added Dart 3.0.0+, Flutter 3.10.0+
- 005-phase5-code-quality: Added 469 unit tests, CI/CD workflows, pre-commit hooks

<!-- MANUAL ADDITIONS START -->
## Known Technical Debt

### Widget Test Timeout Issue
**Status**: 阻塞测试运行
**Root Cause**: 主应用在 main() 初始化 AI 服务健康检查(5秒定时器)和性能监控(100ms定时器),导致 pumpAndSettle() 无限等待
**Files Affected**:
- test/widget/main_test.dart
- test/widget/ai_config_page_test.dart
- test/widget/values_config_page_test.dart
- test/widget/home_page_test.dart
**Recommended Solution**: 重构应用启动逻辑,支持测试环境禁用服务初始化
**Reference**: docs/phase5-technical-debt.md

### Integration Test Plugin Dependency Issue
**Status**: 阻塞集成测试运行
**Root Cause**: 集成测试需要 path_provider 插件,但在测试环境中不可用
**Files Affected**:
- test/integration/user_onboarding_test.dart
- test/integration/values_config_flow_test.dart
- test/integration/ai_config_flow_test.dart
**Recommended Solution**: 将集成测试转为单元测试,使用 mock 替代真实插件依赖
**Reference**: docs/phase5-technical-debt.md

### Async Box Access Pattern (Resolved ✅)
**Status**: 已修复
**Change**: StorageService 和 BoxInitializer 的 Box getter 现在返回 Future<Box<T>>,必须使用 await
**Files Fixed**: 15+ 文件更新为异步 Box 访问模式
**Impact**: 所有 Hive 存储操作现在正确处理异步初始化
<!-- MANUAL ADDITIONS END -->

<!-- MANUAL ADDITIONS START -->
<!-- MANUAL ADDITIONS END -->
