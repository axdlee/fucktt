// ignore_for_file: prefer_const_declarations, prefer_const_constructors, prefer_final_locals, prefer_final_fields, curly_braces_in_flow_control_structures, unawaited_futures, use_build_context_synchronously, sort_child_properties_last, unnecessary_brace_in_string_interps, valid_regexps, prefer_single_quotes, dangling_library_doc_comments, unnecessary_library_name, prefer_null_aware_operators, depend_on_referenced_packages, avoid_print
/// Widget 性能优化指南
///
/// 提供优化 Flutter 应用性能的实用函数和指南
library widget_performance_utils;

import 'package:flutter/widgets.dart';

/// Widget Rebuild 计数器（用于调试）
///
/// 跟踪 setState 调用次数
class RebuildCounter {
  static final Map<String, int> _counts = {};
  static final Map<String, int> _notifyCounts = {};

  /// 增加 setState 计数
  static void incrementState(String widgetName) {
    _counts[widgetName] = (_counts[widgetName] ?? 0) + 1;
  }

  /// 增加 notifyListeners 计数
  static void incrementNotify(String providerName) {
    _notifyCounts[providerName] = (_notifyCounts[providerName] ?? 0) + 1;
  }

  /// 获取统计信息
  static Map<String, dynamic> getStats() {
    final totalStates = _counts.values.fold(0, (a, b) => a + b);
    final totalNotifies = _notifyCounts.values.fold(0, (a, b) => a + b);

    return {
      'setState_calls': _counts,
      'notifyListeners_calls': _notifyCounts,
      'total_setState': totalStates,
      'total_notifyListeners': totalNotifies,
      'target': 50,
      'within_target': totalStates < 50 && totalNotifies < 50,
    };
  }

  /// 重置计数器
  static void reset() {
    _counts.clear();
    _notifyCounts.clear();
  }

  /// 打印统计信息
  static void printStats() {
    final stats = getStats();
    print('========== Widget Rebuild 统计 ==========');
    print('setState 调用总数: ${stats['total_setState']} (目标: <50)');
    print('notifyListeners 调用总数: ${stats['total_notifyListeners']} (目标: <50)');
    print('达到目标: ${stats['within_target'] ? "✅ 是" : "❌ 否"}');
    print('');

    print('Top setState 调用:');
    final sortedStates = (stats['setState_calls'] as Map<String, int>)
        .entries
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final entry in sortedStates.take(10)) {
      print('  ${entry.key}: ${entry.value} 次');
    }

    print('');
    print('Top notifyListeners 调用:');
    final sortedNotifies = (stats['notifyListeners_calls'] as Map<String, int>)
        .entries
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final entry in sortedNotifies.take(10)) {
      print('  ${entry.key}: ${entry.value} 次');
    }

    print('====================================');
  }
}

/// 批量更新状态
///
/// 将多个状态更新合并为单次 setState 调用
/// 减少不必要的 widget 重建
class BatchedStateUpdater {
  bool _hasUpdates = false;
  final VoidCallback? _onComplete;

  BatchedStateUpdater({VoidCallback? onComplete}) : _onComplete = onComplete;

  /// 标记有更新待提交
  void markUpdate() {
    _hasUpdates = true;
  }

  /// 批量执行所有更新
  ///
  /// 使用方式：
  /// ```dart
  /// final updater = BatchedStateUpdater();
  /// updater.markUpdate(); // 标记需要更新
  /// updater.commit(setState);
  /// ```
  void commit(void Function(void Function()) setStateFn) {
    if (!_hasUpdates) return;

    // 调用外部传入的 setState 函数来执行更新
    // 用户需要在 setStateFn 的回调中实现具体的更新逻辑
    setStateFn(() {
      // 更新逻辑在回调中执行
    });

    _hasUpdates = false;
    _onComplete?.call();
  }

  /// 检查是否有待处理的更新
  bool get hasUpdates => _hasUpdates;
}

/// 条件性更新状态
///
/// 仅在值实际改变时才调用 setState
class ConditionalStateUpdater {
  final Map<String, dynamic> _values = {};

