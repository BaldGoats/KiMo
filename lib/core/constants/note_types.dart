/// 笔记类型常量
enum NoteType {
  moment,      // 一刻
  record,      // 记录
  expression,  // 表达
  anniversary, // 纪念日
}

/// 表达子类型
enum ExpressionType {
  article,     // 文章
  musicScore,  // 简谱
}

/// 笔记类型扩展方法
extension NoteTypeExtension on NoteType {
  /// 获取类型显示名称
  String get displayName {
    switch (this) {
      case NoteType.moment:
        return '一刻';
      case NoteType.record:
        return '记录';
      case NoteType.expression:
        return '表达';
      case NoteType.anniversary:
        return '纪念日';
    }
  }
  
  /// 获取类型图标名称
  String get iconName {
    switch (this) {
      case NoteType.moment:
        return 'moment';
      case NoteType.record:
        return 'record';
      case NoteType.expression:
        return 'expression';
      case NoteType.anniversary:
        return 'anniversary';
    }
  }
}

/// 表达类型扩展方法
extension ExpressionTypeExtension on ExpressionType {
  /// 获取类型显示名称
  String get displayName {
    switch (this) {
      case ExpressionType.article:
        return '文章';
      case ExpressionType.musicScore:
        return '简谱';
    }
  }
}








