// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';

part 'user_config_enums.g.dart';

/// 悬浮按钮位置枚举
@HiveType(typeId: 17)
enum FloatingButtonPosition {
  @HiveField(0)
  topLeft,

  @HiveField(1)
  topRight,

  @HiveField(2)
  bottomLeft,

  @HiveField(3)
  bottomRight,

  @HiveField(4)
  centerLeft,

  @HiveField(5)
  centerRight,
}

/// 过滤级别枚举
@HiveType(typeId: 20)
enum FilterLevel {
  @HiveField(0)
  strict, // 严格模式

  @HiveField(1)
  balanced, // 平衡模式

  @HiveField(2)
  relaxed, // 宽松模式

  @HiveField(3)
  custom, // 自定义模式
}
