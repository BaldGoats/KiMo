import 'package:shared_preferences/shared_preferences.dart';
import 'package:kimo2/core/errors/exceptions.dart';
import 'package:kimo2/data/datasources/local/user_local_ds.dart';
import 'package:kimo2/data/datasources/local/local_database.dart';
import 'package:kimo2/data/models/user.dart';

/// 用户仓库
class UserRepository {
  UserLocalDataSource? _localDataSource;
  SharedPreferences? _prefs;
  
  /// 懒加载初始化数据源
  Future<UserLocalDataSource> get _dataSource async {
    if (_localDataSource == null) {
      final db = await LocalDatabase.database;
      _prefs ??= await SharedPreferences.getInstance();
      _localDataSource = UserLocalDataSource(db, _prefs!);
    }
    return _localDataSource!;
  }
  
  /// 获取当前用户
  Future<User?> getCurrentUser() async {
    try {
      final dataSource = await _dataSource;
      final userId = dataSource.getCurrentUserId();
      if (userId == null) return null;
      
      final userData = await dataSource.getUserById(userId);
      if (userData == null) return null;
      
      return User.fromJson(userData);
    } catch (e) {
      throw DataException('获取当前用户失败: $e');
    }
  }
  
  /// 保存用户信息
  Future<void> saveUser(User user) async {
    try {
      final dataSource = await _dataSource;
      await dataSource.saveUser(user);
      await dataSource.saveCurrentUserId(user.id);
    } catch (e) {
      throw DataException('保存用户信息失败: $e');
    }
  }
  
  /// 更新用户信息
  Future<void> updateUser(User user) async {
    try {
      final dataSource = await _dataSource;
      await dataSource.updateUser(user);
    } catch (e) {
      throw DataException('更新用户信息失败: $e');
    }
  }
  
  /// 登录（本地验证，实际应该调用远程API）
  Future<User> login(String phone, String password) async {
    try {
      await _dataSource;
      // TODO: 这里应该调用远程API进行验证
      // 目前仅做本地存储
      throw UnimplementedError('登录功能需要实现远程API');
    } catch (e) {
      throw AuthException('登录失败: $e');
    }
  }
  
  /// 注册（本地存储，实际应该调用远程API）
  Future<User> register(String phone, String password, String nickname) async {
    try {
      await _dataSource;
      // TODO: 这里应该调用远程API进行注册
      // 目前仅做本地存储
      throw UnimplementedError('注册功能需要实现远程API');
    } catch (e) {
      throw AuthException('注册失败: $e');
    }
  }
  
  /// 登出
  Future<void> logout() async {
    try {
      final dataSource = await _dataSource;
      await dataSource.clearCurrentUserId();
      await dataSource.clearUserToken();
    } catch (e) {
      throw DataException('登出失败: $e');
    }
  }
  
  /// 检查是否已登录
  Future<bool> isLoggedIn() async {
    try {
      final dataSource = await _dataSource;
      final userId = dataSource.getCurrentUserId();
      return userId != null;
    } catch (e) {
      return false;
    }
  }
}

