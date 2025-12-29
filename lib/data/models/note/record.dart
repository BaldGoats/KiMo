import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/data/models/note/note.dart';

/// 记录笔记模型
class Record extends Note {
  final String? title;
  final String content; // 富文本内容（Markdown格式）
  final List<String> imagePaths; // 图片路径列表
  final List<String> audioPaths; // 音频路径列表
  final List<String> referencedNoteIds; // 引用的笔记ID列表
  
  Record({
    required super.id,
    required super.spaceId,
    this.title,
    required this.content,
    this.imagePaths = const [],
    this.audioPaths = const [],
    this.referencedNoteIds = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
    super.isPinned,
    super.colorMark,
    super.isDeleted,
    super.deletedAt,
  }) : super(
          type: NoteType.record,
          createdAt: createdAt ?? DateTime.now(),
          updatedAt: updatedAt ?? DateTime.now(),
        );
  
  @override
  String get previewContent {
    if (title != null && title!.isNotEmpty) {
      return title!;
    }
    // 如果没有title，使用content的第一行作为标题
    final lines = content.split('\n');
    if (lines.isNotEmpty) {
      final firstLine = lines[0]
          .replaceAll(RegExp(r'#+\s*'), '') // 去除Markdown标题标记
          .replaceAll(RegExp(r'\*\*([^*]+)\*\*'), r'$1') // 加粗
          .replaceAll(RegExp(r'\*([^*]+)\*'), r'$1') // 斜体
          .replaceAll(RegExp(r'!\[([^\]]*)\]\([^\)]+\)'), '') // 图片
          .replaceAll(RegExp(r'\[([^\]]+)\]\([^\)]+\)'), r'$1') // 链接
          .trim();
      return firstLine.isEmpty ? '无内容' : firstLine;
    }
    return '无内容';
  }
  
  /// 获取预览内容（去除标题后的内容）
  String get previewText {
    if (title != null && title!.isNotEmpty) {
      // 如果有title，返回content的纯文本
      return _extractPlainText(content);
    }
    // 如果没有title，返回除第一行外的内容
    final lines = content.split('\n');
    if (lines.length > 1) {
      return _extractPlainText(lines.sublist(1).join('\n'));
    }
    return '';
  }
  
  /// 提取纯文本（去除Markdown标记）
  String _extractPlainText(String text) {
    return text
        .replaceAll(RegExp(r'#+\s*'), '') // 标题
        .replaceAll(RegExp(r'\*\*([^*]+)\*\*'), r'$1') // 加粗
        .replaceAll(RegExp(r'\*([^*]+)\*'), r'$1') // 斜体
        .replaceAll(RegExp(r'!\[([^\]]*)\]\([^\)]+\)'), '') // 图片
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^\)]+\)'), r'$1') // 链接
        .replaceAll(RegExp(r'\[REF:([^\]]+)\]'), '') // 引用
        .trim();
  }
  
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
      'title': title,
      'content': content,
      'imagePaths': imagePaths,
      'audioPaths': audioPaths,
      'referencedNoteIds': referencedNoteIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'colorMark': colorMark,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }
  
  factory Record.fromJson(Map<String, dynamic> json) {
    return Record(
      id: json['id'] as String,
      spaceId: json['spaceId'] as String,
      title: json['title'] as String?,
      content: json['content'] as String? ?? '',
      imagePaths: (json['imagePaths'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      audioPaths: (json['audioPaths'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      referencedNoteIds: (json['referencedNoteIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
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
    String? title,
    String? content,
    List<String>? imagePaths,
    List<String>? audioPaths,
    List<String>? referencedNoteIds,
  }) {
    return Record(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      title: title ?? this.title,
      content: content ?? this.content,
      imagePaths: imagePaths ?? this.imagePaths,
      audioPaths: audioPaths ?? this.audioPaths,
      referencedNoteIds: referencedNoteIds ?? this.referencedNoteIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      colorMark: colorMark ?? this.colorMark,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}

