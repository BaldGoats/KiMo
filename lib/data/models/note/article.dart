import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/data/models/note/expression.dart';
import 'package:kimo2/data/models/note/note.dart';

/// 文章笔记模型
class Article extends Expression {
  final String? title;
  final String content; // 富文本内容（Markdown格式）
  final List<String> tags; // 创作标签
  final String? author; // 作者（默认当前用户）
  final String? price; // 定价（可选）
  final String? preface; // 序言
  final String? postscript; // 后记
  final List<Map<String, String>>? tableOfContents; // 目录 [{title: "标题", anchor: "锚点"}]
  final List<String> imagePaths; // 图片路径列表
  final List<String> referencedNoteIds; // 引用的笔记ID列表
  
  Article({
    required super.id,
    required super.spaceId,
    this.title,
    required this.content,
    this.tags = const [],
    this.author,
    this.price,
    this.preface,
    this.postscript,
    this.tableOfContents,
    this.imagePaths = const [],
    this.referencedNoteIds = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
    super.isPinned,
    super.colorMark,
    super.isDeleted,
    super.deletedAt,
  }) : super(
          createdAt: createdAt ?? DateTime.now(),
          updatedAt: updatedAt ?? DateTime.now(),
        );
  
  @override
  String get previewContent {
    if (title != null && title!.isNotEmpty) {
      return title!;
    }
    // 提取纯文本内容
    final plainText = content
        .replaceAll(RegExp(r'#+\s*'), '')
        .replaceAll(RegExp(r'\*\*([^*]+)\*\*'), r'$1')
        .replaceAll(RegExp(r'\*([^*]+)\*'), r'$1')
        .trim();
    return plainText.isEmpty ? '无内容' : plainText;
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
      'subType': 'article',
      'spaceId': spaceId,
      'title': title,
      'content': content,
      'tags': tags,
      'author': author,
      'price': price,
      'preface': preface,
      'postscript': postscript,
      'tableOfContents': tableOfContents,
      'imagePaths': imagePaths,
      'referencedNoteIds': referencedNoteIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'colorMark': colorMark,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }
  
  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as String,
      spaceId: json['spaceId'] as String,
      title: json['title'] as String?,
      content: json['content'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      author: json['author'] as String?,
      price: json['price'] as String?,
      preface: json['preface'] as String?,
      postscript: json['postscript'] as String?,
      tableOfContents: json['tableOfContents'] != null
          ? (json['tableOfContents'] as List<dynamic>)
              .map((e) => Map<String, String>.from(e as Map))
              .toList()
          : null,
      imagePaths: (json['imagePaths'] as List<dynamic>?)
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
    List<String>? tags,
    String? author,
    String? price,
    String? preface,
    String? postscript,
    List<Map<String, String>>? tableOfContents,
    List<String>? imagePaths,
    List<String>? referencedNoteIds,
  }) {
    return Article(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      author: author ?? this.author,
      price: price ?? this.price,
      preface: preface ?? this.preface,
      postscript: postscript ?? this.postscript,
      tableOfContents: tableOfContents ?? this.tableOfContents,
      imagePaths: imagePaths ?? this.imagePaths,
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