  /// 尝试更新状态
  ///
  /// 返回 true 如果值确实改变了
  bool update(
      String key, dynamic newValue, void Function(void Function()) setStateFn) {
    if (_values[key] == newValue) {
      return false;
    }
    _values[key] = newValue;
    setStateFn(() {
      // 更新逻辑在回调中执行
    });
    return true;
  }

  /// 获取当前值
  dynamic getValue(String key) => _values[key];
}

/// 提取为 const Widget 的指导原则
///
/// 用于将动态 Widget 转换为 const Widget
class ConstWidgetExtractor {
  /// 检查 Widget 是否可以转换为 const
  ///
  /// 规则:
  /// - 不使用外部变量
  /// - 不使用回调
  /// - 所有参数都是字面量
  static bool canBeConst(Widget widget) {
    // 简化检查：实际应使用 AST 分析
    // 这里返回 false 表示需要进一步分析
    return false;
  }

  /// 常见的可以 const 化的模式
  static const List<String> constPatterns = [
    'SizedBox', // 当尺寸固定时
    'Padding', // 当 padding 固定时
    'EdgeInsets', // 当 margin 固定时
    'BorderRadius', // 当 radius 固定时
    'Color', // 当颜色固定时
    'TextStyle', // 当样式固定时
    'Icon', // 当图标和数据源固定时
    'Text', // 当文本固定时
  ];
}

/// ListView 性能优化器
///
/// 提供 ListView 构建的最佳实践
class ListViewOptimizer {
  /// 创建优化的 ListView
  ///
  /// 使用 builder 和 itemExtent 减少重建开销
  static Widget builder({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    required double itemExtent,
    ScrollController? controller,
    ScrollPhysics? physics,
    EdgeInsets? padding,
    bool? shrinkWrap,
  }) {
    return ListView.builder(
      controller: controller,
      physics: physics,
      padding: padding,
      shrinkWrap: shrinkWrap ?? false,
      // 关键优化：指定 itemExtent 减少 layout 计算
      itemExtent: itemExtent,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }

  /// 创建优化的 ListView（带分隔线）
  ///
  /// 自动添加分隔线，保持 const
  static Widget separatedBuilder({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    required double itemExtent,
    required Widget separator,
    ScrollController? controller,
    ScrollPhysics? physics,
    EdgeInsets? padding,
  }) {
    // 计算实际 item 数量（分隔线数量 = itemCount - 1）
    final totalItems = itemCount * 2 - 1;

    return ListView.builder(
      controller: controller,
      physics: physics,
      padding: padding,
      itemExtent: itemExtent,
      itemCount: totalItems,
      itemBuilder: (context, index) {
        if (index.isEven) {
          // 偶数索引：数据项
          return itemBuilder(context, index ~/ 2);
        } else {
          // 奇数索引：分隔线
          return separator;
        }
      },
    );
  }
}

/// Provider 性能优化器
///
/// 减少 notifyListeners 调用次数
class ProviderOptimizer {
  final List<VoidCallback> _listeners = [];
  final Map<String, dynamic> _currentValues = {};
  final Set<String> _changedFields = {};

  /// 获取当前值
  dynamic getValue(String key) => _currentValues[key];

  /// 设置单个值（仅在改变时通知）
  bool setValue(String key, dynamic newValue) {
    if (_currentValues[key] == newValue) {
      return false; // 值未改变
    }

    _currentValues[key] = newValue;
    _changedFields.add(key);
    return true;
  }

  /// 批量设置值（合并为单次通知）
  void setValues(Map<String, dynamic> newValues) {
    var changed = false;

    newValues.forEach((key, value) {
      if (_currentValues[key] != value) {
        _currentValues[key] = value;
        _changedFields.add(key);
        changed = true;
      }
    });

    if (changed) {
      notifyListeners();
    }
  }

  /// 添加监听器
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  /// 移除监听器
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  /// 通知所有监听器
  void notifyListeners() {
    if (_changedFields.isEmpty) return;

    for (final listener in _listeners) {
      listener();
    }

    _changedFields.clear();
  }

  /// 获取修改的字段
  Set<String> get changedFields => Set.unmodifiable(_changedFields);

  /// 清空修改记录
  void clearChanges() {
    _changedFields.clear();
  }
}
