// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/ai_provider.dart';

/// AI服务删除确认对话框
class AIProviderDeleteDialog extends StatelessWidget {
  final String providerId;

  const AIProviderDeleteDialog({
    super.key,
    required this.providerId,
  });

  static void show(BuildContext context, String providerId) {
    showDialog(
      context: context,
      builder: (context) => AIProviderDeleteDialog(providerId: providerId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('删除AI服务'),
      content: const Text('确定要删除这个AI服务吗？此操作不可撤销。'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            context.read<AIProvider>().removeProvider(providerId);
          },
          child: const Text('删除'),
        ),
      ],
    );
  }
}
