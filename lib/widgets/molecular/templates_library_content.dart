// ignore_for_file: prefer_final_locals, use_build_context_synchronously
// ignore_for_file: unawaited_futures
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/values_provider.dart';
import '../../models/value_template_model.dart';
import 'category_section_widget.dart';
import '../organism/add_value_dialog.dart';

/// 模板库内容组件
///
/// 显示按分类组织的价值观模板
class TemplatesLibraryContent extends StatelessWidget {
  const TemplatesLibraryContent({
    super.key,
    required this.categories,
  });

  /// 分类映射：分类名 -> 模板列表
  final Map<String, List<ValueTemplateModel>> categories;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories.keys.elementAt(index);
        final templates = categories[category]!;

        return CategorySectionWidget(
          category: category,
          templates: templates,
          onToggle: (id) {
            final valuesProvider = context.read<ValuesProvider>();
            valuesProvider.toggleTemplate(id);
          },
          onEdit: (template) {
            showDialog(
              context: context,
              builder: (context) => AddValueDialog(
                editTemplate: template,
              ),
            );
          },
          onDelete: (id) async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('删除价值观'),
                content: const Text('确定要删除这个价值观模板吗？此操作不可撤销。'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('取消'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('删除'),
                  ),
                ],
              ),
            );
            if (confirmed == true) {
              final valuesProvider = context.read<ValuesProvider>();
              valuesProvider.removeTemplate(id);
            }
          },
        );
      },
    );
  }
}
