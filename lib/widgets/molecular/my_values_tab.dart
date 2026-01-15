// ignore_for_file: unawaited_futures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/values_provider.dart';
import '../../models/value_template_model.dart';
import '../organism/add_value_dialog.dart';
import 'search_and_filter_widget.dart';
import 'filtered_values_list_widget.dart';

/// 我的价值观标签页组件
///
/// 显示已启用的价值观模板列表
class MyValuesTab extends StatefulWidget {
  const MyValuesTab({
    super.key,
    required this.searchController,
    required this.onAddNew,
  });

  final TextEditingController searchController;
  final VoidCallback onAddNew;

  @override
  State<MyValuesTab> createState() => _MyValuesTabState();
}

class _MyValuesTabState extends State<MyValuesTab> {
  String _searchQuery = '';
  String _selectedCategory = '全部';

  @override
  Widget build(BuildContext context) {
    return Consumer<ValuesProvider>(
      builder: (context, valuesProvider, child) {
        return Column(
          children: [
            SearchAndFilterWidget(
              searchController: widget.searchController,
              searchQuery: _searchQuery,
              selectedCategory: _selectedCategory,
              onSearchChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              onCategoryChanged: (category) {
                setState(() {
                  _selectedCategory = category;
                });
              },
            ),
            Expanded(
              child: FilteredValuesListWidget(
                templates: valuesProvider.enabledTemplates,
                searchQuery: _searchQuery,
                selectedCategory: _selectedCategory,
                onToggle: (id) => valuesProvider.toggleTemplate(id),
                onEdit: (template) => _showEditDialog(context, template),
                onDelete: (id) =>
                    _showDeleteDialog(context, id, valuesProvider),
                onWeightChanged: (id, weight) =>
                    valuesProvider.setTemplateWeight(id, weight),
                onAddNew: widget.onAddNew,
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, ValueTemplateModel template) {
    showDialog(
      context: context,
      builder: (context) => AddValueDialog(
        editTemplate: template,
      ),
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    String templateId,
    ValuesProvider valuesProvider,
  ) async {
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
      valuesProvider.removeTemplate(templateId);
    }
  }
}
