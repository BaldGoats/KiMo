import 'package:flutter/material.dart';
import 'package:kimo2/core/theme/colors.dart';
import 'package:kimo2/core/theme/text_styles.dart';

/// 应用主题配置（现代化设计）
class AppTheme {
  /// 从颜色代码获取颜色
  static Color _getColorFromCode(String colorCode) {
    return Color(int.parse('FF$colorCode', radix: 16));
  }

  /// 获取浅色主题
  static ThemeData getLightTheme({String? atmosphere}) {
    final atmosphereColor = atmosphere != null 
        ? _getColorFromCode(atmosphere) 
        : AppColors.primary;
    
    // 基于固定的颜色方案，只修改主题色相关属性，不影响背景色
    final baseColorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary, // 使用固定的种子颜色
      brightness: Brightness.light,
    );
    
    // 计算 primaryContainer（基于氛围色的浅色版本）
    final primaryContainer = atmosphereColor.withOpacity(0.1);
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: baseColorScheme.copyWith(
        // 只修改主题色相关属性
        primary: atmosphereColor,
        onPrimary: Colors.white,
        primaryContainer: primaryContainer,
        onPrimaryContainer: atmosphereColor,
        secondary: atmosphereColor.withOpacity(0.8),
        onSecondary: Colors.white,
        // 保持所有背景和表面颜色固定，不受氛围色影响
        surface: AppColors.surfaceLight,
        onSurface: AppColors.textPrimary,
        background: AppColors.backgroundLight,
        onBackground: AppColors.textPrimary,
        surfaceContainerHighest: AppColors.surfaceLight,
        surfaceContainerHigh: AppColors.surfaceLight,
        surfaceContainer: AppColors.surfaceLight,
        surfaceContainerLow: AppColors.surfaceLight,
        surfaceContainerLowest: AppColors.backgroundLight,
        surfaceVariant: AppColors.surfaceLight,
        onSurfaceVariant: AppColors.textSecondary,
        outline: AppColors.borderLight,
        outlineVariant: AppColors.borderLight,
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: AppColors.surfaceDark,
        onInverseSurface: Colors.white, // 深色背景上使用白色文字
        inversePrimary: atmosphereColor,
      ),
      textTheme: AppTextStyles.textTheme,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: AppColors.surfaceLight,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
  
  /// 获取深色主题
  static ThemeData getDarkTheme({String? atmosphere}) {
    final atmosphereColor = atmosphere != null 
        ? _getColorFromCode(atmosphere) 
        : AppColors.primary;
    
    // 基于固定的颜色方案，只修改主题色相关属性，不影响背景色
    final baseColorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary, // 使用固定的种子颜色
      brightness: Brightness.dark,
    );
    
    // 计算 primaryContainer（基于氛围色的深色版本）
    final primaryContainer = atmosphereColor.withOpacity(0.2);
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: baseColorScheme.copyWith(
        // 只修改主题色相关属性
        primary: atmosphereColor,
        onPrimary: Colors.white,
        primaryContainer: primaryContainer,
        onPrimaryContainer: atmosphereColor,
        secondary: atmosphereColor.withOpacity(0.8),
        onSecondary: Colors.white,
        // 保持所有背景和表面颜色固定，不受氛围色影响
        surface: AppColors.surfaceDark,
        onSurface: Colors.white,
        background: AppColors.backgroundDark,
        onBackground: Colors.white,
        surfaceContainerHighest: AppColors.surfaceDark,
        surfaceContainerHigh: AppColors.surfaceDark,
        surfaceContainer: AppColors.surfaceDark,
        surfaceContainerLow: AppColors.surfaceDark,
        surfaceContainerLowest: AppColors.backgroundDark,
        surfaceVariant: AppColors.surfaceDark,
        onSurfaceVariant: AppColors.textSecondary,
        outline: AppColors.borderDark,
        outlineVariant: AppColors.borderDark,
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: AppColors.surfaceLight,
        onInverseSurface: AppColors.textPrimary,
        inversePrimary: atmosphereColor,
      ),
      textTheme: AppTextStyles.textTheme,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: AppColors.surfaceDark,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
  
  /// 浅色主题（兼容旧代码）
  static ThemeData get lightTheme => getLightTheme();
  
  /// 深色主题（兼容旧代码）
  static ThemeData get darkTheme => getDarkTheme();

  /// 根据主题模式名称和氛围颜色获取主题
  static ThemeData getThemeByMode(String mode, {String? atmosphere}) {
    switch (mode) {
      case '浅色':
        return getLightTheme(atmosphere: atmosphere);
      case '深色':
        return getDarkTheme(atmosphere: atmosphere);
      case '自动':
      default:
        return getLightTheme(atmosphere: atmosphere); // 默认浅色，实际应该根据系统设置
    }
  }
  
  /// 根据主题模式名称获取主题模式
  static ThemeMode getThemeMode(String mode) {
    switch (mode) {
      case '浅色':
        return ThemeMode.light;
      case '深色':
        return ThemeMode.dark;
      case '自动':
      default:
        return ThemeMode.system;
    }
  }
}

