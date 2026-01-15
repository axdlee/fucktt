// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: sort_child_properties_last
import 'package:flutter/material.dart';

/// 图像处理页面 - 演示图像处理流水线
class ImageProcessingPage extends StatelessWidget {
  const ImageProcessingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: '图像处理流水线 - 批量优化演示',
      home: DemoPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// 像试按钮
class DemoButton extends StatelessWidget {
  const DemoButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {},
      child: const Text('开始处理'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green.shade500,
      ),
    );
  }
}

/// 演示页面
class DemoPage extends StatelessWidget {
  const DemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('图像处理流水线'),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: '返回',
          ),
        ],
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('图像处理演示'),
            SizedBox(height: 20),
            DemoButton(),
          ],
        ),
      ),
    );
  }
}
