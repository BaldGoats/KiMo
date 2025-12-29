import 'package:sqflite/sqflite.dart';
import 'package:kimo2/core/errors/exceptions.dart';
import 'package:kimo2/data/models/space.dart';

/// 空间本地数据源
class SpaceLocalDataSource {
  final Database _db;
  
  SpaceLocalDataSource(this._db);
  
  /// 获取所有空间
  Future<List<Map<String, dynamic>>> getSpaces() async {
    try {
      final result = await _db.query(
        'spaces',
        orderBy: 'createdAt ASC',
      );
      return result;
    } catch (e) {
      throw DataException('获取空间列表失败: $e');
    }
  }
  
  /// 根据ID获取空间
  Future<Map<String, dynamic>?> getSpaceById(String id) async {
    try {
      final result = await _db.query(
        'spaces',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      return result.isEmpty ? null : result.first;
    } catch (e) {
      throw DataException('获取空间失败: $e');
    }
  }
  
  /// 保存空间
  Future<void> saveSpace(Space space) async {
    try {
      await _db.insert(
        'spaces',
        space.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DataException('保存空间失败: $e');
    }
  }
  
  /// 删除空间
  Future<void> deleteSpace(String id) async {
    try {
      await _db.delete(
        'spaces',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw DataException('删除空间失败: $e');
    }
  }
  
  /// 更新空间
  Future<void> updateSpace(Space space) async {
    try {
      await _db.update(
        'spaces',
        space.toJson(),
        where: 'id = ?',
        whereArgs: [space.id],
      );
    } catch (e) {
      throw DataException('更新空间失败: $e');
    }
  }
}








