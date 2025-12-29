import 'package:flutter/foundation.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/data/models/settings.dart';

/// 设置状态管理Provider（使用硬编码测试数据）
class SettingsProvider with ChangeNotifier {
  AppSettings _settings = AppSettings();
  
  // Getters
  AppSettings get settings => _settings;
  
  /// 加载设置
  Future<void> loadSettings() async {
    try {
      // TODO: 从本地存储加载设置
      // 硬编码：使用默认设置
      _settings = AppSettings();
      notifyListeners();
    } catch (e) {
      // 使用默认设置
      _settings = AppSettings();
      notifyListeners();
    }
  }
  
  /// 初始化时加载设置
  Future<void> init() async {
    await loadSettings();
  }
  
  /// 更新设置
  Future<void> updateSettings(AppSettings newSettings) async {
    try {
      // TODO: 保存到本地存储
      _settings = newSettings;
      notifyListeners();
    } catch (e) {
      // 处理错误
      rethrow;
    }
  }
  
  /// 更新主题模式
  Future<void> updateThemeMode(String themeMode) async {
    final newSettings = _settings.copyWith(themeMode: themeMode);
    await updateSettings(newSettings);
  }
  
  /// 更新字体大小
  Future<void> updateFontSize(String fontSize) async {
    final newSettings = _settings.copyWith(fontSize: fontSize);
    await updateSettings(newSettings);
  }
  
  /// 更新氛围色彩
  Future<void> updateAtmosphere(String atmosphere) async {
    final newSettings = _settings.copyWith(atmosphere: atmosphere);
    await updateSettings(newSettings);
  }
  
  /// 更新默认笔记类型
  Future<void> updateDefaultNoteType(NoteType type) async {
    final newSettings = _settings.copyWith(defaultNoteType: type);
    await updateSettings(newSettings);
  }
  
  /// 更新AI功能开关
  Future<void> updateAISettings({
    bool? aiSuggestionsEnabled,
    bool? lowVoiceSuggestion,
    bool? inspirationEcho,
    bool? chordSuggestion,
  }) async {
    final newSettings = _settings.copyWith(
      aiSuggestionsEnabled: aiSuggestionsEnabled,
      lowVoiceSuggestion: lowVoiceSuggestion,
      inspirationEcho: inspirationEcho,
      chordSuggestion: chordSuggestion,
    );
    await updateSettings(newSettings);
  }
  
  /// 更新震动反馈开关
  Future<void> updateHapticFeedback(bool enabled) async {
    final newSettings = _settings.copyWith(hapticFeedbackEnabled: enabled);
    await updateSettings(newSettings);
  }
}
