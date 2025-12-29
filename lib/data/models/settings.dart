import 'package:kimo2/core/constants/note_types.dart';

/// 应用设置模型
class AppSettings {
  // 外观设置
  final String themeMode; // '浅色' | '深色' | '自动'
  final String fontSize; // '小' | '中' | '大'
  final String atmosphere; // 氛围色彩代码，默认 '8b5cf6' (夜紫)
  
  // 新建偏好
  final NoteType defaultNoteType;
  final String newButtonPosition; // '左' | '右'
  
  // AI功能管理
  final bool aiSuggestionsEnabled;
  final bool lowVoiceSuggestion; // 低声建议者
  final bool inspirationEcho; // 灵感回声
  final bool chordSuggestion; // 简谱和弦建议
  
  // 数据与隐私
  final String backupFrequency; // '每日' | '每周' | '每月'
  
  // 交互设置
  final bool hapticFeedbackEnabled; // 震动反馈开关
  
  AppSettings({
    this.themeMode = '自动',
    this.fontSize = '中',
    this.atmosphere = '8b5cf6', // 默认夜紫
    this.defaultNoteType = NoteType.moment,
    this.newButtonPosition = '右',
    this.aiSuggestionsEnabled = true,
    this.lowVoiceSuggestion = false,
    this.inspirationEcho = false,
    this.chordSuggestion = false,
    this.backupFrequency = '每周',
    this.hapticFeedbackEnabled = true,
  });
  
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: json['themeMode'] as String? ?? '自动',
      fontSize: json['fontSize'] as String? ?? '中',
      atmosphere: json['atmosphere'] as String? ?? '8b5cf6',
      defaultNoteType: NoteType.values.firstWhere(
        (e) => e.toString().split('.').last == json['defaultNoteType'],
        orElse: () => NoteType.moment,
      ),
      newButtonPosition: json['newButtonPosition'] as String? ?? '右',
      aiSuggestionsEnabled: json['aiSuggestionsEnabled'] as bool? ?? true,
      lowVoiceSuggestion: json['lowVoiceSuggestion'] as bool? ?? false,
      inspirationEcho: json['inspirationEcho'] as bool? ?? false,
      chordSuggestion: json['chordSuggestion'] as bool? ?? false,
      backupFrequency: json['backupFrequency'] as String? ?? '每周',
      hapticFeedbackEnabled: json['hapticFeedbackEnabled'] as bool? ?? true,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode,
      'fontSize': fontSize,
      'atmosphere': atmosphere,
      'defaultNoteType': defaultNoteType.toString().split('.').last,
      'newButtonPosition': newButtonPosition,
      'aiSuggestionsEnabled': aiSuggestionsEnabled,
      'lowVoiceSuggestion': lowVoiceSuggestion,
      'inspirationEcho': inspirationEcho,
      'chordSuggestion': chordSuggestion,
      'backupFrequency': backupFrequency,
      'hapticFeedbackEnabled': hapticFeedbackEnabled,
    };
  }
  
  AppSettings copyWith({
    String? themeMode,
    String? fontSize,
    String? atmosphere,
    NoteType? defaultNoteType,
    String? newButtonPosition,
    bool? aiSuggestionsEnabled,
    bool? lowVoiceSuggestion,
    bool? inspirationEcho,
    bool? chordSuggestion,
    String? backupFrequency,
    bool? hapticFeedbackEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      fontSize: fontSize ?? this.fontSize,
      atmosphere: atmosphere ?? this.atmosphere,
      defaultNoteType: defaultNoteType ?? this.defaultNoteType,
      newButtonPosition: newButtonPosition ?? this.newButtonPosition,
      aiSuggestionsEnabled: aiSuggestionsEnabled ?? this.aiSuggestionsEnabled,
      lowVoiceSuggestion: lowVoiceSuggestion ?? this.lowVoiceSuggestion,
      inspirationEcho: inspirationEcho ?? this.inspirationEcho,
      chordSuggestion: chordSuggestion ?? this.chordSuggestion,
      backupFrequency: backupFrequency ?? this.backupFrequency,
      hapticFeedbackEnabled: hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
    );
  }
}



