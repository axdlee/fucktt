// ignore_for_file: unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 通用卡片组件
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final double? elevation;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool clipContent;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
    this.onTap,
    this.clipContent = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = Card(
      elevation: elevation ?? AppConstants.cardElevation,
      color: backgroundColor ?? AppConstants.cardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius:
            borderRadius ?? BorderRadius.circular(AppConstants.borderRadius.r),
      ),
      margin: margin ?? EdgeInsets.zero,
      clipBehavior: clipContent ? Clip.antiAlias : Clip.none,
      child: Padding(
        padding: padding ?? EdgeInsets.all(AppConstants.defaultPadding.w),
        child: clipContent
            ? SingleChildScrollView(
                child: child,
                physics: const NeverScrollableScrollPhysics(),
              )
            : child,
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius:
            borderRadius ?? BorderRadius.circular(AppConstants.borderRadius.r),
        child: card,
      );
    }

    return card;
  }
}
