import 'security_types.dart';

/// 数据脱敏辅助类
class SecurityMasking {
  /// 脱敏显示敏感信息
  String maskSensitiveData(
      String data, DataSensitivity sensitivity, bool enabled) {
    if (!enabled || sensitivity == DataSensitivity.public) {
      return data;
    }

    switch (sensitivity) {
      case DataSensitivity.confidential:
        return _maskString(data, showFirst: 2, showLast: 2);
      case DataSensitivity.secret:
        return _maskString(data, showFirst: 1, showLast: 1);
      case DataSensitivity.internal:
        return _maskString(data, showFirst: 4, showLast: 4);
      default:
        return data;
    }
  }

  String _maskString(String data, {int showFirst = 2, int showLast = 2}) {
    if (data.length <= showFirst + showLast) {
      return '*' * data.length;
    }

    final first = data.substring(0, showFirst);
    final last = data.substring(data.length - showLast);
    final middle = '*' * (data.length - showFirst - showLast);

    return '$first$middle$last';
  }
}
