// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import 'box_initializer.dart';

/// 数据维护器
///
/// 负责清理过期数据和维护数据完整性
class DataMaintenance {
  /// 清理过期数据
  static Future<Map<String, int>> cleanupExpiredData(
      {int retentionDays = 30}) async {
    log('🧹 开始清理过期数据（保留 $retentionDays 天）...');

    final now = DateTime.now();

    // 清理过期的行为日志
    final behaviorBox = await BoxInitializer.behaviorLogBox;
    final expiredLogs = behaviorBox.values
        .where((log) => now.difference(log.timestamp).inDays > retentionDays)
        .toList();

    for (final log in expiredLogs) {
      await behaviorBox.delete(log.id);
    }

    // 清理过期的分析结果
    final analysisBox = await BoxInitializer.analysisResultBox;
    final expiredResults = analysisBox.values
        .where((result) =>
            now.difference(result.analyzedAt).inDays > retentionDays)
        .toList();

    for (final result in expiredResults) {
      await analysisBox.delete(result.id);
    }

    log('✅ 数据清理完成：${expiredLogs.length} 条过期日志，${expiredResults.length} 条过期分析结果');

    return {
      'expiredLogs': expiredLogs.length,
      'expiredResults': expiredResults.length,
    };
  }

  /// 清空所有数据（危险操作，需谨慎使用）
  static Future<void> clearAllData() async {
    log('⚠️ 开始清空所有数据...');

    final userConfigBox = await BoxInitializer.userConfigBox;
    final aiProviderBox = await BoxInitializer.aiProviderBox;
    final valueTemplateBox = await BoxInitializer.valueTemplateBox;
    final promptTemplateBox = await BoxInitializer.promptTemplateBox;
    final behaviorLogBox = await BoxInitializer.behaviorLogBox;
    final analysisResultBox = await BoxInitializer.analysisResultBox;
    final aiInsightBox = await BoxInitializer.aiInsightBox;
    final settingsBox = await BoxInitializer.settingsBox;
    final cacheBox = await BoxInitializer.cacheBox;
    final blacklistBox = await BoxInitializer.blacklistBox;
    final whitelistBox = await BoxInitializer.whitelistBox;

    await userConfigBox.clear();
    await aiProviderBox.clear();
    await valueTemplateBox.clear();
    await promptTemplateBox.clear();
    await behaviorLogBox.clear();
    await analysisResultBox.clear();
    await aiInsightBox.clear();
    await settingsBox.clear();
    await cacheBox.clear();
    await blacklistBox.clear();
    await whitelistBox.clear();

    log('✅ 所有数据已清空');
  }

  /// 获取数据统计信息
  static Future<Map<String, int>> getDataStatistics() async {
    final userConfigBox = await BoxInitializer.userConfigBox;
    final aiProviderBox = await BoxInitializer.aiProviderBox;
    final valueTemplateBox = await BoxInitializer.valueTemplateBox;
    final promptTemplateBox = await BoxInitializer.promptTemplateBox;
    final behaviorLogBox = await BoxInitializer.behaviorLogBox;
    final analysisResultBox = await BoxInitializer.analysisResultBox;
    final aiInsightBox = await BoxInitializer.aiInsightBox;
    final settingsBox = await BoxInitializer.settingsBox;
    final cacheBox = await BoxInitializer.cacheBox;
    final blacklistBox = await BoxInitializer.blacklistBox;
    final whitelistBox = await BoxInitializer.whitelistBox;

    return {
      'userConfigs': userConfigBox.length,
      'aiProviders': aiProviderBox.length,
      'valueTemplates': valueTemplateBox.length,
      'promptTemplates': promptTemplateBox.length,
      'behaviorLogs': behaviorLogBox.length,
      'analysisResults': analysisResultBox.length,
      'aiInsights': aiInsightBox.length,
      'settings': settingsBox.length,
      'cacheItems': cacheBox.length,
      'blacklistItems': blacklistBox.length,
      'whitelistItems': whitelistBox.length,
    };
  }

  /// 清空缓存
  static Future<void> clearCache() async {
    log('🧹 开始清空缓存...');
    final cacheBox = await BoxInitializer.cacheBox;
    await cacheBox.clear();
    log('✅ 缓存已清空');
  }

  /// 获取用户ID
  static Future<String?> getUserId() async {
    final box = await BoxInitializer.settingsBox;
    return box.get('user_id') as String?;
  }

  /// 设置用户ID
  static Future<void> setUserId(String userId) async {
    final box = await BoxInitializer.settingsBox;
    await box.put('user_id', userId);
    log('✅ 用户ID已设置: $userId');
  }

  /// 生成新的用户ID
  static String generateUserId() {
    return 'user_${DateTime.now().millisecondsSinceEpoch}';
  }
}
