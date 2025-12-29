import 'package:kimo2/core/errors/exceptions.dart';
import 'package:kimo2/data/datasources/local/note_local_ds.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/data/models/note/record.dart';
import 'package:kimo2/data/datasources/local/local_database.dart';
import 'package:kimo2/core/utils/image_storage_utils.dart';
import 'dart:convert';

/// 笔记仓库
class NoteRepository {
  NoteLocalDataSource? _localDataSource;
  
  /// 懒加载初始化数据源
  Future<NoteLocalDataSource> get _dataSource async {
    if (_localDataSource == null) {
      final db = await LocalDatabase.database;
      _localDataSource = NoteLocalDataSource(db);
    }
    return _localDataSource!;
  }
  
  /// 获取所有笔记
  Future<List<Note>> getNotes({
    String? spaceId,
    bool includeDeleted = false,
  }) async {
    try {
      final dataSource = await _dataSource;
      final notesData = await dataSource.getNotes(
        spaceId: spaceId,
        includeDeleted: includeDeleted,
      );
      
      return notesData.map((data) => _parseNote(data)).toList();
    } catch (e) {
      throw DataException('获取笔记失败: $e');
    }
  }
  
  /// 根据ID获取笔记
  Future<Note?> getNoteById(String id) async {
    try {
      final dataSource = await _dataSource;
      final noteData = await dataSource.getNoteById(id);
      if (noteData == null) return null;
      return _parseNote(noteData);
    } catch (e) {
      throw DataException('获取笔记失败: $e');
    }
  }
  
  /// 保存笔记
  /// 
  /// 图片存储处理：
  /// 1. 在保存笔记前，将临时路径的图片复制到应用目录
  /// 2. 数据库的 note_extras 表中 imagePaths 字段存储相对路径列表（JSON格式）
  /// 3. 图片文件存储在应用数据目录/images/{noteId}/ 下
  Future<void> saveNote(Note note) async {
    try {
      final dataSource = await _dataSource;
      
      // 处理图片路径（如果是Record类型且有图片）
      Note noteToSave = note;
      if (note is Record && note.imagePaths.isNotEmpty) {
        // 获取已存在的图片路径（如果是更新操作）
        List<String> existingPaths = [];
        if (note.id.isNotEmpty) {
          final existingNote = await getNoteById(note.id);
          if (existingNote != null && existingNote is Record) {
            existingPaths = existingNote.imagePaths;
          }
        }
        
        // 处理图片路径：将临时路径转换为存储路径
        final processedPaths = await ImageStorageUtils.processImagePaths(
          note.imagePaths,
          note.id,
          existingPaths: existingPaths,
        );
        
        // 更新笔记的图片路径
        noteToSave = (note as Record).copyWith(imagePaths: processedPaths);
      }
      
      await dataSource.saveNote(noteToSave);
    } catch (e) {
      throw DataException('保存笔记失败: $e');
    }
  }
  
  /// 删除笔记
  /// 
  /// TODO: 图片文件清理
  /// 1. 软删除时，图片文件保留（以便恢复）
  /// 2. 永久删除时，需要删除对应的图片文件
  Future<void> deleteNote(String id) async {
    try {
      final dataSource = await _dataSource;
      await dataSource.deleteNote(id);
    } catch (e) {
      throw DataException('删除笔记失败: $e');
    }
  }
  
  /// 永久删除笔记
  /// 
  /// 图片文件清理：
  /// 1. 获取笔记的 imagePaths
  /// 2. 删除应用目录中对应的所有图片文件
  /// 3. 删除图片目录
  Future<void> permanentlyDeleteNote(String id) async {
    try {
      final dataSource = await _dataSource;
      
      // 获取笔记信息，提取 imagePaths
      final note = await getNoteById(id);
      if (note != null && note is Record && note.imagePaths.isNotEmpty) {
        // 删除图片文件
        await ImageStorageUtils.deleteImages(note.imagePaths);
      }
      
      // 删除图片目录（如果存在）
      await ImageStorageUtils.deleteNoteImages(id);
      
      // 删除数据库记录
      await dataSource.permanentlyDeleteNote(id);
    } catch (e) {
      throw DataException('永久删除笔记失败: $e');
    }
  }
  
  /// 搜索笔记
  Future<List<Note>> searchNotes(String query) async {
    try {
      final dataSource = await _dataSource;
      final notesData = await dataSource.searchNotes(query);
      return notesData.map((data) => _parseNote(data)).toList();
    } catch (e) {
      throw DataException('搜索笔记失败: $e');
    }
  }
  
  /// 解析笔记数据
  Note _parseNote(Map<String, dynamic> data) {
    // 解析扩展数据中的JSON字符串
    final parsedData = Map<String, dynamic>.from(data);
    
    // 将数据库中的整数布尔值转换为布尔类型
    // SQLite存储布尔值为INTEGER（0或1），需要转换为bool
    final boolFields = [
      'isPinned',
      'isDeleted',
      'isRepeating',
      'reminderEnabled',
    ];
    
    for (var field in boolFields) {
      if (parsedData[field] != null) {
        if (parsedData[field] is int) {
          // 将整数（0或1）转换为布尔值
          parsedData[field] = (parsedData[field] as int) != 0;
        } else if (parsedData[field] is bool) {
          // 已经是布尔值，保持不变
          // parsedData[field] = parsedData[field];
        }
        // 如果是null，保持null
      }
    }
    
    // 解析列表字段
    final listFields = [
      'imagePaths',
      'audioPaths',
      'referencedNoteIds',
      'tags',
      'chordTrack',
      'lyrics',
      'beforeNoteIds',
      'afterNoteIds',
    ];
    
    for (var field in listFields) {
      if (parsedData[field] != null && parsedData[field] is String) {
        try {
          parsedData[field] = jsonDecode(parsedData[field] as String);
        } catch (e) {
          parsedData[field] = [];
        }
      }
    }
    
    // 解析tableOfContents
    if (parsedData['tableOfContents'] != null &&
        parsedData['tableOfContents'] is String) {
      try {
        parsedData['tableOfContents'] =
            jsonDecode(parsedData['tableOfContents'] as String);
      } catch (e) {
        parsedData['tableOfContents'] = null;
      }
    }
    
    return Note.fromJson(parsedData);
  }
}

