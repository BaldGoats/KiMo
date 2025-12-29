import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/data/models/note/note.dart';

/// 表达笔记基类
abstract class Expression extends Note {
  Expression({
    required super.id,
    required super.spaceId,
    DateTime? createdAt,
    DateTime? updatedAt,
    super.isPinned,
    super.colorMark,
    super.isDeleted,
    super.deletedAt,
  }) : super(
          type: NoteType.expression,
          createdAt: createdAt ?? DateTime.now(),
          updatedAt: updatedAt ?? DateTime.now(),
        );
}

