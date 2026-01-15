// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 权限类型枚举
enum PermissionType {
  /// 无障碍服务权限
  accessibility,

  /// 悬浮窗权限
  overlay,

  /// 存储权限
  storage,

  /// 通知权限
  notification,

  /// 相机权限
  camera,
}

/// 权限类型扩展方法
extension PermissionTypeExtension on PermissionType {
  /// 获取权限说明文本
  String get description {
    switch (this) {
      case PermissionType.accessibility:
        return '无障碍服务权限用于读取今日头条应用中的内容，实现智能过滤功能。';
      case PermissionType.overlay:
        return '悬浮窗权限用于在今日头条应用上显示快捷操作按钮，方便您进行举报和屏蔽操作。';
      case PermissionType.notification:
        return '通知权限用于向您发送过滤结果和重要提醒信息。';
      case PermissionType.storage:
        return '存储权限用于保存您的配置信息和过滤历史数据。';
      case PermissionType.camera:
        return '相机权限用于扫描二维码导入配置信息。';
    }
  }

  /// 获取权限名称
  String get name {
    switch (this) {
      case PermissionType.accessibility:
        return '无障碍服务';
      case PermissionType.overlay:
        return '悬浮窗显示';
      case PermissionType.notification:
        return '通知权限';
      case PermissionType.storage:
        return '存储权限';
      case PermissionType.camera:
        return '相机权限';
    }
  }

  /// 检查权限是否为必须的
  bool get isRequired {
    switch (this) {
      case PermissionType.accessibility:
      case PermissionType.storage:
        return true; // 必须权限
      case PermissionType.overlay:
      case PermissionType.notification:
      case PermissionType.camera:
        return false; // 可选权限
    }
  }
}

/// 权限类型工具类
class PermissionTypeUtils {
  /// 获取所有需要的权限
  static List<PermissionType> get requiredPermissions {
    return [
      PermissionType.accessibility,
      PermissionType.storage,
      PermissionType.overlay,
      PermissionType.notification,
    ];
  }

  /// 检查是否所有必须权限都已获得
  static Future<bool> hasAllRequiredPermissions(
    Map<PermissionType, bool> permissions,
  ) async {
    for (final type in requiredPermissions) {
      if (type.isRequired && !(permissions[type] ?? false)) {
        return false;
      }
    }
    return true;
  }
}
