import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';

/// 测试菜单项组件
class TestMenuItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const TestMenuItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.padding,
        vertical: AppSizes.spacing / 2,
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: enabled
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.grey.withValues(alpha: 0.1),
          child: Icon(
            icon,
            color: enabled ? AppColors.primary : Colors.grey,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: enabled ? null : Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: enabled ? null : Colors.grey,
          ),
        ),
        trailing:
            enabled ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
        onTap: enabled ? onTap : null,
        enabled: enabled,
      ),
    );
  }
}
