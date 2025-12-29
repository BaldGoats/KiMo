import 'package:shared_preferences/shared_preferences.dart';
import 'package:kimo2/core/errors/exceptions.dart';
import 'package:kimo2/data/datasources/local/settings_local_ds.dart';
import 'package:kimo2/data/models/settings.dart';

/// 设置仓库
class SettingsRepository {
  SettingsLocalDataSource? _localDataSource;
  
  /// 懒加载初始化数据源
  Future<SettingsLocalDataSource> get _dataSource async {
    if (_localDataSource == null) {
      final prefs = await SharedPreferences.getInstance();
      _localDataSource = SettingsLocalDataSource(prefs);
    }
    return _localDataSource!;
  }
  
  /// 获取设置
  Future<AppSettings> getSettings() async {
    try {
      final dataSource = await _dataSource;
      return await dataSource.getSettings();
    } catch (e) {
      throw DataException('获取设置失败: $e');
    }
  }
  
  /// 保存设置
  Future<void> saveSettings(AppSettings settings) async {
    try {
      final dataSource = await _dataSource;
      await dataSource.saveSettings(settings);
    } catch (e) {
      throw DataException('保存设置失败: $e');
    }
  }
}

