// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'animation_constants.dart';

/// 入场动画
class EntranceAnimations {
  /// 创建弹性入场动画
  static Widget createBounceIn({
    required Widget child,
    Duration delay = Duration.zero,
    Duration duration = AnimationConstants.defaultDuration,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.elasticOut,
      builder: (context, value, child) =>
          Transform.scale(scale: value, child: child),
      child: child,
    );
  }

  /// 创建淡入动画
  static Widget createFadeIn({
    required Widget child,
    Duration delay = Duration.zero,
    Duration duration = AnimationConstants.defaultDuration,
    Curve curve = AnimationConstants.defaultCurve,
  }) {
    return AnimatedOpacity(
      opacity: 1.0,
      duration: duration,
      curve: curve,
      child: child,
    );
  }

  /// 创建滑入动画
  static Widget createSlideIn({
    required Widget child,
    SlideDirection direction = SlideDirection.fromBottom,
    Duration delay = Duration.zero,
    Duration duration = AnimationConstants.defaultDuration,
    Curve curve = AnimationConstants.defaultCurve,
  }) {
    final beginOffset = _getSlideOffset(direction);
    return TweenAnimationBuilder<Offset>(
      tween: Tween(begin: beginOffset, end: Offset.zero),
      duration: duration,
      curve: curve,
      builder: (context, offset, child) {
        return Transform.translate(
          offset: Offset(
            offset.dx * MediaQuery.of(context).size.width,
            offset.dy * MediaQuery.of(context).size.height,
          ),
          child: child,
        );
      },
      child: child,
    );
  }

  static Offset _getSlideOffset(SlideDirection direction) {
    switch (direction) {
      case SlideDirection.fromTop:
        return const Offset(0.0, -1.0);
      case SlideDirection.fromBottom:
        return const Offset(0.0, 1.0);
      case SlideDirection.fromLeft:
        return const Offset(-1.0, 0.0);
      case SlideDirection.fromRight:
        return const Offset(1.0, 0.0);
    }
  }
}
