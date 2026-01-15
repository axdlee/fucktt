// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'animation_constants.dart';

/// 加载动画
class LoadingAnimations {
  /// 创建加载动画
  static Widget create({
    Color? color,
    double size = 20.0,
    LoadingType type = LoadingType.circular,
  }) {
    switch (type) {
      case LoadingType.circular:
        return SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
            valueColor: AlwaysStoppedAnimation<Color>(color ?? Colors.blue),
          ),
        );
      case LoadingType.linear:
        return SizedBox(
          width: size * 3,
          height: 4.0,
          child: LinearProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(color ?? Colors.blue),
          ),
        );
      case LoadingType.dots:
        return DotsLoadingAnimation(color: color ?? Colors.blue, size: size);
      case LoadingType.wave:
        return WaveLoadingAnimation(color: color ?? Colors.blue, size: size);
    }
  }
}

/// 点状加载动画
class DotsLoadingAnimation extends StatefulWidget {
  final Color color;
  final double size;

  const DotsLoadingAnimation(
      {super.key, required this.color, required this.size});

  @override
  State<DotsLoadingAnimation> createState() => _DotsLoadingAnimationState();
}

class _DotsLoadingAnimationState extends State<DotsLoadingAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        duration: const Duration(milliseconds: 1200), vsync: this)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 3,
      height: widget.size,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(3, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final value = (_controller.value - (index * 0.2)) % 1.0;
              final scale = 0.5 + (0.5 * (1.0 - (value - 0.5).abs() * 2));
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: widget.size * 0.3,
                  height: widget.size * 0.3,
                  decoration: BoxDecoration(
                      color: widget.color, shape: BoxShape.circle),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

/// 波浪加载动画
class WaveLoadingAnimation extends StatefulWidget {
  final Color color;
  final double size;

  const WaveLoadingAnimation(
      {super.key, required this.color, required this.size});

  @override
  State<WaveLoadingAnimation> createState() => _WaveLoadingAnimationState();
}

class _WaveLoadingAnimationState extends State<WaveLoadingAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        duration: const Duration(milliseconds: 1000), vsync: this)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 2,
      height: widget.size,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(4, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final value = (_controller.value - (index * 0.1)) % 1.0;
              final height = widget.size *
                  (0.3 +
                      0.7 *
                          (0.5 +
                              0.5 *
                                  (value < 0.5
                                      ? value * 2
                                      : (1.0 - value) * 2)));
              return Container(
                width: widget.size * 0.1,
                height: height,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(widget.size * 0.05),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
