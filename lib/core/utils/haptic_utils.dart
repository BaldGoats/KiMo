import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/settings_provider.dart';

/// 震动反馈工具类
class HapticUtils {
  /// 轻震动（根据设置决定是否震动）
  static void lightImpact(BuildContext? context) {
    if (context != null) {
      final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
      if (settingsProvider.settings.hapticFeedbackEnabled) {
        HapticFeedback.lightImpact();
      }
    } else {
      // 如果没有context，默认震动
      HapticFeedback.lightImpact();
    }
  }
}






