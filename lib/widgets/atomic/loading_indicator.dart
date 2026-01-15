// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';

/// 通用加载指示器组件
class LoadingIndicator extends StatelessWidget {
  final bool isLoading;
  final String? text;
  final double? size;

  // 常量样式
  static const double _kDefaultSize = 24.0;
  static const double _kStrokeWidth = 2.0;
  static const double _kPadding = 16.0;
  static const double _kFontSize = 12.0;

  const LoadingIndicator({
    super.key,
    required this.isLoading,
    this.text,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLoading) {
      return const SizedBox.shrink();
    }

    final displaySize = size ?? _kDefaultSize;
    final displayText = text ?? '加载中...';

    return Center(
      child: SizedBox(
        width: displaySize,
        height: displaySize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const CircularProgressIndicator(
              strokeWidth: _kStrokeWidth,
            ),
            if (text != null)
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(_kPadding),
                  child: Text(
                    displayText,
                    style: const TextStyle(
                      fontSize: _kFontSize,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
