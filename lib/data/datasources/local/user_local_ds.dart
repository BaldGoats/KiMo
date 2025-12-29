import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kimo2/core/constants/app_constants.dart';
import 'package:kimo2/core/errors/exceptions.dart';
import 'package:kimo2/data/models/user.dart';

/// 用户本地数据源
class UserLocalDataSource {
  final Database _db;
  final SharedPreferences _prefs;
  
  UserLocalDataSource(this._db, this._prefs);
  
  /// 获取当前用户ID
  String? getCurrentUserId() {
    return _prefs.getString(AppConstants.keyUserId);
  }
  
  /// 保存当前用户ID
  Future<void> saveCurrentUserId(String userId) async {
    await _prefs.setString(AppConstants.keyUserId, userId);
  }
  
  /// 清除当前用户ID
  Future<void> clearCurrentUserId() async {
    await _prefs.remove(AppConstants.keyUserId);
  }
  
  /// 保存用户token
  Future<void> saveUserToken(String token) async {
    await _prefs.setString(AppConstants.keyUserToken, token);
  }
  
  /// 获取用户token
  String? getUserToken() {
    return _prefs.getString(AppConstants.keyUserToken);
  }
  
  /// 清除用户token
  Future<void> clearUserToken() async {
    await _prefs.remove(AppConstants.keyUserToken);
  }
  
  /// 获取用户信息
  Future<Map<String, dynamic>?> getUserById(String id) async {
    try {
      final result = await _db.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      return result.isEmpty ? null : result.first;
    } catch (e) {
      throw DataException('获取用户信息失败: $e');
    }
  }
  
  /// 保存用户信息
  Future<void> saveUser(User user) async {
    try {
      await _db.insert(
        'users',
        user.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DataException('保存用户信息失败: $e');
    }
  }
  
  /// 更新用户信息
  Future<void> updateUser(User user) async {
    try {
      await _db.update(
        'users',
        user.toJson(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
    } catch (e) {
      throw DataException('更新用户信息失败: $e');
    }
  }
}








