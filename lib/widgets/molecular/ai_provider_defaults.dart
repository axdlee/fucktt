// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// AI服务提供商默认配置工具类
class AIProviderDefaults {
  /// 获取服务商默认配置
  static Map<String, String> getProviderDefaults(String provider) {
    switch (provider) {
      case 'openai':
        return {
          'name': 'OpenAI',
          'baseUrl': 'https://api.openai.com/v1',
          'description': 'OpenAI官方API服务',
        };
      case 'deepseek':
        return {
          'name': 'DeepSeek',
          'baseUrl': 'https://api.deepseek.com/v1',
          'description': 'DeepSeek AI服务',
        };
      case 'anthropic':
        return {
          'name': 'Anthropic Claude',
          'baseUrl': 'https://api.anthropic.com',
          'description': 'Anthropic Claude AI服务',
        };
      case 'google':
        return {
          'name': 'Google Gemini',
          'baseUrl': 'https://generativelanguage.googleapis.com/v1',
          'description': 'Google Gemini AI服务',
        };
      case 'alibaba':
        return {
          'name': '通义千问',
          'baseUrl': 'https://dashscope.aliyuncs.com/api/v1',
          'description': '阿里云通义千问服务',
        };
      case 'siliconflow':
        return {
          'name': 'SiliconFlow',
          'baseUrl': 'https://api.siliconflow.cn/v1',
          'description': 'SiliconFlow AI服务平台',
        };
      case 'baidu':
        return {
          'name': '文心一言',
          'baseUrl': 'https://aip.baidubce.com/rpc/2.0/ai_custom/v1',
          'description': '百度文心一言服务',
        };
      default:
        return {
          'name': '自定义AI服务',
          'baseUrl': '',
          'description': '自定义AI服务接口',
        };
    }
  }
}
