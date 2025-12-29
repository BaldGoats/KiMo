/// 字符串工具类
class StringUtils {
  /// 计算字符串的显示长度（汉字占2个字符，英文占1个）
  static int getDisplayLength(String str) {
    int length = 0;
    for (int i = 0; i < str.length; i++) {
      final char = str[i];
      // 判断是否为中文字符
      if (RegExp(r'[\u4e00-\u9fa5]').hasMatch(char)) {
        length += 2;
      } else {
        length += 1;
      }
    }
    return length;
  }
  
  /// 截取字符串到指定显示长度
  static String truncateToDisplayLength(String str, int maxLength) {
    int length = 0;
    for (int i = 0; i < str.length; i++) {
      final char = str[i];
      if (RegExp(r'[\u4e00-\u9fa5]').hasMatch(char)) {
        length += 2;
      } else {
        length += 1;
      }
      if (length > maxLength) {
        return str.substring(0, i);
      }
    }
    return str;
  }
}








