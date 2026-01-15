// ignore_for_file: unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last
// ignore_for_file: unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 权限列表组件
/// 显示所有权限的状态和操作按钮
class PermissionsList extends StatelessWidget {
  final Map<String, bool> permissions;
  final Map<String, bool> requiredPermissions;
  final Function(String) onRequestPermission;

  const PermissionsList({
    super.key,
    required this.permissions,
    required this.requiredPermissions,
    required this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            '权限状态',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
        ),
        ...permissions.entries.map((entry) {
          final type = entry.key;
          final isGranted = entry.value;
          final isRequired = requiredPermissions[type] ?? false;

          return ListTile(
            leading: Icon(
              isGranted
                  ? Icons.check_circle_outlined
                  : Icons.error_outline_outlined,
              size: 20.sp,
              color: isGranted
                  ? AppConstants.successColor
                  : (isRequired
                      ? AppConstants.errorColor
                      : AppConstants.warningColor),
            ),
            title: Text(
              _getPermissionName(type),
              style: TextStyle(fontSize: 14.sp),
            ),
            subtitle: Text(
              _getPermissionDescription(type),
              style: TextStyle(
                fontSize: 12.sp,
                color: AppConstants.textSecondaryColor,
              ),
            ),
            trailing: isGranted
                ? Icon(
                    Icons.check_circle,
                    color: AppConstants.successColor,
                    size: 20.sp,
                  )
                : ElevatedButton(
                    onPressed: () => onRequestPermission(type),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      textStyle: TextStyle(fontSize: 12.sp),
                    ),
                    child: const Text('授权'),
                  ),
          );
        }).toList(),
      ],
    );
  }

  String _getPermissionName(String type) {
    final names = {
      'overlay': '悬浮窗权限',
      'accessibility': '无障碍服务',
      'notification': '通知权限',
      'storage': '存储权限',
    };
    return names[type] ?? type;
  }

  String _getPermissionDescription(String type) {
    final descriptions = {
      'overlay': '允许在其他应用上显示悬浮窗',
      'accessibility': '读取屏幕内容以辅助用户',
      'notification': '接收应用通知和提醒',
      'storage': '访问应用存储以保存配置数据',
    };
    return descriptions[type] ?? '系统权限';
  }
}
