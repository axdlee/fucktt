// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 悬浮窗控制卡片组件
/// 包含显示/隐藏悬浮窗、更新位置和透明度、显示快捷菜单等操作
class FloatingWindowCard extends StatelessWidget {
  final VoidCallback onShowWindow;
  final VoidCallback onHideWindow;
  final VoidCallback onUpdatePosition;
  final VoidCallback onUpdateOpacity;
  final VoidCallback onShowMenu;

  const FloatingWindowCard({
    super.key,
    required this.onShowWindow,
    required this.onHideWindow,
    required this.onUpdatePosition,
    required this.onUpdateOpacity,
    required this.onShowMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '悬浮窗控制',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppConstants.textPrimaryColor,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onShowWindow,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('显示悬浮窗'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.successColor,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onHideWindow,
                    icon: const Icon(Icons.remove_circle_outline),
                    label: const Text('隐藏悬浮窗'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.errorColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            ElevatedButton.icon(
              onPressed: onUpdatePosition,
              icon: const Icon(Icons.location_on),
              label: const Text('更新悬浮窗位置'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.infoColor,
              ),
            ),
            SizedBox(height: 12.h),
            ElevatedButton.icon(
              onPressed: onUpdateOpacity,
              icon: const Icon(Icons.opacity),
              label: const Text('更新悬浮窗透明度'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.accentColor,
              ),
            ),
            SizedBox(height: 12.h),
            ElevatedButton.icon(
              onPressed: onShowMenu,
              icon: const Icon(Icons.menu),
              label: const Text('显示快捷菜单'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.secondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
