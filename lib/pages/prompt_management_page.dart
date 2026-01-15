// ignore_for_file: prefer_final_fields, prefer_final_locals
// ignore_for_file: avoid_dynamic_calls
// ignore_for_file: use_build_context_synchronously
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../widgets/organism/prompt/prompt_stats_card.dart';
import '../widgets/organism/prompt/prompt_list.dart';
import '../widgets/organism/prompt/prompt_card.dart';
import '../widgets/organism/prompt/prompt_edit_dialog.dart';

class PromptManagementPage extends StatefulWidget {
  const PromptManagementPage({super.key});

  @override
  State<PromptManagementPage> createState() => _PromptManagementPageState();
}

class _PromptManagementPageState extends State<PromptManagementPage> {
  List<Map<String, dynamic>> _promptTemplates = [];

  @override
  void initState() {
    super.initState();
    _loadPromptTemplates();
  }

  Future<void> _loadPromptTemplates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final templatesJson = prefs.getString('prompt_templates');
      if (templatesJson != null) {
        final List<dynamic> templatesList = json.decode(templatesJson);
        setState(() {
          _promptTemplates.clear();
          _promptTemplates.addAll(templatesList.map((item) {
            if (item['createdAt'] is String) {
              item['createdAt'] = DateTime.parse(item['createdAt']);
            }
            return Map<String, dynamic>.from(item);
          }).toList());
        });
      }
    } catch (e) {
      log('加载Prompt模板失败: $e');
    }
  }

  Future<void> _savePromptTemplates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final templatesForSave = _promptTemplates.map((template) {
        final copy = Map<String, dynamic>.from(template);
        if (copy['createdAt'] is DateTime) {
          copy['createdAt'] = (copy['createdAt'] as DateTime).toIso8601String();
        }
        return copy;
      }).toList();

      await prefs.setString('prompt_templates', json.encode(templatesForSave));
    } catch (e) {
      log('保存Prompt模板失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prompt管理'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddPromptDialog,
          ),
        ],
      ),
      backgroundColor: AppConstants.backgroundColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            PromptStatsCard(
              totalCount: _promptTemplates.length,
              enabledCount:
                  _promptTemplates.where((p) => p['enabled'] as bool).length,
              disabledCount: _promptTemplates.length -
                  _promptTemplates.where((p) => p['enabled'] as bool).length,
            ),
            SizedBox(height: 16.h),
            PromptList(
              prompts: _promptTemplates,
              itemBuilder: _buildPromptCard,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptCard(Map<String, dynamic> prompt, int index) {
    return PromptCard(
      prompt: prompt,
      index: index,
      onToggleEnabled: (value) async {
        setState(() {
          _promptTemplates[index]['enabled'] = value;
        });
        await _savePromptTemplates();
      },
      onView: () => _showPromptDetail(prompt),
      onEdit: () => _showEditPromptDialog(prompt, index),
      onDelete: () => _deletePrompt(index),
    );
  }

  void _showAddPromptDialog() {
    _showPromptDialog();
  }

  void _showEditPromptDialog(Map<String, dynamic> prompt, int index) {
    _showPromptDialog(prompt: prompt, index: index);
  }

  void _showPromptDialog({Map<String, dynamic>? prompt, int? index}) {
    showDialog(
      context: context,
      builder: (context) => PromptEditDialog(
        prompt: prompt,
        index: index,
        onSave: (newPrompt, idx) async {
          setState(() {
            if (idx != null) {
              _promptTemplates[idx] = newPrompt;
            } else {
              _promptTemplates.add(newPrompt);
            }
          });
          await _savePromptTemplates();
        },
      ),
    );
  }

  void _showPromptDetail(Map<String, dynamic> prompt) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(prompt['name'] as String),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('分类：${prompt['category']}'),
                SizedBox(height: 8.h),
                Text('描述：${prompt['description']}'),
                SizedBox(height: 16.h),
                const Text('模板内容：',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    prompt['template'] as String,
                    style: TextStyle(fontSize: 12.sp, fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _deletePrompt(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这个Prompt吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              setState(() {
                _promptTemplates.removeAt(index);
              });
              await _savePromptTemplates();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Prompt删除成功'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
