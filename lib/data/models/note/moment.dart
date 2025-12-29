import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/data/models/note/note.dart';

/// 一刻笔记模型
class Moment extends Note {
  final String content;
  final String? sourceNoteId; // 如果是从其他笔记扩展而来
  
  Moment({
    required super.id,
    required super.spaceId,
    required this.content,
    this.sourceNoteId,
    DateTime? createdAt,
    DateTime? updatedAt,
    super.isPinned,
    super.colorMark,
    super.isDeleted,
    super.deletedAt,
  }) : super(
          type: NoteType.moment,
          createdAt: createdAt ?? DateTime.now(),
          updatedAt: updatedAt ?? DateTime.now(),
        );
  
  @override
  String get previewContent => content.isEmpty ? '无内容' : content;
  
  @override
  String? get title => null;
  
  /// 解析布尔值（支持int和bool类型）
  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value != 0;
    return null;
  }
  
  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'spaceId': spaceId,
      'content': content,
      'sourceNoteId': sourceNoteId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'colorMark': colorMark,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }
  
  factory Moment.fromJson(Map<String, dynamic> json) {
    return Moment(
      id: json['id'] as String,
      spaceId: json['spaceId'] as String,
      content: json['content'] as String? ?? '',
      sourceNoteId: json['sourceNoteId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isPinned: _parseBool(json['isPinned']) ?? false,
      colorMark: json['colorMark'] as int? ?? 0,
      isDeleted: _parseBool(json['isDeleted']) ?? false,
      deletedAt: json['deletedAt'] != null 
          ? DateTime.parse(json['deletedAt'] as String)
          : null,
    );
  }
  
  @override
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
    String? content,
    String? sourceNoteId,
  }) {
    return Moment(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      content: content ?? this.content,
      sourceNoteId: sourceNoteId ?? this.sourceNoteId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      colorMark: colorMark ?? this.colorMark,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}

