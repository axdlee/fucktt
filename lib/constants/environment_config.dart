// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 环境枚举
enum Environment {
  dev,
  staging,
  prod,
}

/// 环境配置
///
/// 管理不同环境的配置参数
class EnvironmentConfig {
  final Environment _environment;
  final Map<String, String> _envVars;

  EnvironmentConfig(this._environment) : _envVars = _loadEnvVars(_environment);

  /// 获取当前环境
  Environment get environment => _environment;

  /// 判断是否为开发环境
  bool get isDev => _environment == Environment.dev;

  /// 判断是否为预发布环境
  bool get isStaging => _environment == Environment.staging;

  /// 判断是否为生产环境
  bool get isProd => _environment == Environment.prod;

  /// 从环境变量获取值
  String? getEnvVar(String key) {
    return _envVars[key];
  }

  /// 从环境变量获取字符串值
  String getString(String key, {String defaultValue = ''}) {
    return _envVars[key] ?? defaultValue;
  }

  /// 从环境变量获取整数值
  int getInt(String key, {int defaultValue = 0}) {
    final value = _envVars[key];
    if (value == null) return defaultValue;
    return int.tryParse(value) ?? defaultValue;
  }

  /// 从环境变量获取布尔值
  bool getBool(String key, {bool defaultValue = false}) {
    final value = _envVars[key];
    if (value == null) return defaultValue;
    return value.toLowerCase() == 'true' || value == '1';
  }

  /// 创建生产环境配置
  factory EnvironmentConfig.prod() {
    return EnvironmentConfig(Environment.prod);
  }

  /// 创建开发环境配置
  factory EnvironmentConfig.dev() {
    return EnvironmentConfig(Environment.dev);
  }

  /// 创建预发布环境配置
  factory EnvironmentConfig.staging() {
    return EnvironmentConfig(Environment.staging);
  }

  /// 从环境变量加载配置
  static Map<String, String> _loadEnvVars(Environment env) {
    final map = <String, String>{};

    return map;
  }
}
