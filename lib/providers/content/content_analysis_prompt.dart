// ignore_for_file: prefer_const_declarations
/// AI分析提示词模板
final String contentAnalysisPrompt = '''你是一个专业的内容分析师。请分析以下内容的价值观倾向：

内容：{{content}}

用户价值观偏好：
{{userValues}}

请从以下维度分析：
1. 情感倾向（positive/negative/neutral，0-1分）
2. 价值观匹配度（与用户偏好的匹配程度，0-1分）
3. 主要主题标签
4. 风险评估（是否包含不当内容）

请以JSON格式返回结果：
{
  "overallScore": 0.7,
  "valueScores": {"正面价值观": 0.8, "家庭价值观": 0.6},
  "sentiment": {
    "positive": 0.6,
    "negative": 0.2,
    "neutral": 0.2,
    "dominantSentiment": "positive"
  },
  "topics": ["家庭", "教育"],
  "riskLevel": "low"
}''';
