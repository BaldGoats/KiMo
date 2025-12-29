import 'package:flutter/material.dart';

/// 应用颜色定义（现代化设计）
class AppColors {
  // 主色调 - 使用更现代的紫色渐变
  static const Color primary = Color(0xFF8B5CF6); // 现代紫色
  static const Color primaryLight = Color(0xFFA78BFA);
  static const Color primaryDark = Color(0xFF7C3AED);
  
  // 背景色 - 使用更柔和的背景
  static const Color backgroundLight = Color(0xFFFAFAFA); // 极浅灰
  static const Color backgroundDark = Color(0xFF0F0F0F); // 深黑
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1A1A1A);
  
  // 文本颜色 - 更柔和的对比度
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  
  // 空间颜色标记（现代化调色板）
  static const List<Color> spaceColors = [
    Color(0xFFFF6B6B), // 珊瑚红
    Color(0xFFFFA07A), // 浅橙
    Color(0xFFFFD93D), // 明黄
    Color(0xFF6BCB77), // 清新绿
    Color(0xFF4ECDC4), // 青绿
    Color(0xFF45B7D1), // 天蓝
    Color(0xFF96CEB4), // 薄荷绿
    Color(0xFFA8E6CF), // 浅绿
    Color(0xFF8B5CF6), // 紫色
    Color(0xFFC77DFF), // 淡紫
  ];
  
  // 笔记颜色标记（与空间颜色相同）
  static const List<Color> noteColors = spaceColors;
  
  // 边框颜色 - 更柔和的边框
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderDark = Color(0xFF2A2A2A);
  
  // 语义颜色
  static const Color error = Color(0xFFFF6B6B);
  static const Color success = Color(0xFF6BCB77);
  static const Color warning = Color(0xFFFFD93D);
  static const Color info = Color(0xFF45B7D1);
  
  // 渐变
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFFC77DFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

