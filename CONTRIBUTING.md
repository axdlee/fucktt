# 贡献指南

感谢您有兴趣为该项目做出贡献！本项目欢迎各种形式的贡献，包括但不限于代码、文档、错误报告和功能建议。

## 目录

- [行为准则](#行为准则)
- [如何贡献](#如何贡献)
- [开发流程](#开发流程)
- [代码规范](#代码规范)
- [提交信息格式](#提交信息格式)
- [Pull Request流程](#pull-request流程)
- [代码审查清单](#代码审查清单)

---

## 行为准则

- 尊重所有贡献者
- 建设性地反馈意见
- 接受不同的观点和意见
- 专注于对项目最有利的事项
- 对社区表示同理心

---

## 如何贡献

### 报告错误

如果您发现错误，请：

1. 在 [Issues](https://github.com/your-repo/value_filter/issues) 中搜索，确认该问题未被报告
2. 创建新的Issue，使用清晰的标题
3. 提供详细的描述，包括：
   - 复现步骤
   - 预期行为
   - 实际行为
   - 截图或视频（如果适用）
   - 环境信息（Flutter版本、操作系统等）

### 提出功能建议

1. 在Issues中搜索，确认该功能未被提议
2. 创建新的Issue，使用 `feature` 标签
3. 详细描述功能需求和用例
4. 如果可能，说明您愿意自己实现该功能

---

## 开发流程

### 环境设置

```bash
# 克隆项目
git clone https://github.com/your-repo/value_filter.git
cd value_filter

# 安装依赖
flutter pub get

# 运行代码生成（如果需要）
flutter packages pub run build_runner build

# 运行应用
flutter run
```

### 分支策略

- `main` - 稳定版本，可部署到生产环境
- `develop` - 开发分支，合并所有功能分支
- `feature/*` - 新功能分支
- `bugfix/*` - 错误修复分支
- `hotfix/*` - 紧急修复分支

### 创建功能分支

```bash
# 从develop创建新分支
git checkout develop
git pull origin develop
git checkout -b feature/your-feature-name
```

### 开发规范

1. **所有文件必须 <= 300行**
   - 超过300行的文件必须拆分为更小的模块
   - 使用Atomic Design模式组织widget（atomic/molecular/organism）

2. **运行测试**
   ```bash
   # 运行所有测试
   flutter test

   # 运行覆盖率测试
   flutter test --coverage
   ```

3. **代码格式化**
   ```bash
   # 格式化代码
   dart format .

   # 运行静态分析
   flutter analyze
   ```

4. **提交代码前**
   ```bash
   # Pre-commit hooks会自动运行
   # 如果未安装，请运行：
   flutter analyze
   flutter test
   dart format .
   ```

---

## 代码规范

### Dart/Flutter规范

1. **命名约定**
   - 类名使用 `PascalCase`：`class UserProvider {}`
   - 变量和方法使用 `camelCase`：`final userName = 'John';`
   - 常量使用 `lowerCamelCase`：`const maxRetryCount = 3;`
   - 私有成员使用前导下划线：`String _privateField;`
   - 文件名使用 `lowercase_with_underscores`：`user_provider.dart`

2. **文件组织**
   - 所有文件 <= 300行
   - 一个文件只包含一个主要类
   - 相关的辅助类放在单独文件中
   - 使用目录结构组织代码（lib/pages/, lib/widgets/, lib/services/, etc.）

3. **Provider模式**
   - 所有Provider必须继承自 `ProviderBase<T>`
   - 状态封装在不可变的State模型类中
   - 使用 `updateData(data!.copyWith(...))` 更新状态
   - 使用 `setLoading()`, `setError()`, `clearError()` 管理加载和错误状态

4. **Widget组织**
   - 使用Atomic Design模式：
     - `lib/widgets/atomic/` - 基础组件（Button, Input, Icon）
     - `lib/widgets/molecular/` - 组合组件（Card, FormRow）
     - `lib/widgets/organism/` - 完整UI块（完整的页面section）

5. **依赖管理**
   - 优先使用现有的库，避免重复造轮子
   - 新增依赖需在PR中说明理由
   - 定期清理未使用的依赖

### 注释规范

1. **公共API必须有文档注释**
   ```dart
   /// 分析内容并返回过滤结果
   ///
   /// [content] - 要分析的内容
   /// [contentType] - 内容类型
   /// 返回分析结果，如果分析失败则返回null
   Future<ContentAnalysisResult?> analyzeContent({
     required String content,
     required ContentType contentType,
   }) async { ... }
   ```

2. **复杂逻辑必须有注释**
   ```dart
   // 使用LRU算法淘汰缓存条目
   // 优先淘汰最久未使用的条目，然后是访问频率最低的
   _evictLRUEntries();
   ```

3. **注释语言与代码语言保持一致**
   - 中文代码使用中文注释
   - 英文代码使用英文注释

---

## 提交信息格式

### Conventional Commits规范

我们使用 [Conventional Commits](https://www.conventionalcommits.org/) 规范：

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Type类型

- `feat` - 新功能
- `fix` - 错误修复
- `docs` - 文档更新
- `style` - 代码格式（不影响功能）
- `refactor` - 代码重构
- `perf` - 性能优化
- `test` - 测试相关
- `chore` - 构建/工具相关

### Scope示例

- `provider` - Provider相关
- `widget` - Widget相关
- `service` - Service相关
- `model` - Model相关
- `page` - Page相关

### 提交示例

```bash
# 新功能
git commit -m "feat(ai): add OpenAI service support"

# 错误修复
git commit -m "fix(provider): resolve memory leak in cache cleanup"

# 文档更新
git commit -m "docs(readme): update installation instructions"

# 重构
git commit -m "refactor(values): split large file into smaller modules"
```

### 不接受的提交信息

```
❌ "update code"
❌ "fix bug"
❌ "wip"
❌ "test"
```

### 必须包含的提交信息

```
✅ "feat(ai): add OpenAI service support"
✅ "fix(provider): resolve memory leak in cache cleanup"
✅ "docs(readme): update installation instructions"
```

---

## Pull Request流程

### 创建Pull Request

1. 确保您的分支与 `develop` 同步
   ```bash
   git checkout develop
   git pull origin develop
   git checkout feature/your-feature
   git rebase develop
   ```

2. 推送到远程仓库
   ```bash
   git push origin feature/your-feature
   ```

3. 在GitHub上创建Pull Request：
   - 目标分支：`develop`
   - 标题遵循提交信息格式
   - 在描述中说明更改内容

### PR模板

创建PR时会显示以下模板：

```markdown
## 更改类型
- [ ] 新功能 (feat)
- [ ] 错误修复 (fix)
- [ ] 文档更新 (docs)
- [ ] 重构 (refactor)
- [ ] 性能优化 (perf)

## 描述
简要描述此PR的目的和实现方式。

## 关联Issue
Closes #(issue number)

## 测试
- [ ] 已添加单元测试
- [ ] 已添加Widget测试
- [ ] 已添加集成测试
- [ ] 所有测试通过

## 检查清单
- [ ] 所有文件 <= 300行
- [ ] 代码已格式化 (`dart format .`)
- [ ] 无编译错误 (`flutter analyze`)
- [ ] 所有测试通过 (`flutter test`)
- [ ] 测试覆盖率 >= 75% (如果适用)
- [ ] 更新了相关文档
```

---

## 代码审查清单

### 代码质量

- [ ] 代码遵循项目编码规范
- [ ] 所有文件 <= 300行
- [ ] 代码已格式化
- [ ] 无编译错误和警告
- [ ] 复杂逻辑有注释

### 测试

- [ ] 新功能有对应的单元测试
- [ ] Widget有对应的Widget测试
- [ ] 集成测试覆盖关键流程
- [ ] 所有测试通过
- [ ] 测试覆盖率 >= 75%

### 文档

- [ ] 公共API有文档注释
- [ ] README已更新（如果需要）
- [ ] CHANGELOG已更新
- [ ] 重大更改有ADR记录

### 性能

- [ ] 无明显性能退化
- [ ] 避免不必要的Widget重建
- [ ] 正确使用const构造函数
- [ ] 列表使用ListView.builder

### 安全

- [ ] 敏感数据已加密
- [ ] 输入已验证
- [ ] 无硬编码的密钥或密码
- [ ] 审计日志已记录安全事件

---

## 获取帮助

如果您有任何问题：

- 提问前，请先搜索[Issues](https://github.com/your-repo/value_filter/issues)
- 创建新的Issue，使用 `question` 标签
- 加入我们的[讨论区](https://github.com/your-repo/value_filter/discussions)

---

再次感谢您的贡献！🎉
