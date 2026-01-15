// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'animation_constants.dart';
import 'entrance_animations.dart';

/// 动画组合器
class AnimationComposer {
  static Widget compose({
    required Widget child,
    List<AnimationEffect> effects = const [],
    Duration totalDuration = AnimationConstants.defaultDuration,
  }) {
    Widget result = child;

    for (final effect in effects) {
      result = _applyEffect(result, effect, totalDuration);
    }

    return result;
  }

  static Widget _applyEffect(
      Widget widget, AnimationEffect effect, Duration totalDuration) {
    switch (effect.type) {
      case AnimationEffectType.fadeIn:
        return EntranceAnimations.createFadeIn(
          child: widget,
          duration: effect.duration ?? totalDuration,
          curve: effect.curve ?? AnimationConstants.defaultCurve,
        );
      case AnimationEffectType.slideIn:
        return EntranceAnimations.createSlideIn(
          child: widget,
          direction: effect.slideDirection ?? SlideDirection.fromBottom,
          duration: effect.duration ?? totalDuration,
          curve: effect.curve ?? AnimationConstants.defaultCurve,
        );
      case AnimationEffectType.bounceIn:
        return EntranceAnimations.createBounceIn(
          child: widget,
          duration: effect.duration ?? totalDuration,
        );
      case AnimationEffectType.scale:
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: effect.duration ?? totalDuration,
          curve: effect.curve ?? AnimationConstants.defaultCurve,
          builder: (context, value, child) =>
              Transform.scale(scale: value, child: child),
          child: widget,
        );
    }
  }
}

/// 动画效果配置
class AnimationEffect {
  final AnimationEffectType type;
  final Duration? duration;
  final Curve? curve;
  final SlideDirection? slideDirection;

  const AnimationEffect({
    required this.type,
    this.duration,
    this.curve,
    this.slideDirection,
  });
}
