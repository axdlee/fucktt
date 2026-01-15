// ignore_for_file: prefer_const_declarations, prefer_const_constructors, prefer_final_locals, prefer_final_fields, curly_braces_in_flow_control_structures, unawaited_futures, use_build_context_synchronously, sort_child_properties_last, unnecessary_brace_in_string_interps, valid_regexps, prefer_single_quotes, dangling_library_doc_comments, unnecessary_library_name, prefer_null_aware_operators, depend_on_referenced_packages, avoid_print
/// UI动画工具类 - 提供流畅的动画效果
///
/// 此文件作为动画工具的主入口，重新导出所有动画相关功能
library animation_utils;

// 导出所有动画模块
export 'animations/animation_constants.dart';
export 'animations/page_transition_animations.dart';
export 'animations/entrance_animations.dart';
export 'animations/interactive_animations.dart';
export 'animations/loading_animations.dart';
export 'animations/animation_composer.dart';

import 'package:flutter/material.dart';
import 'animations/animation_constants.dart';
import 'animations/page_transition_animations.dart';
import 'animations/entrance_animations.dart';
import 'animations/interactive_animations.dart';
import 'animations/loading_animations.dart';

/// 动画工具类 - 向后兼容的API
class AnimationUtils {
  // 常量（向后兼容）
  static const Duration defaultDuration = AnimationConstants.defaultDuration;
  static const Duration fastDuration = AnimationConstants.fastDuration;
  static const Duration slowDuration = AnimationConstants.slowDuration;
  static const Curve defaultCurve = AnimationConstants.defaultCurve;
  static const Curve bounceCurve = AnimationConstants.bounceCurve;
  static const Curve smoothCurve = AnimationConstants.smoothCurve;

  // 页面转场动画
  static PageRouteBuilder<T> createPageRoute<T>({
    required Widget page,
    PageTransitionType transitionType = PageTransitionType.slideFromRight,
    Duration duration = AnimationConstants.defaultDuration,
    Curve curve = AnimationConstants.defaultCurve,
  }) =>
      PageTransitionAnimations.createPageRoute(
        page: page,
        transitionType: transitionType,
        duration: duration,
        curve: curve,
      );

  // 入场动画
  static Widget createBounceInAnimation({
    required Widget child,
    Duration delay = Duration.zero,
    Duration duration = AnimationConstants.defaultDuration,
  }) =>
      EntranceAnimations.createBounceIn(
          child: child, delay: delay, duration: duration);

  static Widget createFadeInAnimation({
    required Widget child,
    Duration delay = Duration.zero,
    Duration duration = AnimationConstants.defaultDuration,
    Curve curve = AnimationConstants.defaultCurve,
  }) =>
      EntranceAnimations.createFadeIn(
          child: child, delay: delay, duration: duration, curve: curve);

  static Widget createSlideInAnimation({
    required Widget child,
    SlideDirection direction = SlideDirection.fromBottom,
    Duration delay = Duration.zero,
    Duration duration = AnimationConstants.defaultDuration,
    Curve curve = AnimationConstants.defaultCurve,
  }) =>
      EntranceAnimations.createSlideIn(
          child: child,
          direction: direction,
          delay: delay,
          duration: duration,
          curve: curve);

  // 交互动画
  static Widget createStaggeredListAnimation({
    required Widget child,
    required int index,
    Duration baseDelay = const Duration(milliseconds: 100),
    Duration duration = AnimationConstants.defaultDuration,
  }) =>
      InteractiveAnimations.createStaggeredList(
          child: child, index: index, baseDelay: baseDelay, duration: duration);

  static Widget createPulseAnimation({
    required Widget child,
    Duration duration = const Duration(milliseconds: 1000),
    double minScale = 0.95,
    double maxScale = 1.05,
  }) =>
      InteractiveAnimations.createPulse(
          child: child,
          duration: duration,
          minScale: minScale,
          maxScale: maxScale);

  static Widget createShakeAnimation({
    required Widget child,
    Duration duration = const Duration(milliseconds: 500),
    double offset = 5.0,
  }) =>
      InteractiveAnimations.createShake(
          child: child, duration: duration, offset: offset);

  static Widget createFlipAnimation({
    required Widget child,
    Duration duration = AnimationConstants.defaultDuration,
    Axis axis = Axis.horizontal,
  }) =>
      InteractiveAnimations.createFlip(
          child: child, duration: duration, axis: axis);

  static Widget createRippleEffect({
    required Widget child,
    required VoidCallback onTap,
    Color? rippleColor,
    double radius = 28.0,
  }) =>
      InteractiveAnimations.createRipple(
          child: child, onTap: onTap, rippleColor: rippleColor, radius: radius);

  static Widget createHeroAnimation({
    required String tag,
    required Widget child,
    CreateRectTween? createRectTween,
  }) =>
      InteractiveAnimations.createHero(
          tag: tag, child: child, createRectTween: createRectTween);

  // 加载动画
  static Widget createLoadingAnimation({
    Color? color,
    double size = 20.0,
    LoadingType type = LoadingType.circular,
  }) =>
      LoadingAnimations.create(color: color, size: size, type: type);
}
