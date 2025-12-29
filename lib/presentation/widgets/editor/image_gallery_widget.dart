import 'package:flutter/material.dart';
import 'dart:io';
import 'package:kimo2/core/utils/haptic_utils.dart';
import 'package:kimo2/core/utils/image_storage_utils.dart';
import 'package:kimo2/presentation/widgets/editor/image_preview_screen.dart';
import 'package:kimo2/presentation/widgets/editor/image_action_menu.dart';
import 'package:kimo2/presentation/widgets/editor/image_reorder_dialog.dart';

/// 图片展示组件（支持动态排版、点击预览、长按菜单）
class ImageGalleryWidget extends StatelessWidget {
  final List<String> imagePaths;
  final Function(List<String>) onImagesChanged;
  final EdgeInsets? padding;
  
  const ImageGalleryWidget({
    super.key,
    required this.imagePaths,
    required this.onImagesChanged,
    this.padding,
  });
  
  @override
  Widget build(BuildContext context) {
    if (imagePaths.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Padding(
      padding: padding ?? const EdgeInsets.all(20),
      child: _buildImageGrid(context),
    );
  }
  
  /// 构建图片网格（动态排版，每行最多3张）
  Widget _buildImageGrid(BuildContext context) {
    // 计算每行的图片数量（动态调整以达到最佳排版）
    final List<List<String>> rows = _arrangeImages(imagePaths);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: row.asMap().entries.map((entry) {
              final index = entry.key;
              final imagePath = entry.value;
              final globalIndex = imagePaths.indexOf(imagePath);
              
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < row.length - 1 ? 12 : 0,
                  ),
                  child: _ImageItem(
                    imagePath: imagePath,
                    index: globalIndex,
                    totalCount: imagePaths.length,
                    onTap: () {
                      ImagePreviewScreen.show(
                        context,
                        imagePaths: imagePaths,
                        initialIndex: globalIndex,
                      );
                    },
                    onLongPress: () {
                      HapticUtils.lightImpact(context);
                      ImageActionMenu.show(
                        context,
                        imagePath: imagePath,
                        imageIndex: globalIndex,
                        totalCount: imagePaths.length,
                        onReorder: () {
                          // 显示排序界面
                          Navigator.pop(context); // 先关闭操作菜单
                          ImageReorderDialog.show(
                            context,
                            imagePaths: imagePaths,
                            onReorder: (reorderedPaths) {
                              onImagesChanged(reorderedPaths);
                            },
                          );
                        },
                        onDelete: () {
                          Navigator.pop(context); // 关闭操作菜单
                          final newPaths = List<String>.from(imagePaths);
                          newPaths.removeAt(globalIndex);
                          onImagesChanged(newPaths);
                        },
                      );
                    },
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
  
  /// 动态排列图片（每行最多3张，优化排版）
  List<List<String>> _arrangeImages(List<String> images) {
    if (images.isEmpty) return [];
    
    final List<List<String>> rows = [];
    int currentRowIndex = 0;
    
    for (int i = 0; i < images.length; i++) {
      if (rows.isEmpty || rows[currentRowIndex].length >= 3) {
        rows.add([]);
        currentRowIndex = rows.length - 1;
      }
      rows[currentRowIndex].add(images[i]);
    }
    
    return rows;
  }
}

/// 单个图片项
class _ImageItem extends StatefulWidget {
  final String imagePath;
  final int index;
  final int totalCount;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  
  const _ImageItem({
    required this.imagePath,
    required this.index,
    required this.totalCount,
    required this.onTap,
    required this.onLongPress,
  });
  
  @override
  State<_ImageItem> createState() => _ImageItemState();
}

class _ImageItemState extends State<_ImageItem> {
  String? _absolutePath;
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadImagePath();
  }
  
  Future<void> _loadImagePath() async {
    final absolutePath = await ImageStorageUtils.getImageAbsolutePath(widget.imagePath);
    if (mounted) {
      setState(() {
        _absolutePath = absolutePath;
        _isLoading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AspectRatio(
        aspectRatio: 1.0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_isLoading)
                Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (_absolutePath != null)
                Image.file(
                  File(_absolutePath!),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Icon(
                        Icons.error_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    );
                  },
                )
              else
                Container(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: Icon(
                    Icons.broken_image_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              // 加载遮罩
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

