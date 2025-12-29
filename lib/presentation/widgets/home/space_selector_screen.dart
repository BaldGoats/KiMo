import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/space_provider.dart';
import 'package:kimo2/data/models/space.dart';
import 'package:kimo2/core/constants/app_constants.dart';
import 'package:kimo2/core/theme/colors.dart';
import 'package:kimo2/core/utils/string_utils.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 空间选择界面（从左侧滑入）
class SpaceSelectorScreen extends StatelessWidget {
  const SpaceSelectorScreen({super.key});

  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭空间选择器',
      barrierColor: Colors.black.withOpacity(0.3),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const SpaceSelectorScreen();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(-1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final drawerWidth = screenWidth * 0.65; // 占据的屏幕宽度
    
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: drawerWidth,
          height: double.infinity,
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SafeArea(
            child: Consumer<SpaceProvider>(
              builder: (context, spaceProvider, _) {
                final spaces = spaceProvider.spaces;
                final currentSpace = spaceProvider.currentSpace;
                
                return Column(
                  children: [
                    // 标题栏
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Row(
                        children: [
                          Text(
                            '空间',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          // 新建空间按钮
                          TextButton(
                            onPressed: () {
                              HapticUtils.lightImpact(context);
                              _showCreateSpaceDialog(context);
                            },
                            child: const Text('新建'),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    // 空间列表
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        children: [
                          // 默认"全部"空间
                          _SpaceListItem(
                            name: AppConstants.defaultSpaceName,
                            isSelected: currentSpace == null,
                            onTap: () {
                              HapticUtils.lightImpact(context);
                              spaceProvider.setCurrentSpace(null);
                              Navigator.pop(context);
                            },
                          ),
                          // 用户创建的空间
                          ...spaces.map((space) {
                            final isSelected = currentSpace?.id == space.id;
                            return _SpaceListItem(
                              name: space.name,
                              color: Color(space.color),
                              isSelected: isSelected,
                              onTap: () {
                                HapticUtils.lightImpact(context);
                                spaceProvider.setCurrentSpace(space);
                                Navigator.pop(context);
                              },
                              onLongPress: () {
                                HapticUtils.lightImpact(context);
                                _showSpaceMenu(context, space);
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// 显示创建空间对话框
  void _showCreateSpaceDialog(BuildContext context) {
    final nameController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final currentLength = StringUtils.getDisplayLength(nameController.text);
            final isValid = currentLength >= AppConstants.minSpaceNameLength &&
                currentLength <= AppConstants.maxSpaceNameLength;
            
            return AlertDialog(
              title: const Text('新建空间'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: '空间名称',
                      // hintText: '请输入空间名称（最多${AppConstants.maxSpaceNameLength}字符）',
                      hintText: '',
                      helperText: '$currentLength / ${AppConstants.maxSpaceNameLength}',
                      helperStyle: TextStyle(
                        color: isValid
                            ? Theme.of(context).colorScheme.onSurface.withOpacity(0.6)
                            : Theme.of(context).colorScheme.error,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                TextButton(
                  onPressed: isValid
                      ? () async {
                          if (nameController.text.trim().isNotEmpty) {
                            Navigator.pop(context);
                            try {
                              final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
                              await spaceProvider.addSpace(
                                nameController.text.trim(),
                                AppColors.spaceColors[0].value,
                              );
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '创建失败: $e',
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
                        }
                      : null,
                  child: const Text('确认'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// 显示空间操作菜单
  void _showSpaceMenu(BuildContext context, Space space) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('重命名'),
              onTap: () {
                Navigator.pop(context);
                _showRenameSpaceDialog(context, space);
              },
            ),
            ListTile(
              leading: const Icon(Icons.palette),
              title: const Text('编辑颜色'),
              onTap: () {
                Navigator.pop(context);
                _showColorPickerDialog(context, space);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('删除', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteSpaceDialog(context, space);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 显示重命名空间对话框
  void _showRenameSpaceDialog(BuildContext context, Space space) {
    final nameController = TextEditingController(text: space.name);
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final currentLength = StringUtils.getDisplayLength(nameController.text);
            final isValid = currentLength >= AppConstants.minSpaceNameLength &&
                currentLength <= AppConstants.maxSpaceNameLength;
            
            return AlertDialog(
              title: const Text('重命名空间'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      helperText: '$currentLength / ${AppConstants.maxSpaceNameLength}',
                      helperStyle: TextStyle(
                        color: isValid
                            ? Theme.of(context).colorScheme.onSurface.withOpacity(0.6)
                            : Theme.of(context).colorScheme.error,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                TextButton(
                  onPressed: isValid
                      ? () async {
                          if (nameController.text.trim().isNotEmpty) {
                            Navigator.pop(context);
                            try {
                              final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
                              await spaceProvider.updateSpace(
                                space.copyWith(name: nameController.text.trim()),
                              );
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '更新失败: $e',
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
                        }
                      : null,
                  child: const Text('确认'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// 显示颜色选择对话框
  void _showColorPickerDialog(BuildContext context, Space space) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择颜色'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppColors.spaceColors.map((color) {
            final isSelected = Color(space.color) == color;
            return GestureDetector(
              onTap: () async {
                Navigator.pop(context);
                try {
                  final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
                  await spaceProvider.updateSpace(
                    space.copyWith(color: color.value),
                  );
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '更新失败: $e',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                }
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: Colors.black, width: 3)
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
        ],
      ),
    );
  }

  /// 显示删除空间确认对话框
  void _showDeleteSpaceDialog(BuildContext context, Space space) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除空间'),
        content: Text('确定要删除空间"${space.name}"吗？\n该空间内的笔记不会删除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
                await spaceProvider.deleteSpace(space.id);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '删除失败: $e',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}

/// 空间列表项
class _SpaceListItem extends StatelessWidget {
  final String name;
  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _SpaceListItem({
    required this.name,
    this.color,
    required this.isSelected,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? Theme.of(context).colorScheme.primary;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              if (isSelected && color != null)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: chipColor,
                    shape: BoxShape.circle,
                  ),
                )
              else if (isSelected)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: chipColor,
                    shape: BoxShape.circle,
                  ),
                )
              else
                const SizedBox(width: 20),
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    color: isSelected
                        ? chipColor
                        : Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 16,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_rounded,
                  color: chipColor,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

