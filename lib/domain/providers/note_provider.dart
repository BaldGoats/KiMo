import 'package:flutter/foundation.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/data/models/note/moment.dart';
import 'package:kimo2/data/models/note/record.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/data/repositories/note_repository.dart';

/// 笔记状态管理Provider（使用数据库）
class NoteProvider with ChangeNotifier {
  final NoteRepository _repository = NoteRepository();
  List<Note> _notes = [];
  Note? _currentNote;
  String? _currentSpaceId;
  bool _isLoading = false;
  String? _error;
  
  List<Note> get notes => _notes;
  Note? get currentNote => _currentNote;
  String? get currentSpaceId => _currentSpaceId;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  /// 设置当前空间
  void setCurrentSpace(String? spaceId) {
    _currentSpaceId = spaceId;
    notifyListeners();
  }
  
  /// 移动笔记到指定空间
  Future<void> moveNoteToSpace(String noteId, String? targetSpaceId) async {
    try {
      final note = await getNoteById(noteId);
      if (note != null) {
        final updatedNote = note.copyWith(spaceId: targetSpaceId ?? 'default');
        await updateNote(updatedNote);
        if (_currentSpaceId != targetSpaceId) {
          _notes.removeWhere((n) => n.id == noteId);
        }
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
  
  /// 加载笔记列表
  Future<void> loadNotes({String? spaceId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _notes = await _repository.getNotes(
        spaceId: spaceId,
        includeDeleted: false,
      );
      _currentSpaceId = spaceId;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// 设置当前笔记
  void setCurrentNote(Note? note) {
    _currentNote = note;
    notifyListeners();
  }
  
  /// 根据ID获取笔记
  Future<Note?> getNoteById(String id) async {
    try {
      try {
        return _notes.firstWhere((n) => n.id == id);
      } catch (e) {
        return await _repository.getNoteById(id);
      }
    } catch (e) {
      return null;
    }
  }
  
  /// 添加笔记
  Future<void> addNote(Note note) async {
    try {
      await _repository.saveNote(note);
      _notes.insert(0, note);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
  
  /// 更新笔记
  Future<void> updateNote(Note note) async {
    try {
      await _repository.saveNote(note);
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        final oldNote = _notes[index];
        if (oldNote.spaceId != note.spaceId && _currentSpaceId != null) {
          if (_currentSpaceId != note.spaceId) {
            _notes.removeAt(index);
          } else {
            _notes[index] = note;
          }
        } else {
          _notes[index] = note;
        }
      } else {
        if (_currentSpaceId == null || note.spaceId == _currentSpaceId) {
          _notes.insert(0, note);
        }
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
  
  /// 删除笔记（软删除）
  Future<void> deleteNote(String noteId) async {
    try {
      await _repository.deleteNote(noteId);
      _notes.removeWhere((n) => n.id == noteId);
      if (_currentNote?.id == noteId) {
        _currentNote = null;
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
  
  /// 搜索笔记
  Future<List<Note>> searchNotes(String query) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final results = await _repository.searchNotes(query);
      _isLoading = false;
      notifyListeners();
      return results;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return [];
    }
  }
}
