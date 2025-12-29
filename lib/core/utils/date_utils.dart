import 'package:intl/intl.dart';

/// 日期工具类
class DateUtils {
  /// 格式化日期为显示文本
  /// 今天：显示"今天"
  /// 昨天：显示"昨天"
  /// 7天内：显示"月-日-周X"
  /// 今年内：显示"月-日"（如10-20）
  /// 更早：显示"年-月-日"（如2023-10-20）
  static String formatDateForDisplay(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    final difference = today.difference(dateOnly).inDays;
    
    if (difference == 0) {
      return '今天';
    } else if (difference == 1) {
      return '昨天';
    } else if (difference <= 7) {
      // 7天内：显示"月-日-周X"
      final weekday = _getWeekdayName(date.weekday);
      return '${date.month}-${date.day}-$weekday';
    } else if (date.year == now.year) {
      // 今年内：显示"月-日"
      return '${date.month}-${date.day}';
    } else {
      // 更早：显示"年-月-日"
      return '${date.year}-${date.month}-${date.day}';
    }
  }
  
  /// 获取星期名称
  static String _getWeekdayName(int weekday) {
    const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return weekdays[weekday - 1];
  }
  
  /// 格式化时间为 HH:MM
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }
  
  /// 格式化日期时间为完整格式
  static String formatDateTime(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(date);
  }
  
  /// 判断是否为同一天
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}








