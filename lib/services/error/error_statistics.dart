// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'error_models.dart';

/// 错误统计和分析
/// 负责错误数据的统计分析
class ErrorStatistics {
  /// 获取错误统计
  Map<String, dynamic> getErrorStatistics(
    List<AppError> errors, {
    int days = 7,
  }) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final recentErrors =
        errors.where((error) => error.timestamp.isAfter(cutoffDate)).toList();

    final typeCount = <ErrorType, int>{};
    final severityCount = <ErrorSeverity, int>{};
    final dailyCount = <String, int>{};

    for (final error in recentErrors) {
      // 按类型统计
      typeCount[error.type] = (typeCount[error.type] ?? 0) + 1;

      // 按严重程度统计
      severityCount[error.severity] = (severityCount[error.severity] ?? 0) + 1;

      // 按日期统计
      final dateKey =
          '${error.timestamp.year}-${error.timestamp.month.toString().padLeft(2, '0')}-${error.timestamp.day.toString().padLeft(2, '0')}';
      dailyCount[dateKey] = (dailyCount[dateKey] ?? 0) + 1;
    }

    return {
      'totalErrors': recentErrors.length,
      'typeCount': typeCount.map((k, v) => MapEntry(k.name, v)),
      'severityCount': severityCount.map((k, v) => MapEntry(k.name, v)),
      'dailyCount': dailyCount,
      'period': days,
      'criticalCount': severityCount[ErrorSeverity.critical] ?? 0,
      'highCount': severityCount[ErrorSeverity.high] ?? 0,
      'mediumCount': severityCount[ErrorSeverity.medium] ?? 0,
      'lowCount': severityCount[ErrorSeverity.low] ?? 0,
    };
  }

  /// 按类型过滤错误
  List<AppError> filterByType(List<AppError> errors, ErrorType type) {
    return errors.where((error) => error.type == type).toList();
  }

  /// 按严重程度过滤错误
  List<AppError> filterBySeverity(
    List<AppError> errors,
    ErrorSeverity severity,
  ) {
    return errors.where((error) => error.severity == severity).toList();
  }

  /// 获取关键错误
  List<AppError> getCriticalErrors(List<AppError> errors) {
    return errors.where((error) => error.isCritical).toList();
  }

  /// 获取高级错误
  List<AppError> getHighSeverityErrors(List<AppError> errors) {
    return errors.where((error) => error.isHighSeverity).toList();
  }

  /// 获取最近的N个错误
  List<AppError> getRecentErrors(List<AppError> errors, int count) {
    final sorted = List<AppError>.from(errors);
    sorted.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted.take(count).toList();
  }

  /// 获取最常见的错误类型
  List<MapEntry<ErrorType, int>> getTopErrorTypes(
    List<AppError> errors, {
    int top = 5,
  }) {
    final typeCount = <ErrorType, int>{};

    for (final error in errors) {
      typeCount[error.type] = (typeCount[error.type] ?? 0) + 1;
    }

    final sorted = typeCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(top).toList();
  }

  /// 检查是否有频繁出现的错误
  List<AppError> getFrequentErrors(
    List<AppError> errors, {
    int threshold = 3,
  }) {
    final messageCount = <String, List<AppError>>{};

    for (final error in errors) {
      final message = error.message;
      if (!messageCount.containsKey(message)) {
        messageCount[message] = [];
      }
      messageCount[message]!.add(error);
    }

    final frequentErrors = <AppError>[];
    for (final entry in messageCount.entries) {
      if (entry.value.length >= threshold) {
        frequentErrors.addAll(entry.value);
      }
    }

    return frequentErrors;
  }

  /// 生成错误报告
  Map<String, dynamic> generateReport(List<AppError> errors) {
    final stats = getErrorStatistics(errors, days: 30);
    final criticalErrors = getCriticalErrors(errors);
    final topTypes = getTopErrorTypes(errors, top: 3);
    final frequentErrors = getFrequentErrors(errors, threshold: 3);

    return {
      'generatedAt': DateTime.now().toIso8601String(),
      'statistics': stats,
      'criticalErrorCount': criticalErrors.length,
      'topErrorTypes': topTypes
          .map((e) => {
                'type': e.key.name,
                'count': e.value,
              })
          .toList(),
      'frequentErrorCount': frequentErrors.length,
      'hasCriticalErrors': criticalErrors.isNotEmpty,
      'recommendation': _generateRecommendation(stats, criticalErrors),
    };
  }

  /// 生成改进建议
  String _generateRecommendation(
    Map<String, dynamic> stats,
    List<AppError> criticalErrors,
  ) {
    final criticalCount = stats['criticalCount'] as int? ?? 0;
    final highCount = stats['highCount'] as int? ?? 0;

    if (criticalCount > 0) {
      return '存在关键错误，需要立即处理和调查';
    } else if (highCount > 10) {
      return '高级错误数量较多，建议优化错误处理逻辑';
    } else if ((stats['totalErrors'] as int? ?? 0) > 50) {
      return '错误数量较多，建议分析常见错误并优化';
    } else {
      return '错误数量在正常范围内';
    }
  }
}
