// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 主题选择器组件
/// 显示主题模式选择下拉菜单
class ThemeSelector extends StatelessWidget {
  final ThemeMode value;
  final ValueChanged<ThemeMode?> onChanged;

  const ThemeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButton<ThemeMode>(
      value: value,
      underline: const SizedBox(),
      onChanged: onChanged,
      items: [
        DropdownMenuItem(
          value: ThemeMode.system,
          child: Text('跟随系统', style: TextStyle(fontSize: 12.sp)),
        ),
        DropdownMenuItem(
          value: ThemeMode.light,
          child: Text('浅色模式', style: TextStyle(fontSize: 12.sp)),
        ),
        DropdownMenuItem(
          value: ThemeMode.dark,
          child: Text('深色模式', style: TextStyle(fontSize: 12.sp)),
        ),
      ],
    );
  }
}
