import 'package:flutter/material.dart';

/// 工具栏菜单组件集合
class ToolbarMenus {
  /// 显示字体选择菜单
  static void showFontMenu(BuildContext context, Function(String) onSelected) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '选择字体',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _MenuOption(
              icon: Icons.text_fields_rounded,
              label: '默认',
              onTap: () {
                Navigator.pop(context);
                onSelected('默认');
              },
            ),
            _MenuOption(
              icon: Icons.code_rounded,
              label: '等宽',
              onTap: () {
                Navigator.pop(context);
                onSelected('等宽');
              },
            ),
            _MenuOption(
              icon: Icons.edit_rounded,
              label: '手写',
              onTap: () {
                Navigator.pop(context);
                onSelected('手写');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 显示样式选择菜单
  static void showStyleMenu(BuildContext context, Function(String) onSelected) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '文本样式',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _MenuOption(
              icon: Icons.format_bold_rounded,
              label: '加粗',
              onTap: () {
                Navigator.pop(context);
                onSelected('加粗');
              },
            ),
            _MenuOption(
              icon: Icons.format_italic_rounded,
              label: '斜体',
              onTap: () {
                Navigator.pop(context);
                onSelected('斜体');
              },
            ),
            _MenuOption(
              icon: Icons.format_underlined_rounded,
              label: '下划线',
              onTap: () {
                Navigator.pop(context);
                onSelected('下划线');
              },
            ),
            _MenuOption(
              icon: Icons.strikethrough_s_rounded,
              label: '删除线',
              onTap: () {
                Navigator.pop(context);
                onSelected('删除线');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 显示对齐选择菜单
  static void showAlignMenu(BuildContext context, Function(String) onSelected) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '文本对齐',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _MenuOption(
              icon: Icons.format_align_left_rounded,
              label: '左对齐',
              onTap: () {
                Navigator.pop(context);
                onSelected('左对齐');
              },
            ),
            _MenuOption(
              icon: Icons.format_align_center_rounded,
              label: '居中',
              onTap: () {
                Navigator.pop(context);
                onSelected('居中');
              },
            ),
            _MenuOption(
              icon: Icons.format_align_right_rounded,
              label: '右对齐',
              onTap: () {
                Navigator.pop(context);
                onSelected('右对齐');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 显示列表选择菜单
  static void showListMenu(BuildContext context, Function(String) onSelected) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '列表类型',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _MenuOption(
              icon: Icons.list_rounded,
              label: '无序列表',
              onTap: () {
                Navigator.pop(context);
                onSelected('无序列表');
              },
            ),
            _MenuOption(
              icon: Icons.format_list_numbered_rounded,
              label: '有序列表',
              onTap: () {
                Navigator.pop(context);
                onSelected('有序列表');
              },
            ),
            _MenuOption(
              icon: Icons.check_box_outline_blank_rounded,
              label: '待办列表',
              onTap: () {
                Navigator.pop(context);
                onSelected('待办列表');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 显示更多菜单
  static void showMoreMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '更多选项',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.text_fields_rounded),
              title: const Text('只显示文本模式'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现只显示文本模式
              },
            ),
            ListTile(
              leading: const Icon(Icons.image_rounded),
              title: const Text('只显示图片模式'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现只显示图片模式
              },
            ),
            ListTile(
              leading: const Icon(Icons.analytics_rounded),
              title: const Text('字数统计'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 显示字数统计
              },
            ),
            ListTile(
              leading: const Icon(Icons.download_rounded),
              title: const Text('导出'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现导出功能
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: const Text('分享'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现分享功能
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 菜单选项
class _MenuOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: onTap,
    );
  }
}








