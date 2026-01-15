// ignore_for_file: use_build_context_synchronously, deprecated_member_use
import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('关于'),
      ),
      body: const Center(
        child: Text('关于页面 - 开发中'),
      ),
    );
  }
}
