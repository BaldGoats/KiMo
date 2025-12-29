import 'package:flutter/foundation.dart';
import 'package:kimo2/data/models/space.dart';
import 'package:kimo2/core/theme/colors.dart';
import 'package:kimo2/core/constants/app_constants.dart';
import 'package:kimo2/data/repositories/space_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 空间状态管理Provider（使用数据库持久化）
class SpaceProvider with ChangeNotifier {
  final SpaceRepository _repository = SpaceRepository();
  List<Space> _spaces = [];
  Space? _currentSpace;
  bool _isLoading = false;
  String? _error;
  
  // Getters
  List<Space> get spaces => _spaces;
  Space? get currentSpace => _currentSpace;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  /// 加载空间列表
  Future<void> loadSpaces() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _spaces = await _repository.getSpaces();
      
      final prefs = await SharedPreferences.getInstance();
      final currentSpaceId = prefs.getString('current_space_id');
      if (currentSpaceId != null && _spaces.isNotEmpty) {
        try {
          _currentSpace = _spaces.firstWhere((s) => s.id == currentSpaceId);
        } catch (e) {
          _currentSpace = _spaces.isNotEmpty ? _spaces.first : null;
        }
      } else {
        _currentSpace = null;
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// 设置当前空间
  Future<void> setCurrentSpace(Space? space) async {
    _currentSpace = space;
    
    final prefs = await SharedPreferences.getInstance();
    if (space != null) {
      await prefs.setString('current_space_id', space.id);
    } else {
      await prefs.remove('current_space_id');
    }
    
    notifyListeners();
  }
  
  /// 添加空间
  Future<void> addSpace(String name, int color) async {
    try {
      final space = Space(
        id: 'space_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        color: color,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        noteCount: 0,
      );
      
      await _repository.saveSpace(space);
      
      _spaces.add(space);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
  
  /// 更新空间
  Future<void> updateSpace(Space space) async {
    try {
      final updatedSpace = space.copyWith(updatedAt: DateTime.now());
      
      await _repository.updateSpace(updatedSpace);
      
      final index = _spaces.indexWhere((s) => s.id == space.id);
      if (index != -1) {
        _spaces[index] = updatedSpace;
      }
      if (_currentSpace?.id == space.id) {
        _currentSpace = updatedSpace;
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
  
  /// 删除空间
  Future<void> deleteSpace(String spaceId) async {
    try {
      await _repository.deleteSpace(spaceId);
      
      _spaces.removeWhere((s) => s.id == spaceId);
      if (_currentSpace?.id == spaceId) {
        _currentSpace = _spaces.isNotEmpty ? _spaces.first : null;
        if (_currentSpace != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('current_space_id', _currentSpace!.id);
        }
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
