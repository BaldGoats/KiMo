import 'package:shared_preferences/shared_preferences.dart';
import 'package:kimo2/core/constants/app_constants.dart';
import 'package:kimo2/core/errors/exceptions.dart';
import 'package:kimo2/data/models/settings.dart';
import 'dart:convert';

/// 设置本地数据源
class SettingsLocalDataSource {
  final SharedPreferences _prefs;
  
  SettingsLocalDataSource(this._prefs);
  
  /// 获取设置
  Future<AppSettings> getSettings() async {
    try {
      final settingsJson = _prefs.getString('app_settings');
      if (settingsJson == null) {
        return AppSettings(); // 返回默认设置
      }
      final map = jsonDecode(settingsJson) as Map<String, dynamic>;
      return AppSettings.fromJson(map);
    } catch (e) {
      return AppSettings(); // 出错时返回默认设置
    }
  }
  
  /// 保存设置
  Future<void> saveSettings(AppSettings settings) async {
    try {
      final settingsJson = jsonEncode(settings.toJson());
      await _prefs.setString('app_settings', settingsJson);
      
      // 同时保存单独的设置项（便于快速访问）
      await _prefs.setString(AppConstants.keyThemeMode, settings.themeMode);
      await _prefs.setString(AppConstants.keyFontSize, settings.fontSize);
      await _prefs.setString(
        AppConstants.keyDefaultNoteType,
        settings.defaultNoteType.toString().split('.').last,
      );
      await _prefs.setString(
        AppConstants.keyNewButtonPosition,
        settings.newButtonPosition,
      );
      await _prefs.setBool(
        AppConstants.keyAISuggestionsEnabled,
        settings.aiSuggestionsEnabled,
      );
      await _prefs.setString(
        AppConstants.keyBackupFrequency,
        settings.backupFrequency,
      );
    } catch (e) {
      throw DataException('保存设置失败: $e');
    }
  }
  
  /// 获取单个设置项
  String? getStringSetting(String key) {
    return _prefs.getString(key);
  }
  
  /// 保存单个设置项
  Future<void> setStringSetting(String key, String value) async {
    await _prefs.setString(key, value);
  }
  
  /// 获取布尔设置项
  bool? getBoolSetting(String key) {
    return _prefs.getBool(key);
  }
  
  /// 保存布尔设置项
  Future<void> setBoolSetting(String key, bool value) async {
    await _prefs.setBool(key, value);
  }
}








