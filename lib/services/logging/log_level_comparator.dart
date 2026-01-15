// ignore_for_file: prefer_relative_imports
import 'package:value_filter/abstract/i_structured_logger.dart';

/// 日志级别比较器
///
/// 提供日志级别的比较和转换功能
class LogLevelComparator {
  /// 日志级别对应的数值
  static const Map<LogLevel, int> levelValues = {
    LogLevel.debug: 0,
    LogLevel.info: 1,
    LogLevel.warning: 2,
    LogLevel.error: 3,
    LogLevel.fatal: 4,
  };

  /// 判断是否应该记录指定级别的日志
  ///
  /// [minLevel] 最小日志级别
  /// [logLevel] 当前日志级别
  /// 返回 true 表示应该记录
  bool shouldLogLevel(LogLevel minLevel, LogLevel logLevel) {
    return levelValues[logLevel]! >= levelValues[minLevel]!;
  }

  /// 获取下一个日志级别
  ///
  /// [level] 当前日志级别
  /// 返回比当前级别高一级的日志级别
  LogLevel getNextLevel(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return LogLevel.info;
      case LogLevel.info:
        return LogLevel.warning;
      case LogLevel.warning:
        return LogLevel.error;
      case LogLevel.error:
        return LogLevel.fatal;
      case LogLevel.fatal:
        return LogLevel.fatal; // 没有更高级别了
    }
  }

  /// 比较两个日志级别的大小
  ///
  /// 返回负数表示 level1 < level2
  /// 返回 0 表示 level1 == level2
  /// 返回正数表示 level1 > level2
  int compare(LogLevel level1, LogLevel level2) {
    return levelValues[level1]! - levelValues[level2]!;
  }

  /// 判断 level1 是否小于等于 level2
  bool isLessOrEqual(LogLevel level1, LogLevel level2) {
    return compare(level1, level2) <= 0;
  }

  /// 判断 level1 是否大于等于 level2
  bool isGreaterOrEqual(LogLevel level1, LogLevel level2) {
    return compare(level1, level2) >= 0;
  }
}
