// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';

/// 动画常量定义
class AnimationConstants {
  /// 默认动画时长
  static const Duration defaultDuration = Duration(milliseconds: 300);
  static const Duration fastDuration = Duration(milliseconds: 200);
  static const Duration slowDuration = Duration(milliseconds: 500);

  /// 默认曲线
  static const Curve defaultCurve = Curves.easeInOut;
  static const Curve bounceCurve = Curves.elasticOut;
  static const Curve smoothCurve = Curves.decelerate;
}

/// 页面转场类型
enum PageTransitionType {
  fade,
  scale,
  slideFromRight,
  slideFromLeft,
  slideFromBottom,
  slideFromTop,
  rotation,
  size,
  sharedAxis,
}

/// 滑入方向
enum SlideDirection {
  fromTop,
  fromBottom,
  fromLeft,
  fromRight,
}

/// 加载动画类型
enum LoadingType {
  circular,
  linear,
  dots,
  wave,
}

/// 动画效果类型
enum AnimationEffectType {
  fadeIn,
  slideIn,
  bounceIn,
  scale,
}
