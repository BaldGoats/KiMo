import 'package:flutter/material.dart';
import 'package:kimo2/presentation/widgets/editor/toolbar_menus.dart';

/// 富文本编辑工具栏（固定在键盘上方）
class RichTextToolbar extends StatelessWidget {
  final VoidCallback? onFontTap;
  final VoidCallback? onStyleTap;
  final VoidCallback? onAlignTap;
  final VoidCallback? onListTap;
  final VoidCallback? onInsertTap;
  final VoidCallback? onMoreTap;
  
  const RichTextToolbar({
    super.key,
    this.onFontTap,
    this.onStyleTap,
    this.onAlignTap,
    this.onListTap,
    this.onInsertTap,
    this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // 字体
          _ToolbarButton(
            icon: Icons.text_fields_rounded,
            onTap: onFontTap ?? () {
              ToolbarMenus.showFontMenu(context, (font) {
                // TODO: 应用字体
              });
            },
          ),
          // 样式
          _ToolbarButton(
            icon: Icons.format_bold_rounded,
            onTap: onStyleTap ?? () {
              ToolbarMenus.showStyleMenu(context, (style) {
                // TODO: 应用样式
              });
            },
          ),
          // 对齐
          _ToolbarButton(
            icon: Icons.format_align_left_rounded,
            onTap: onAlignTap ?? () {
              ToolbarMenus.showAlignMenu(context, (align) {
                // TODO: 应用对齐
              });
            },
          ),
          // 列表
          _ToolbarButton(
            icon: Icons.list_rounded,
            onTap: onListTap ?? () {
              ToolbarMenus.showListMenu(context, (listType) {
                // TODO: 应用列表类型
              });
            },
          ),
          // 插入
          _ToolbarButton(
            icon: Icons.add_circle_outline_rounded,
            onTap: onInsertTap ?? () {
              // TODO: 显示插入选项（图片/引用/录音/分割线）
            },
          ),
          // 更多
          _ToolbarButton(
            icon: Icons.more_horiz_rounded,
            onTap: onMoreTap ?? () {
              ToolbarMenus.showMoreMenu(context);
            },
          ),
        ],
      ),
    );
  }
}

/// 工具栏按钮
class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  
  const _ToolbarButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 22,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

