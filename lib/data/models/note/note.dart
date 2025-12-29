import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/data/models/note/moment.dart';
import 'package:kimo2/data/models/note/record.dart';
import 'package:kimo2/data/models/note/article.dart';
import 'package:kimo2/data/models/note/music_score.dart';
import 'package:kimo2/data/models/note/anniversary.dart';

/// 笔记基类
abstract class Note {
  final String id;
  final NoteType type;
  final String spaceId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPinned;
  final int colorMark; // 颜色标记（0-9）
  final bool isDeleted;
  final DateTime? deletedAt;
  
  Note({
    required this.id,
    required this.type,
    required this.spaceId,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
    this.colorMark = 0,
    this.isDeleted = false,
    this.deletedAt,
  });
  
  /// 从JSON创建笔记
  factory Note.fromJson(Map<String, dynamic> json) {
    final type = NoteType.values.firstWhere(
      (e) => e.toString().split('.').last == json['type'],
      orElse: () => NoteType.moment,
    );
    
    switch (type) {
      case NoteType.moment:
        return Moment.fromJson(json);
      case NoteType.record:
        return Record.fromJson(json);
      case NoteType.expression:
        // 判断表达子类型
        final subType = json['subType'] as String?;
        if (subType == 'article') {
          return Article.fromJson(json);
        } else if (subType == 'musicScore') {
          return MusicScore.fromJson(json);
        }
        throw UnimplementedError('Unknown expression subType: $subType');
      case NoteType.anniversary:
        return Anniversary.fromJson(json);
    }
  }
  
  /// 转换为JSON
  Map<String, dynamic> toJson();
  
  /// 获取预览内容
  String get previewContent;
  
  /// 获取标题
  String? get title;
  
  /// 复制笔记
  Note copyWith({
    String? id,
    NoteType? type,
    String? spaceId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPinned,
    int? colorMark,
    bool? isDeleted,
    DateTime? deletedAt,
  });
}

