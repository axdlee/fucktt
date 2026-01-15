// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';

/// Splash页面动画控制器
///
/// 负责管理Splash页面中的所有动画效果
class SplashAnimationController {
  final TickerProvider vsync;

  // 控制器
  late final AnimationController _logoController;
  late final AnimationController _textController;
  late final AnimationController _progressController;

  // 动画对象
  late final Animation<double> logoScaleAnimation;
  late final Animation<double> logoOpacityAnimation;
  late final Animation<double> textOpacityAnimation;
  late final Animation<Offset> textSlideAnimation;
  late final Animation<double> progressAnimation;

  SplashAnimationController(this.vsync) {
    _setupAnimations();
  }

  /// 设置所有动画
  void _setupAnimations() {
    // Logo动画控制器
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: vsync,
    );

    // 文字动画控制器
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: vsync,
    );

    // 进度动画控制器
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: vsync,
    );

    // Logo缩放动画
    logoScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    ));

    // Logo透明度动画
    logoOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    ));

    // 文字透明度动画
    textOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeIn,
    ));

    // 文字滑动动画
    textSlideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeOutBack,
    ));

    // 进度动画
    progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));
  }

  /// 启动Logo动画
  Future<void> forwardLogo() => _logoController.forward();

  /// 启动文字动画
  void forwardText() => _textController.forward();

  /// 进度动画到指定位置
  Future<void> animateProgress(double value) =>
      _progressController.animateTo(value);

  /// 释放所有动画资源
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _progressController.dispose();
  }
}
