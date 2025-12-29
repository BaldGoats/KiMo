import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/data/models/note/expression.dart';
import 'package:kimo2/data/models/note/note.dart';

/// 简谱笔记模型
class MusicScore extends Expression {
  final String? title;
  final String scoreData; // 简谱数据（JSON格式或自定义格式）
  final int timeSignature; // 节拍，如 4/4 = 44, 3/4 = 34
  final String? keySignature; // 调性，如 'C', 'G', 'D'
  final List<String>? chordTrack; // 和弦轨道数据
  final List<String>? lyrics; // 歌词行
  final String? instrument; // 乐器选择
  final int? bpm; // 速度（BPM）
  final List<String> imagePaths; // 简谱图片路径（可选）
  
  MusicScore({
    required super.id,
    required super.spaceId,
    this.title,
    required this.scoreData,
    this.timeSignature = 44,
    this.keySignature,
    this.chordTrack,
    this.lyrics,
    this.instrument,
    this.bpm,
    this.imagePaths = const [],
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
    return '简谱';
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
      'subType': 'musicScore',
      'spaceId': spaceId,
      'title': title,
      'scoreData': scoreData,
      'timeSignature': timeSignature,
      'keySignature': keySignature,
      'chordTrack': chordTrack,
      'lyrics': lyrics,
      'instrument': instrument,
      'bpm': bpm,
      'imagePaths': imagePaths,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'colorMark': colorMark,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }
  
  factory MusicScore.fromJson(Map<String, dynamic> json) {
    return MusicScore(
      id: json['id'] as String,
      spaceId: json['spaceId'] as String,
      title: json['title'] as String?,
      scoreData: json['scoreData'] as String? ?? '',
      timeSignature: json['timeSignature'] as int? ?? 44,
      keySignature: json['keySignature'] as String?,
      chordTrack: (json['chordTrack'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      lyrics: (json['lyrics'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      instrument: json['instrument'] as String?,
      bpm: json['bpm'] as int?,
      imagePaths: (json['imagePaths'] as List<dynamic>?)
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
    String? scoreData,
    int? timeSignature,
    String? keySignature,
    List<String>? chordTrack,
    List<String>? lyrics,
    String? instrument,
    int? bpm,
    List<String>? imagePaths,
  }) {
    return MusicScore(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      title: title ?? this.title,
      scoreData: scoreData ?? this.scoreData,
      timeSignature: timeSignature ?? this.timeSignature,
      keySignature: keySignature ?? this.keySignature,
      chordTrack: chordTrack ?? this.chordTrack,
      lyrics: lyrics ?? this.lyrics,
      instrument: instrument ?? this.instrument,
      bpm: bpm ?? this.bpm,
      imagePaths: imagePaths ?? this.imagePaths,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      colorMark: colorMark ?? this.colorMark,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}

