// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../../models/ai_provider_model.dart';
import '../../models/value_template_model.dart';
import '../../models/prompt_template_model.dart';
import '../../models/user_config_model.dart';

/// 备份数据模型
class BackupData {
  final String version;
  final String signature;
  final DateTime timestamp;
  final UserConfigModel? userConfig;
  final List<AIProviderModel> aiProviders;
  final List<ValueTemplateModel> valueTemplates;
  final List<PromptTemplateModel> promptTemplates;
  final Map<String, dynamic> settings;
  final Map<String, dynamic> metadata;

  BackupData({
    required this.version,
    required this.signature,
    required this.timestamp,
    this.userConfig,
    this.aiProviders = const [],
    this.valueTemplates = const [],
    this.promptTemplates = const [],
    this.settings = const {},
    this.metadata = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'signature': signature,
      'timestamp': timestamp.toIso8601String(),
      'userConfig': userConfig?.toJson(),
      'aiProviders': aiProviders.map((p) => p.toJson()).toList(),
      'valueTemplates': valueTemplates.map((t) => t.toJson()).toList(),
      'promptTemplates': promptTemplates.map((t) => t.toJson()).toList(),
      'settings': settings,
      'metadata': metadata,
    };
  }

  factory BackupData.fromJson(Map<String, dynamic> json) {
    return BackupData(
      version: json['version'] as String,
      signature: json['signature'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      userConfig: json['userConfig'] != null
          ? UserConfigModel.fromJson(json['userConfig'] as Map<String, dynamic>)
          : null,
      aiProviders: (json['aiProviders'] as List? ?? [])
          .map((p) => AIProviderModel.fromJson(p as Map<String, dynamic>))
          .toList(),
      valueTemplates: (json['valueTemplates'] as List? ?? [])
          .map((t) => ValueTemplateModel.fromJson(t as Map<String, dynamic>))
          .toList(),
      promptTemplates: (json['promptTemplates'] as List? ?? [])
          .map((t) => PromptTemplateModel.fromJson(t as Map<String, dynamic>))
          .toList(),
      settings: json['settings'] as Map<String, dynamic>? ?? {},
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  /// 获取备份摘要信息
  Map<String, dynamic> getSummary() {
    return {
      'version': version,
      'timestamp': timestamp.toIso8601String(),
      'userConfig': userConfig != null,
      'aiProviders': aiProviders.length,
      'valueTemplates': valueTemplates.length,
      'promptTemplates': promptTemplates.length,
      'settings': settings.length,
    };
  }
}

/// 备份文件信息
class BackupFileInfo {
  final String fileName;
  final String filePath;
  final int fileSize;
  final DateTime createdAt;
  final BackupMetadata? metadata;

  BackupFileInfo({
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.createdAt,
    this.metadata,
  });

  String get formattedSize {
    if (fileSize < 1024) {
      return '${fileSize}B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)}KB';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
  }

  /// 获取显示用的文件名（不含路径）
  String get displayName {
    return fileName
        .replaceAll('value_filter_backup_', '')
        .replaceAll('.json', '');
  }
}

/// 备份元数据
class BackupMetadata {
  final String version;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  BackupMetadata({
    required this.version,
    required this.timestamp,
    this.metadata = const {},
  });

  factory BackupMetadata.fromJson(Map<String, dynamic> json) {
    return BackupMetadata(
      version: json['version'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  /// 获取设备信息
  Map<String, dynamic>? get deviceInfo {
    return metadata['deviceInfo'] as Map<String, dynamic>?;
  }

  /// 获取应用版本
  String? get appVersion {
    return metadata['appVersion'] as String?;
  }

  /// 获取导出者
  String? get exportedBy {
    return metadata['exportedBy'] as String?;
  }
}

/// 备份异常
class BackupException implements Exception {
  final String message;

  BackupException(this.message);

  @override
  String toString() => 'BackupException: $message';
}
