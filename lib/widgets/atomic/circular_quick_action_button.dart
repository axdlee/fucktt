// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 圆形快捷操作按钮
class CircularQuickActionButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final Color color;
  final VoidCallback? onTap;
  final bool enabled;
  final double size;

  const CircularQuickActionButton({
    super.key,
    required this.icon,
    this.label,
    required this.color,
    this.onTap,
    this.enabled = true,
    this.size = 56.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(size.r / 2),
            child: Container(
              width: size.w,
              height: size.w,
              decoration: BoxDecoration(
                color: enabled ? color : AppConstants.textTertiaryColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (enabled ? color : AppConstants.textTertiaryColor)
                        .withValues(alpha: 0.3),
                    offset: const Offset(0, 2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: (size * 0.4).sp,
              ),
            ),
          ),
        ),
        if (label != null) ...[
          SizedBox(height: 8.h),
          Text(
            label!,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: enabled
                  ? AppConstants.textPrimaryColor
                  : AppConstants.textTertiaryColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
