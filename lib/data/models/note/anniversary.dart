import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/data/models/note/note.dart';

/// 纪念日笔记模型
class Anniversary extends Note {
  final String name; // 纪念日名称
  final DateTime date; // 纪念日日期
  final bool isRepeating; // 是否年重复
  final List<String> beforeNoteIds; // 纪念日前的笔记ID列表
  final List<String> afterNoteIds; // 纪念日后的笔记ID列表
  final int? reminderDays; // 提前提醒天数（1、3、7、30）
  final bool reminderEnabled; // 是否启用提醒
  
  Anniversary({
    required super.id,
    required super.spaceId,
    required this.name,
    required this.date,
    this.isRepeating = false,
    this.beforeNoteIds = const [],
    this.afterNoteIds = const [],
    this.reminderDays,
    this.reminderEnabled = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    super.isPinned,
    super.colorMark,
    super.isDeleted,
    super.deletedAt,
  }) : super(
          type: NoteType.anniversary,
          createdAt: createdAt ?? DateTime.now(),
          updatedAt: updatedAt ?? DateTime.now(),
        );
  
  @override
  String get previewContent => name;
  
  @override
  String? get title => name;
  
  /// 解析布尔值（支持int和bool类型）
  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value != 0;
    return null;
  }
  
  /// 计算距离纪念日的天数
  int getDaysUntil() {
    final now = DateTime.now();
    final thisYear = DateTime(now.year, date.month, date.day);
    final nextYear = DateTime(now.year + 1, date.month, date.day);
    
    if (isRepeating) {
      // 年重复：计算今年或明年的日期
      if (thisYear.isAfter(now) || thisYear.isAtSameMomentAs(now)) {
        return thisYear.difference(now).inDays;
      } else {
        return nextYear.difference(now).inDays;
      }
    } else {
      // 不重复：计算距离原始日期的天数
      return date.difference(now).inDays;
    }
  }
  
  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'spaceId': spaceId,
      'name': name,
      'date': date.toIso8601String(),
      'isRepeating': isRepeating,
      'beforeNoteIds': beforeNoteIds,
      'afterNoteIds': afterNoteIds,
      'reminderDays': reminderDays,
      'reminderEnabled': reminderEnabled,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'colorMark': colorMark,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }
  
  factory Anniversary.fromJson(Map<String, dynamic> json) {
    return Anniversary(
      id: json['id'] as String,
      spaceId: json['spaceId'] as String,
      name: json['name'] as String,
      date: DateTime.parse(json['date'] as String),
      isRepeating: _parseBool(json['isRepeating']) ?? false,
      beforeNoteIds: (json['beforeNoteIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      afterNoteIds: (json['afterNoteIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      reminderDays: json['reminderDays'] as int?,
      reminderEnabled: _parseBool(json['reminderEnabled']) ?? false,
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
    String? name,
    DateTime? date,
    bool? isRepeating,
    List<String>? beforeNoteIds,
    List<String>? afterNoteIds,
    int? reminderDays,
    bool? reminderEnabled,
  }) {
    return Anniversary(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      name: name ?? this.name,
      date: date ?? this.date,
      isRepeating: isRepeating ?? this.isRepeating,
      beforeNoteIds: beforeNoteIds ?? this.beforeNoteIds,
      afterNoteIds: afterNoteIds ?? this.afterNoteIds,
      reminderDays: reminderDays ?? this.reminderDays,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      colorMark: colorMark ?? this.colorMark,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}

