import 'package:flutter/material.dart';
import 'dart:io';
import 'package:kimo2/core/utils/haptic_utils.dart';
import 'package:kimo2/core/utils/image_storage_utils.dart';

/// 图片排序对话框（底部滑入，支持拖拽）
class ImageReorderDialog extends StatefulWidget {
  final List<String> imagePaths;
  final Function(List<String>) onReorder;
  
  const ImageReorderDialog({
    super.key,
    required this.imagePaths,
    required this.onReorder,
  });
  
  /// 显示排序对话框
  static void show(
    BuildContext context, {
    required List<String> imagePaths,
    required Function(List<String>) onReorder,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ImageReorderDialog(
        imagePaths: imagePaths,
        onReorder: onReorder,
      ),
    );
  }
  
  @override
  State<ImageReorderDialog> createState() => _ImageReorderDialogState();
}

class _ImageReorderDialogState extends State<ImageReorderDialog> {
  late List<String> _reorderedPaths;
  
  @override
  void initState() {
    super.initState();
    _reorderedPaths = List<String>.from(widget.imagePaths);
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      child: Column(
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
          // 标题栏
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                Expanded(
                  child: Text(
                    '调整图片顺序',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 48), // 平衡左侧按钮
              ],
            ),
          ),
          const SizedBox(height: 16),
          // 图片列表（可拖拽）
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _reorderedPaths.length,
              onReorder: (oldIndex, newIndex) {
                HapticUtils.lightImpact(context);
                setState(() {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  final item = _reorderedPaths.removeAt(oldIndex);
                  _reorderedPaths.insert(newIndex, item);
                });
                // 自动保存
                widget.onReorder(_reorderedPaths);
              },
              itemBuilder: (context, index) {
                return _ReorderableImageItem(
                  key: ValueKey(_reorderedPaths[index]),
                  imagePath: _reorderedPaths[index],
                  index: index,
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }
}

/// 可拖拽的图片项
class _ReorderableImageItem extends StatefulWidget {
  final String imagePath;
  final int index;
  
  const _ReorderableImageItem({
    super.key,
    required this.imagePath,
    required this.index,
  });
  
  @override
  State<_ReorderableImageItem> createState() => _ReorderableImageItemState();
}

class _ReorderableImageItemState extends State<_ReorderableImageItem> {
  String? _absolutePath;
  
  @override
  void initState() {
    super.initState();
    _loadImagePath();
  }
  
  Future<void> _loadImagePath() async {
    final absolutePath = await ImageStorageUtils.getImageAbsolutePath(
      widget.imagePath,
    );
    if (mounted) {
      setState(() {
        _absolutePath = absolutePath;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _absolutePath != null
              ? Image.file(
                  File(_absolutePath!),
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Icon(
                        Icons.error_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    );
                  },
                )
              : Container(
                  width: 60,
                  height: 60,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
        ),
        title: Text('图片 ${widget.index + 1}'),
        trailing: Icon(
          Icons.drag_handle_rounded,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
        ),
      ),
    );
  }
}

