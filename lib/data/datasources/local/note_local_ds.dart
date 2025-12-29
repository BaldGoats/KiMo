import 'package:sqflite/sqflite.dart';
import 'package:kimo2/core/errors/exceptions.dart';
import 'package:kimo2/data/datasources/local/local_database.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'dart:convert';

/// 笔记本地数据源
class NoteLocalDataSource {
  final Database _db;
  
  NoteLocalDataSource(this._db);
  
  /// 获取所有笔记
  Future<List<Map<String, dynamic>>> getNotes({
    String? spaceId,
    bool includeDeleted = false,
  }) async {
    try {
      String query = 'SELECT * FROM notes WHERE 1=1';
      List<dynamic> args = [];
      
      if (spaceId != null) {
        query += ' AND spaceId = ?';
        args.add(spaceId);
      }
      
      if (!includeDeleted) {
        query += ' AND isDeleted = 0';
      }
      
      query += ' ORDER BY isPinned DESC, createdAt DESC';
      
      final notes = await _db.rawQuery(query, args);
      
      // 为每个笔记添加扩展数据
      final List<Map<String, dynamic>> notesWithExtras = [];
      for (final note in notes) {
        final noteId = note['id'] as String;
        final extras = await _db.query(
          'note_extras',
          where: 'noteId = ?',
          whereArgs: [noteId],
          limit: 1,
        );
        
        final noteWithExtras = Map<String, dynamic>.from(note);
        if (extras.isNotEmpty) {
          noteWithExtras.addAll(extras.first);
        }
        notesWithExtras.add(noteWithExtras);
      }
      
      return notesWithExtras;
    } catch (e) {
      throw DataException('获取笔记失败: $e');
    }
  }
  
  /// 根据ID获取笔记
  Future<Map<String, dynamic>?> getNoteById(String id) async {
    try {
      final result = await _db.query(
        'notes',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      
      if (result.isEmpty) return null;
      
      final note = result.first;
      // 获取扩展数据
      final extras = await _db.query(
        'note_extras',
        where: 'noteId = ?',
        whereArgs: [id],
        limit: 1,
      );
      
      if (extras.isNotEmpty) {
        note.addAll(extras.first);
      }
      
      return note;
    } catch (e) {
      throw DataException('获取笔记失败: $e');
    }
  }
  
  /// 保存笔记
  /// 
  /// TODO: 图片路径存储设计
  /// 1. imagePaths 字段存储图片的相对路径列表（JSON格式）
  /// 2. 图片文件存储在应用数据目录/images/{noteId}/ 下
  /// 3. 路径格式建议：相对路径如 "image1.jpg" 或 "images/{noteId}/image1.jpg"
  /// 4. 数据库只存储路径字符串，不存储图片二进制数据
  Future<void> saveNote(Note note) async {
    try {
      final noteJson = note.toJson();
      final noteData = <String, dynamic>{};
      final extrasData = <String, dynamic>{'noteId': note.id};
      
      // 分离基础数据和扩展数据
      for (var entry in noteJson.entries) {
        if (_isExtraField(entry.key)) {
          // 将列表转换为JSON字符串
          // imagePaths 等列表字段以JSON字符串形式存储在 note_extras 表中
          if (entry.value is List) {
            extrasData[entry.key] = jsonEncode(entry.value);
          } else {
            extrasData[entry.key] = entry.value;
          }
        } else {
          noteData[entry.key] = entry.value;
        }
      }
      
      // 保存笔记基础数据
      await _db.insert(
        'notes',
        noteData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      
      // 保存扩展数据（包括 imagePaths）
      // imagePaths 以 JSON 字符串形式存储在 note_extras 表的 imagePaths 字段中
      await _db.insert(
        'note_extras',
        extrasData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DataException('保存笔记失败: $e');
    }
  }
  
  /// 删除笔记（软删除）
  Future<void> deleteNote(String id) async {
    try {
      await _db.update(
        'notes',
        {
          'isDeleted': 1,
          'deletedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw DataException('删除笔记失败: $e');
    }
  }
  
  /// 永久删除笔记
  Future<void> permanentlyDeleteNote(String id) async {
    try {
      await _db.delete('note_extras', where: 'noteId = ?', whereArgs: [id]);
      await _db.delete('notes', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw DataException('永久删除笔记失败: $e');
    }
  }
  
  /// 搜索笔记
  Future<List<Map<String, dynamic>>> searchNotes(String query) async {
    try {
      final searchTerm = '%$query%';
      final notes = await _db.rawQuery(
        '''
        SELECT * FROM notes 
        WHERE (title LIKE ? OR content LIKE ?) 
        AND isDeleted = 0
        ORDER BY createdAt DESC
        ''',
        [searchTerm, searchTerm],
      );
      
      // 为每个笔记添加扩展数据
      final List<Map<String, dynamic>> notesWithExtras = [];
      for (final note in notes) {
        final noteId = note['id'] as String;
        final extras = await _db.query(
          'note_extras',
          where: 'noteId = ?',
          whereArgs: [noteId],
          limit: 1,
        );
        
        final noteWithExtras = Map<String, dynamic>.from(note);
        if (extras.isNotEmpty) {
          noteWithExtras.addAll(extras.first);
        }
        notesWithExtras.add(noteWithExtras);
      }
      
      return notesWithExtras;
    } catch (e) {
      throw DataException('搜索笔记失败: $e');
    }
  }
  
  /// 判断是否为扩展字段
  bool _isExtraField(String key) {
    const extraFields = [
      'imagePaths',
      'audioPaths',
      'referencedNoteIds',
      'tags',
      'chordTrack',
      'lyrics',
      'beforeNoteIds',
      'afterNoteIds',
      'tableOfContents',
      'preface',
      'postscript',
    ];
    return extraFields.contains(key);
  }
}








