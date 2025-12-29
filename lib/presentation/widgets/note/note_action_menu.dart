import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/domain/providers/space_provider.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/core/constants/app_constants.dart';
import 'package:kimo2/core/theme/colors.dart';
import 'package:kimo2/presentation/widgets/note/note_expand_menu.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 笔记操作菜单（长按时在触摸附近弹出）
class NoteActionMenu {
  static void show(
    BuildContext context, {
    required Note note,
    Offset? position, // 触摸位置
    bool Function(String noteId)? isExpanded, // 检查是否展开的回调
    void Function(String noteId)? toggleExpand, // 切换展开/折叠的回调
  }) {
    final RenderBox? overlay = Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;
    
    // 如果没有提供位置，使用屏幕中心
    final screenSize = MediaQuery.of(context).size;
    final tapPosition = position ?? Offset(screenSize.width / 2, screenSize.height / 2);
    
    // 计算弹窗位置（在触摸点附近，但确保不超出屏幕）
    final menuWidth = 200.0;
    final menuHeight = _calculateMenuHeight(note, hasExpandOption: isExpanded != null && toggleExpand != null);
    final padding = 16.0;
    
    double left = tapPosition.dx - menuWidth / 2;
    double top = tapPosition.dy - menuHeight / 2;
    
    // 确保不超出屏幕边界
    if (left < padding) left = padding;
    if (left + menuWidth > screenSize.width - padding) {
      left = screenSize.width - menuWidth - padding;
    }
    if (top < padding) top = padding;
    if (top + menuHeight > screenSize.height - padding) {
      top = screenSize.height - menuHeight - padding;
    }
    
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => Stack(
        children: [
          // 半透明背景
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                color: Colors.black.withOpacity(0.3),
              ),
            ),
          ),
          // 菜单内容
          Positioned(
            left: left,
            top: top,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: menuWidth,
                constraints: BoxConstraints(
                  maxHeight: screenSize.height - top - padding,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 折叠/展开（一刻类型也显示）
                      if (isExpanded != null && toggleExpand != null)
                        _MenuButton(
                          icon: isExpanded(note.id) 
                              ? Icons.unfold_less_rounded 
                              : Icons.unfold_more_rounded,
                          label: isExpanded(note.id) ? '折叠' : '展开',
                          onTap: () {
                            Navigator.pop(context);
                            toggleExpand(note.id);
                          },
                        ),
                      // 置顶/取消置顶
                      _MenuButton(
                        icon: note.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                        label: note.isPinned ? '取消置顶' : '置顶',
                        color: Theme.of(context).colorScheme.primary,
                        onTap: () {
                          Navigator.pop(context);
                          _togglePin(context, note);
                        },
                      ),
                      // 标签颜色
                      _MenuButton(
                        icon: Icons.palette_rounded,
                        label: '标签颜色',
                        onTap: () {
                          Navigator.pop(context);
                          _showColorPicker(context, note);
                        },
                      ),
                      // 扩展为（仅一刻类型显示）
                      if (note.type == NoteType.moment)
                        _MenuButton(
                          icon: Icons.expand_more_rounded,
                          label: '扩展为',
                          onTap: () {
                            Navigator.pop(context);
                            NoteExpandMenu.show(
                              context,
                              sourceNoteId: note.id,
                              sourceContent: note.previewContent,
                            );
                          },
                        ),
                      // 移动
                      _MenuButton(
                        icon: Icons.drive_file_move_rounded,
                        label: '移动',
                        onTap: () {
                          Navigator.pop(context);
                          _showMoveDialog(context, note);
                        },
                      ),
                      // 删除
                      _MenuButton(
                        icon: Icons.delete_rounded,
                        label: '删除',
                        color: Colors.red,
                        onTap: () {
                          Navigator.pop(context);
                          _showDeleteConfirm(context, note);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  /// 计算菜单高度
  static double _calculateMenuHeight(Note note, {bool hasExpandOption = true}) {
    double baseHeight = 3 * 48.0; // 基础按钮：置顶、颜色、删除
    // 折叠/展开按钮（所有类型都显示）
    if (hasExpandOption) {
      baseHeight += 48.0;
    }
    // 扩展为按钮（仅一刻类型显示）
    if (note.type == NoteType.moment) {
      baseHeight += 48.0;
    }
    // 移动按钮
    baseHeight += 48.0;
    return baseHeight;
  }

  static void _togglePin(BuildContext context, Note note) {
    final noteProvider = context.read<NoteProvider>();
    // TODO: 实现置顶功能
    final updatedNote = note.copyWith(isPinned: !note.isPinned);
    noteProvider.updateNote(updatedNote);
  }

  static void _showColorPicker(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择标签颜色'),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            // 无颜色选项
            _ColorOption(
              color: Colors.transparent,
              isSelected: note.colorMark == 0,
              onTap: () {
                Navigator.pop(context);
                _updateColor(context, note, 0);
              },
            ),
            // 颜色选项
            ...List.generate(AppColors.noteColors.length, (index) {
              final colorIndex = index + 1;
              return _ColorOption(
                color: AppColors.noteColors[index],
                isSelected: note.colorMark == colorIndex,
                onTap: () {
                  Navigator.pop(context);
                  _updateColor(context, note, colorIndex);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  static void _updateColor(BuildContext context, Note note, int colorMark) {
    final noteProvider = context.read<NoteProvider>();
    final updatedNote = note.copyWith(colorMark: colorMark);
    noteProvider.updateNote(updatedNote);
  }

  static void _showDeleteConfirm(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除笔记'),
        content: const Text('确定要删除这条笔记吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<NoteProvider>().deleteNote(note.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  static void _showMoveDialog(BuildContext context, Note note) {
    HapticUtils.lightImpact(context);
    
    showDialog(
      context: context,
      builder: (context) {
        return Consumer<SpaceProvider>(
          builder: (context, spaceProvider, _) {
            final spaces = spaceProvider.spaces;
            final currentSpace = spaceProvider.currentSpace;
            
            return AlertDialog(
              title: const Text('移动到空间'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // "全部"空间选项
                      ListTile(
                        leading: Icon(
                          Icons.folder_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(AppConstants.defaultSpaceName),
                        trailing: note.spaceId == null || note.spaceId == 'default'
                            ? Icon(
                                Icons.check_rounded,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : null,
                        onTap: () {
                          Navigator.pop(context);
                          _moveNoteToSpace(context, note, null);
                        },
                      ),
                      const Divider(height: 1),
                      // 用户创建的空间
                      ...spaces.map((space) {
                        final isCurrentSpace = note.spaceId == space.id;
                        return ListTile(
                          leading: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Color(space.color),
                              shape: BoxShape.circle,
                            ),
                          ),
                          title: Text(space.name),
                          trailing: isCurrentSpace
                              ? Icon(
                                  Icons.check_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                )
                              : null,
                          onTap: () {
                            Navigator.pop(context);
                            _moveNoteToSpace(context, note, space.id);
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  
  /// 移动笔记到指定空间
  static void _moveNoteToSpace(BuildContext context, Note note, String? targetSpaceId) {
    try {
      final noteProvider = context.read<NoteProvider>();
      final updatedNote = note.copyWith(spaceId: targetSpaceId ?? 'default');
      noteProvider.updateNote(updatedNote);
      
      // 显示成功提示
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '已移动到${targetSpaceId == null ? AppConstants.defaultSpaceName : "空间"}',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onInverseSurface,
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '移动失败: $e',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onInverseSurface,
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

/// 菜单按钮组件
class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).colorScheme.onSurface;
    final textColor = color ?? Theme.of(context).colorScheme.onSurface;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 颜色选项
class _ColorOption extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorOption({
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color == Colors.transparent
              ? Colors.grey.withOpacity(0.2)
              : color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            width: 3,
          ),
        ),
        child: color == Colors.transparent
            ? Icon(
                Icons.clear_rounded,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              )
            : null,
      ),
    );
  }
}

