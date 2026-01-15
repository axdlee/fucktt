// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';

/// 过滤动作枚举
@HiveType(typeId: 14)
enum FilterAction {
  @HiveField(0)
  allow, // 允许显示

  @HiveField(1)
  blur, // 模糊显示

  @HiveField(2)
  warning, // 警告标记

  @HiveField(3)
  block, // 完全屏蔽

  @HiveField(4)
  askUser, // 询问用户
}
