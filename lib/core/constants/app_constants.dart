/// 应用常量定义
class AppConstants {
  // 应用信息
  static const String appName = 'KiMo';
  static const String appVersion = '1.0.0';
  
  // 数据库相关
  static const String databaseName = 'kimo.db';
  static const int databaseVersion = 1;
  
  // 存储键名
  static const String keyUserId = 'user_id';
  static const String keyUserToken = 'user_token';
  static const String keyThemeMode = 'theme_mode';
  static const String keyFontSize = 'font_size';
  static const String keyDefaultNoteType = 'default_note_type';
  static const String keyNewButtonPosition = 'new_button_position';
  static const String keyAISuggestionsEnabled = 'ai_suggestions_enabled';
  static const String keyBackupFrequency = 'backup_frequency';
  
  // 默认值
  static const String defaultSpaceName = '全部';
  static const String defaultUserBio = '永远就是无数个瞬间';
  
  // 限制
  static const int minSpaceNameLength = 1;
  static const int maxSpaceNameLength = 20; // 20个字符，汉字占2个，英文占1个
  
  // 自动保存
  static const Duration autoSaveInterval = Duration(seconds: 10);
  
  // 备份频率选项
  static const List<String> backupFrequencies = ['每日', '每周', '每月'];
  
  // 字体大小选项
  static const List<String> fontSizes = ['小', '中', '大'];
  
  // 主题模式
  static const List<String> themeModes = ['浅色', '深色', '自动'];
}

