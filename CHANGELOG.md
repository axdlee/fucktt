# Changelog

本文档记录项目的所有重要变更。格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)。

## [Unreleased]

### 新增

### 变更

### 修复

### 移除

---

## [2.0.0-alpha] - 2026-01-10

### 新增

- 实现ProviderBase<T>基础类，统一状态管理模式
- 创建AppState、AIState、ValuesState、ContentState状态模型
- 重构app_provider.dart使用ProviderBase<AppState>
- 重构ai_provider.dart使用ProviderBase<AIState>
- 重构values_provider.dart使用ProviderBase<ValuesState>
- 重构content_provider.dart使用ProviderBase<ContentState>
- 移除所有Provider中的测试模式代码（_isTestMode、_testBox、setTestBox）
- 创建CONTRIBUTING.md贡献指南
- 创建CHANGELOG.md版本历史模板

### 变更

- 所有Provider现在继承ProviderBase<T>而不是ChangeNotifier
- 状态封装在不可变的State模型类中
- 使用updateData(data!.copyWith(...))更新状态
- 使用setLoading()、setError()、clearError()管理加载和错误状态

### 修复

- 修复values_provider.dart中UserValuesProfile重复定义问题
- 修复isInitialized getter使用方式（使用data?.isInitialized ?? false）

### 移除

- 移除app_provider.dart中的测试模式代码
- 移除ai_provider.dart中的测试模式代码
- 移除values_provider.dart中的测试模式代码
- 移除content_provider.dart中的测试模式代码

---

## [1.0.0-alpha] - 初始版本

### 新增

- 项目基础架构
- 数据模型和存储层
- AI接口管理系统
- 状态管理和Provider
- 主应用界面
- 基础UI组件

### 开发中功能

- 价值观配置界面
- AI服务配置页面
- 内容获取模块
- 悬浮操作界面
- AI记忆学习系统

---

## 版本格式说明

本项目使用 [语义化版本](https://semver.org/lang/zh-CN/)。

格式：`主版本号.次版本号.修订号`（MAJOR.MINOR.PATCH）

- **主版本号（MAJOR）**：不兼容的API变更
- **次版本号（MINOR）**：向后兼容的功能性新增
- **修订号（PATCH）**：向后兼容的问题修正

### 预发布版本标识

- `alpha`：内部测试版本，不稳定
- `beta`：公开测试版本，功能基本完整
- `rc`：发布候选版本，准备正式发布
- 无标识：正式发布版本

示例：
- `2.0.0-alpha` - 2.0.0的alpha版本
- `2.0.0-beta.1` - 2.0.0的第一个beta版本
- `2.0.0` - 2.0.0正式版本

---

## 变更类型说明

### 新增（Added）
- 新功能
- 新文件或目录
- 新配置选项

### 变更（Changed）
- 现有功能的修改
- API接口变更（向后兼容）
- 性能优化
- 文档更新

### 修复（Fixed）
- Bug修复
- 错误处理改进
- 边界情况修复

### 移除（Removed）
- 移除的功能或代码
- 废弃的API
- 未使用的依赖

---

## 如何更新CHANGELOG

添加新变更时，请遵循以下步骤：

1. 在`[Unreleased]`部分添加相应类型的变更
2. 使用简洁的描述，说明变更内容
3. 关联相关的Issue或PR编号

### 示例

```markdown
## [Unreleased]

### 新增
- feat(ai): 添加DeepSeek AI服务支持 (#123)
- feat(widget): 新增价值观配置卡片组件 (#124)

### 修复
- fix(provider): 修复AI服务状态未正确更新问题 (#125)
- fix(storage): 修复Hive数据库初始化失败问题 (#126)

### 变更
- refactor(values): 重构价值观模板为Atomic Design模式 (#127)
```

---

## 发布流程

1. 更新CHANGELOG.md中的`[Unreleased]`部分
2. 将`[Unreleased]`部分移至新的版本号下
3. 更新`pubspec.yaml`中的版本号
4. 提交并打tag
5. 发布到GitHub Releases

```bash
# 提交CHANGELOG
git add CHANGELOG.md
git commit -m "docs(changelog): update for v2.0.0"

# 打tag
git tag -a v2.0.0 -m "Release v2.0.0"

# 推送
git push origin main
git push origin v2.0.0
```

---

## 相关链接

- [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)
- [语义化版本](https://semver.org/lang/zh-CN/)
- [CONTRIBUTING.md](./CONTRIBUTING.md)
