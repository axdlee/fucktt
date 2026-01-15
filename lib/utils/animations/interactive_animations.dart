// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import 'animation_constants.dart';

/// 交互动画
class InteractiveAnimations {
  /// 创建交错列表动画
  static Widget createStaggeredList({
    required Widget child,
    required int index,
    Duration baseDelay = const Duration(milliseconds: 100),
    Duration duration = AnimationConstants.defaultDuration,
  }) {
    final scaleValue = 0.95 + (index * 0.01);
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutBack,
      transform: Matrix4.identity()
        ..translateByVector3(Vector3(0.0, index * 10.0, 0.0))
        ..scaleByDouble(scaleValue, scaleValue, 1.0, 1.0),
      child: child,
    );
  }

  /// 创建脉冲动画
  static Widget createPulse({
    required Widget child,
    Duration duration = const Duration(milliseconds: 1000),
    double minScale = 0.95,
    double maxScale = 1.05,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: minScale, end: maxScale),
      duration: duration,
      curve: Curves.easeInOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }

  /// 创建摇摆动画
  static Widget createShake({
    required Widget child,
    Duration duration = const Duration(milliseconds: 500),
    double offset = 5.0,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -offset, end: offset),
      duration: duration,
      curve: Curves.elasticInOut,
      builder: (context, value, child) =>
          Transform.translate(offset: Offset(value, 0), child: child),
      child: child,
    );
  }

  /// 创建翻转动画
  static Widget createFlip({
    required Widget child,
    Duration duration = AnimationConstants.defaultDuration,
    Axis axis = Axis.horizontal,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(axis == Axis.horizontal ? value * 3.14159 : 0)
            ..rotateX(axis == Axis.vertical ? value * 3.14159 : 0),
          child: child,
        );
      },
      child: child,
    );
  }

  /// 创建波纹效果
  static Widget createRipple({
    required Widget child,
    required VoidCallback onTap,
    Color? rippleColor,
    double radius = 28.0,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        splashColor: rippleColor?.withValues(alpha: 0.3),
        highlightColor: rippleColor?.withValues(alpha: 0.1),
        child: child,
      ),
    );
  }

  /// 创建Hero动画
  static Widget createHero({
    required String tag,
    required Widget child,
    CreateRectTween? createRectTween,
  }) {
    return Hero(tag: tag, createRectTween: createRectTween, child: child);
  }
}
