import 'package:flutter/foundation.dart';
import 'package:kimo2/data/models/user.dart';
import 'package:kimo2/data/repositories/user_repository.dart';

/// 用户状态管理Provider（使用数据库持久化）
class UserProvider with ChangeNotifier {
  final UserRepository _repository = UserRepository();
  User? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;
  
  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  /// 登录（使用ID和密码）
  /// [userId] 用户ID（英文、数字、下划线）
  /// [password] 密码
  Future<bool> login(String userId, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // 硬编码可登录账号：killian / 665323
      if (userId == 'killian' && password == '665323') {
        final now = DateTime.now();
        final user = User(
          id: userId,
          nickname: 'Killian',
          phone: null,
          avatar: null,
          bio: '永远就是无数个瞬间',
          mbti: null,
          createdAt: now,
          updatedAt: now,
        );
        
        await _repository.saveUser(user);
        
        _user = user;
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'ID或密码错误';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// 注册（使用ID、密码、昵称等）
  /// [userId] 用户ID（英文、数字、下划线）
  /// [password] 密码
  /// [nickname] 昵称
  /// [mbti] MBTI类型（可选）
  /// [bio] 个性签名（可选）
  /// [avatar] 头像URL（可选）
  Future<bool> register(
    String userId,
    String password,
    String nickname, {
    String? mbti,
    String? bio,
    String? avatar,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final now = DateTime.now();
      final user = User(
        id: userId,
        nickname: nickname,
        phone: null,
        avatar: avatar,
        bio: bio ?? '永远就是无数个瞬间',
        mbti: mbti,
        createdAt: now,
        updatedAt: now,
        );
        
        await _repository.saveUser(user);
        
        _user = user;
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// 登出
  Future<void> logout() async {
    try {
      await _repository.logout();
      _user = null;
      _isAuthenticated = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
  
  /// 更新用户信息
  Future<void> updateUser(User user) async {
    try {
      await _repository.updateUser(user);
      _user = user;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
  
  /// 检查登录状态
  Future<void> checkAuthStatus() async {
    try {
      final isLoggedIn = await _repository.isLoggedIn();
      if (isLoggedIn) {
        _user = await _repository.getCurrentUser();
        _isAuthenticated = _user != null;
      } else {
        _isAuthenticated = false;
        _user = null;
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isAuthenticated = false;
      _user = null;
      notifyListeners();
    }
  }
  
  /// 初始化时检查登录状态
  Future<void> init() async {
    await checkAuthStatus();
  }
}
