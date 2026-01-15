# Pre-commit Hooks 使用说明

本项目已配置 pre-commit hooks,在每次提交前自动进行代码质量检查。

## 安装状态

✅ Pre-commit hook 已安装到 `.git/hooks/pre-commit`

## 检查项目

每次提交前会执行以下检查:

### 1. 代码格式化检查
- 命令: `dart format --output=none --set-exit-if-changed lib/ test/`
- 失败时: 需要运行 `dart format .`

### 2. 代码分析检查
- 命令: `flutter analyze`
- 失败时: 需要修复静态分析错误

### 3. 生产代码 print() 检查
- 扫描: `lib/` 目录中的 `*.dart` 文件
- 规则: 不允许使用 `print()`,应使用结构化日志
- 豁免方法: 在同一行添加 `// ignore-print` 注释
- 失败时: 需要移除 print() 语句或使用日志

### 4. 生产代码 debugPrint() 检查
- 扫描: `lib/` 目录中的 `*.dart` 文件
- 规则: 不允许使用 `debugPrint()`,应使用结构化日志
- 豁免方法: 在同一行添加 `// ignore-debug` 注释
- 失败时: 需要移除 debugPrint() 语句或使用日志

### 5. 大文件检查 (警告)
- 规则: 单个文件 >500 行时发出警告
- 行为: ⚠️ 警告,不阻止提交
- 建议: 考虑重构为更小的文件

### 6. TODO 注释检查 (警告)
- 扫描: `lib/` 目录中的 `TODO` 注释
- 行为: ⚠️ 警告,显示前 10 个 TODO,不阻止提交
- 建议: 提交前处理 TODO 事项

### 7. 单元测试运行 (可选)
- 环境变量: `RUN_TESTS=true`
- 命令: `flutter test test/unit/`
- 失败时: 需要修复失败的测试
- 默认: 不运行 (为加快提交速度)

### 8. 测试覆盖率检查 (可选)
- 环境变量: `CHECK_COVERAGE=true`
- 检查: `coverage/lcov.info` 文件是否存在
- 行为: ⚠️ 警告,提醒生成覆盖率报告
- 默认: 不运行

## 使用方法

### 正常提交 (仅快速检查)
```bash
git commit -m "Your commit message"
```

### 提交前运行所有检查
```bash
RUN_TESTS=true CHECK_COVERAGE=true git commit -m "Your commit message"
```

### 跳过所有 pre-commit 检查 (不推荐)
```bash
git commit --no-verify -m "Your commit message"
```

### 临时跳过 print/debugPrint 检查
在同一行添加注释:
```dart
print("debug info"); // ignore-print
debugPrint("debug info"); // ignore-debug
```

### 永久跳过某些检查
编辑 `.git/hooks/pre-commit` 脚本,注释掉不需要的检查块。

## 工作流程建议

### 日常开发
```bash
# 1. 修改代码后格式化
dart format .

# 2. 本地运行分析(可选)
flutter analyze

# 3. 运行相关测试(可选)
flutter test test/unit/specific_test.dart

# 4. 提交(pre-commit 自动检查)
git add .
git commit -m "feat: add new feature"
```

### 提交前完整检查
```bash
# 1. 生成覆盖率报告
flutter test --coverage test/unit/

# 2. 运行完整检查
RUN_TESTS=true CHECK_COVERAGE=true git commit -m "chore: update code with tests"
```

### 持续集成环境
CI/CD workflows (`.github/workflows/`) 会自动运行:
- 代码格式化检查
- 代码分析检查
- 所有测试
- 生成覆盖率报告

## 检查输出示例

### 成功输出
```
🔍 Running pre-commit checks...
📝 Checking code formatting...
✅ Code formatting check passed
🔎 Running flutter analyze...
✅ Code analysis passed
🚫 Checking for print() statements in production code...
✅ No print() statements found
🚫 Checking for debugPrint() statements in production code...
✅ No debugPrint() statements found
📏 Checking for large files (>500 lines)...
✅ No large files found
📋 Checking for TODO comments...
✅ No TODO comments found

✅ All pre-commit checks passed!
```

### 失败输出示例
```
🔍 Running pre-commit checks...
📝 Checking code formatting...
❌ Error: Code not formatted. Run 'dart format .' to fix.
```

## 自定义检查

如需修改检查规则,编辑 `.git/hooks/pre-commit` 脚本:

```bash
# 编辑脚本
vim .git/hooks/pre-commit

# 确保脚本可执行
chmod +x .git/hooks/pre-commit
```

## 注意事项

1. **性能考虑**: 默认不运行测试,以提高提交速度
2. **团队协作**: pre-commit hooks 仅在本地运行,不会自动同步到团队
3. **CI/CD 检查**: GitHub Actions 会运行完整测试套件,确保 PR 质量
4. **覆盖率目标**: 项目目标是 75% 覆盖率,提交时可关注

## 相关文档

- [CI/CD Workflows](../.github/workflows/README.md)
- [测试指南](../../README.md#测试)
- [代码规范](../../README.md#开发指南)
