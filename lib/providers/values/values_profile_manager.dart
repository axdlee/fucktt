// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../../models/value_template_model.dart';
import '../../services/storage_service.dart';

/// 价值观档案管理器
///
/// 负责用户价值观档案的CRUD操作
/// 包括黑白名单管理、权重调整等功能
class ValuesProfileManager {
  /// 加载用户价值观档案
  ///
  /// 从Hive存储中加载黑白名单，并创建用户档案
  Future<UserValuesProfile> loadUserProfile() async {
    // 从存储中加载黑白名单
    final blacklistBox = await StorageService.blacklistBox;
    final whitelistBox = await StorageService.whitelistBox;

    final blacklist = blacklistBox.values.cast<String>().toList();
    final whitelist = whitelistBox.values.cast<String>().toList();

    // 创建用户价值观档案
    final profile = UserValuesProfile(
      userId: 'default_user',
      templateWeights: {},
      blacklist: blacklist,
      whitelist: whitelist,
      customCategories: {},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return profile;
  }

  /// 创建默认用户档案
  UserValuesProfile createDefaultProfile() {
    return UserValuesProfile(
      userId: 'default_user',
      templateWeights: {},
      blacklist: [],
      whitelist: [],
      customCategories: {},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// 更新用户价值观权重
  ///
  /// [profile] 当前用户档案
  /// [templateId] 模板ID
  /// [weight] 新权重值（0.0-1.0）
  UserValuesProfile updateUserWeight(
    UserValuesProfile profile,
    String templateId,
    double weight,
  ) {
    final newWeights = Map<String, double>.from(profile.templateWeights);
    newWeights[templateId] = weight.clamp(0.0, 1.0);

    return profile.copyWith(
      templateWeights: newWeights,
      updatedAt: DateTime.now(),
    );
  }

  /// 添加黑名单关键词
  ///
  /// [profile] 当前用户档案
  /// [keyword] 要添加的关键词
  ///
  /// 如果关键词已存在，则不做任何操作
  Future<UserValuesProfile> addBlacklistKeyword(
    UserValuesProfile profile,
    String keyword,
  ) async {
    if (profile.blacklist.contains(keyword)) {
      return profile; // 关键词已存在，不做任何操作
    }

    final blacklistBox = await StorageService.blacklistBox;

    // 持久化到数据库
    await blacklistBox.put(keyword, keyword);

    // 更新内存中的数据
    final newBlacklist = List<String>.from(profile.blacklist)..add(keyword);

    return profile.copyWith(
      blacklist: newBlacklist,
      updatedAt: DateTime.now(),
    );
  }

  /// 移除黑名单关键词
  ///
  /// [profile] 当前用户档案
  /// [keyword] 要移除的关键词
  Future<UserValuesProfile> removeBlacklistKeyword(
    UserValuesProfile profile,
    String keyword,
  ) async {
    if (!profile.blacklist.contains(keyword)) {
      return profile; // 关键词不存在，不做任何操作
    }

    final blacklistBox = await StorageService.blacklistBox;

    // 从数据库中删除
    await blacklistBox.delete(keyword);

    // 更新内存中的数据
    final newBlacklist = List<String>.from(profile.blacklist)..remove(keyword);

    return profile.copyWith(
      blacklist: newBlacklist,
      updatedAt: DateTime.now(),
    );
  }

  /// 添加白名单关键词
  ///
  /// [profile] 当前用户档案
  /// [keyword] 要添加的关键词
  ///
  /// 如果关键词已存在，则不做任何操作
  Future<UserValuesProfile> addWhitelistKeyword(
    UserValuesProfile profile,
    String keyword,
  ) async {
    if (profile.whitelist.contains(keyword)) {
      return profile; // 关键词已存在，不做任何操作
    }

    final whitelistBox = await StorageService.whitelistBox;

    // 持久化到数据库
    await whitelistBox.put(keyword, keyword);

    // 更新内存中的数据
    final newWhitelist = List<String>.from(profile.whitelist)..add(keyword);

    return profile.copyWith(
      whitelist: newWhitelist,
      updatedAt: DateTime.now(),
    );
  }

  /// 移除白名单关键词
  ///
  /// [profile] 当前用户档案
  /// [keyword] 要移除的关键词
  Future<UserValuesProfile> removeWhitelistKeyword(
    UserValuesProfile profile,
    String keyword,
  ) async {
    if (!profile.whitelist.contains(keyword)) {
      return profile; // 关键词不存在，不做任何操作
    }

    final whitelistBox = await StorageService.whitelistBox;

    // 从数据库中删除
    await whitelistBox.delete(keyword);

    // 更新内存中的数据
    final newWhitelist = List<String>.from(profile.whitelist)..remove(keyword);

    return profile.copyWith(
      whitelist: newWhitelist,
      updatedAt: DateTime.now(),
    );
  }

  /// 从配置数据导入用户档案
  ///
  /// [configData] 配置数据Map
  ///
  /// 如果配置数据中没有userProfile字段，则返回null
  UserValuesProfile? importProfileFromConfig(
    Map<String, dynamic> configData,
  ) {
    if (configData.containsKey('userProfile')) {
      return UserValuesProfile.fromJson(configData['userProfile']);
    }
    return null;
  }

  /// 导出用户档案为JSON格式
  Map<String, dynamic>? exportProfile(UserValuesProfile? profile) {
    return profile?.toJson();
  }
}
