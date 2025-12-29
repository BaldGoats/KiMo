import 'package:flutter/material.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 图片操作菜单
class ImageActionMenu {
  /// 显示图片操作菜单
  static void show(
    BuildContext context, {
    required String imagePath,
    required int imageIndex,
    required int totalCount,
    required VoidCallback onReorder,
    required VoidCallback onDelete,
  }) {
    HapticUtils.lightImpact(context);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 拖拽指示器
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // 菜单项
              ListTile(
                leading: Icon(
                  Icons.edit_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('编辑'),
                subtitle: const Text('暂不实现'),
                enabled: false,
                onTap: () {
                  // TODO: 实现图片编辑功能
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.swap_vert_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('调整顺序'),
                onTap: () {
                  Navigator.pop(context);
                  onReorder();
                },
              ),
              // 分割线
              Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  '删除',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onDelete();
                },
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
            ],
          ),
        ),
      ),
    );
  }
}

