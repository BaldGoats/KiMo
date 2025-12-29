import 'package:kimo2/core/errors/exceptions.dart';
import 'package:kimo2/data/datasources/local/space_local_ds.dart';
import 'package:kimo2/data/datasources/local/local_database.dart';
import 'package:kimo2/data/models/space.dart';

/// 空间仓库
class SpaceRepository {
  SpaceLocalDataSource? _localDataSource;
  
  /// 懒加载初始化数据源
  Future<SpaceLocalDataSource> get _dataSource async {
    if (_localDataSource == null) {
      final db = await LocalDatabase.database;
      _localDataSource = SpaceLocalDataSource(db);
    }
    return _localDataSource!;
  }
  
  /// 获取所有空间
  Future<List<Space>> getSpaces() async {
    try {
      final dataSource = await _dataSource;
      final spacesData = await dataSource.getSpaces();
      return spacesData.map((data) => Space.fromJson(data)).toList();
    } catch (e) {
      throw DataException('获取空间列表失败: $e');
    }
  }
  
  /// 根据ID获取空间
  Future<Space?> getSpaceById(String id) async {
    try {
      final dataSource = await _dataSource;
      final spaceData = await dataSource.getSpaceById(id);
      if (spaceData == null) return null;
      return Space.fromJson(spaceData);
    } catch (e) {
      throw DataException('获取空间失败: $e');
    }
  }
  
  /// 保存空间
  Future<void> saveSpace(Space space) async {
    try {
      final dataSource = await _dataSource;
      await dataSource.saveSpace(space);
    } catch (e) {
      throw DataException('保存空间失败: $e');
    }
  }
  
  /// 更新空间
  Future<void> updateSpace(Space space) async {
    try {
      final dataSource = await _dataSource;
      await dataSource.updateSpace(space);
    } catch (e) {
      throw DataException('更新空间失败: $e');
    }
  }
  
  /// 删除空间
  Future<void> deleteSpace(String id) async {
    try {
      final dataSource = await _dataSource;
      await dataSource.deleteSpace(id);
    } catch (e) {
      throw DataException('删除空间失败: $e');
    }
  }
}

