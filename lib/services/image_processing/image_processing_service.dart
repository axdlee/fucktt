// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';

/// 图像处理服务 - 演示完整处理流程
class ImageProcessingService {
  String cleanText(String text) {
    return text.replaceAll(RegExp(r'\s+'), '');
  }
}

/// 批量处理演示
class DemoBatchProcessor extends StatelessWidget {
  const DemoBatchProcessor({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '图像处理流水线 - 批量优化演示',
      home: const _HomePage(),
      debugShowCheckedModeBanner: false,
      theme: _buildLightTheme(),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('图像处理流水线'),
      ),
      body: const Center(
        child: Text('批量处理演示页面'),
      ),
    );
  }
}

ThemeData _buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
  );
}
