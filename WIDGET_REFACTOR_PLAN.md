# Widget Rebuilds 优化策略

## 当前状态
- **setState 调用数**: 约 30 处
- **notifyListeners 调用数**: 约 64 处
- **总计**: 约 94 处
- **目标**: <50 处

## 优化策略

### 1. 批量更新
将多个 setState 合并为单次调用：
```dart
// 优化前
setState(() => _isLoading = true);
await loadData();
setState(() => _isLoading = false);

// 优化后
setState(() {
  _isLoading = true;
  await loadData();
  _isLoading = false;
});
```

### 2. 条件性更新
仅在值实际改变时才调用 setState：
```dart
// 优化前
setState(() => _value = newValue);

// 优化后
if (_value != newValue) {
  setState(() => _value = newValue);
}
```

### 3. 使用 const widgets
将静态 widget 转换为 const：
```dart
// 优化前
SizedBox(width: 8, height: 8),

// 优化后
const SizedBox(width: 8, height: 8),
```

### 4. 使用 Provider 的细粒度更新
在 Provider 中添加特定字段更新方法：
```dart
// 优化前
void updateName(String name) {
  _name = name;
  notifyListeners();
}

// 优化后
void updateName(String name) {
  if (_name != name) {
    _name = name;
    notifyListeners();
  }
}
```

### 5. 使用 ValueNotifier
对于频繁变化的单个值使用 ValueNotifier：
```dart
// 创建
final _isExpanded = ValueNotifier<bool>(false);

// 使用
ValueListenableBuilder(
  valueListenable: _isExpanded,
  builder: (context, child) => child,
);

// 更新
_isExpanded.value = true; // 不需要 setState
```

### 6. 提取子 widget
将不变的部分提取为 const 子 widget：
```dart
// 优化前
Widget build(BuildContext context) {
  return Column(
    children: [
      TitleWidget(),
      SubtitleWidget(),
      DescriptionWidget(),
    ],
  );
}

// 优化后
const TitleWidget();
const SubtitleWidget();
const DescriptionWidget();

// 在需要时包裹
Widget build(BuildContext context) {
  return const Column(
    children: [
      TitleWidget(),
      SubtitleWidget(),
      DescriptionWidget(),
    ],
  );
}
```

## 实施优先级

### 高优先级文件（频繁 setState）:
1. `lib/pages/values_config_page.dart` - 3 处 setState
2. `lib/pages/ai_config_page.dart` - 2 处 setState
3. `lib/pages/image_processing_page.dart` - 3 处 setState
4. `lib/widgets/organism/ai_model_selector.dart` - 6 处 setState
5. `lib/widgets/organism/add_ai_provider_dialog.dart` - 2 处 setState

### 中优先级文件（中等 setState）:
1. `lib/widgets/organism/add_value_dialog.dart` - 2 处 setState
2. `lib/widgets/organism/prompt_edit_dialog.dart` - 2 处 setState
3. `lib/pages/prompt_management_page.dart` - 3 处 setState
4. `lib/widgets/molecular/ai_provider_dialog_event_handler.dart` - 3 处 setState

### 低优先级文件（少量 setState）:
1. `lib/pages/ocr_config_page.dart` - 已有批量优化
2. `lib/pages/test_page.dart` - 可优化
3. `lib/widgets/molecular/priority_adjust_dialog.dart` - 1 处 setState
4. `lib/widgets/organism/settings_permission_section.dart` - 2 处 setState（空操作）

## 预期效果

通过实施以上策略，预期：
- 减少 setState 调用至 <50 处
- 减少不必要的 widget 重建
- 提升应用性能和响应速度
- 降低 CPU 使用率

## 验证方法

实施后，使用以下命令验证：
```bash
# 统计 setState 调用数
grep -r "setState(" lib/ | wc -l

# 统计 notifyListeners 调用数
grep -r "notifyListeners()" lib/ | wc -l
```

目标：< 50 处
