import 'package:flutter/material.dart';

/// 扩展方法工具类

/// DateTime扩展
extension DateTimeExtension on DateTime {
  /// 获取日期部分（去除时间）
  DateTime get dateOnly {
    return DateTime(year, month, day);
  }
  
  /// 判断是否为今天
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }
  
  /// 判断是否为昨天
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }
  
  /// 判断是否为本周
  bool get isThisWeek {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    return isAfter(weekStart.dateOnly) && isBefore(weekEnd.dateOnly.add(const Duration(days: 1)));
  }
}

/// String扩展
extension StringExtension on String {
  /// 判断是否为空或仅包含空白字符
  bool get isBlank => trim().isEmpty;
  
  /// 安全截取字符串
  String safeSubstring(int start, [int? end]) {
    if (start < 0) start = 0;
    if (start >= length) return '';
    if (end != null && end > length) end = length;
    return substring(start, end);
  }
  
  /// 移除Markdown标记
  String removeMarkdown() {
    return this
        .replaceAll(RegExp(r'#+\s*'), '') // 标题
        .replaceAll(RegExp(r'\*\*([^*]+)\*\*'), r'$1') // 加粗
        .replaceAll(RegExp(r'\*([^*]+)\*'), r'$1') // 斜体
        .replaceAll(RegExp(r'~~([^~]+)~~'), r'$1') // 删除线
        .replaceAll(RegExp(r'!\[([^\]]*)\]\([^\)]+\)'), '') // 图片
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^\)]+\)'), r'$1') // 链接
        .replaceAll(RegExp(r'`([^`]+)`'), r'$1') // 行内代码
        .replaceAll(RegExp(r'```[\s\S]*?```'), '') // 代码块
        .trim();
  }
}

/// List扩展
extension ListExtension<T> on List<T> {
  /// 安全获取元素
  T? safeGet(int index) {
    if (index < 0 || index >= length) return null;
    return this[index];
  }
}

/// BuildContext扩展
extension BuildContextExtension on BuildContext {
  /// 获取主题
  ThemeData get theme => Theme.of(this);
  
  /// 获取文本主题
  TextTheme get textTheme => Theme.of(this).textTheme;
  
  /// 获取颜色方案
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  
  /// 获取媒体查询
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  
  /// 获取屏幕尺寸
  Size get screenSize => mediaQuery.size;
  
  /// 获取屏幕宽度
  double get screenWidth => screenSize.width;
  
  /// 获取屏幕高度
  double get screenHeight => screenSize.height;
  
  /// 显示SnackBar（统一处理，2秒时长，自适应文字颜色）
  void showSnackBar(String message, {Duration? duration}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: Theme.of(this).colorScheme.onInverseSurface,
          ),
        ),
        duration: duration ?? const Duration(seconds: 2),
      ),
    );
  }
  
  /// 显示自定义对话框
  Future<T?> showCustomDialog<T>({
    required Widget child,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: this,
      barrierDismissible: barrierDismissible,
      builder: (context) => child,
    );
  }
}

