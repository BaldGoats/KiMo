import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 可复用的图片选择组件
class ImagePickerWidget {
  /// 显示图片选择对话框（支持多选）
  /// 
  /// TODO: 图片存储设计
  /// 1. 图片文件应单独存储到应用目录（如：应用数据目录/images/noteId/）
  /// 2. 数据库只存储图片的相对路径或文件名
  /// 3. 选择图片后，需要将图片从临时路径复制到应用目录
  /// 4. 删除笔记时，需要同时删除对应的图片文件
  /// 5. 考虑图片压缩和缩略图生成
  static Future<List<String>> showImagePicker(
    BuildContext context, {
    bool allowMultiple = true,
  }) async {
    HapticUtils.lightImpact(context);
    
    final ImagePicker picker = ImagePicker();
    final List<String> selectedPaths = [];
    
    try {
      if (allowMultiple) {
        // 多选模式（从相册选择）
        final List<XFile> images = await picker.pickMultiImage();
        // TODO: 将选择的图片从临时路径复制到应用目录
        // 1. 获取应用图片存储目录（如：应用数据目录/images/noteId/）
        // 2. 为每张图片生成唯一文件名（如：使用UUID）
        // 3. 复制图片到目标目录
        // 4. 返回新的路径列表（应用目录中的路径）
        selectedPaths.addAll(images.map((img) => img.path));
      } else {
        // 单选模式（从相册选择）
        final XFile? image = await picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          // TODO: 将选择的图片从临时路径复制到应用目录
          selectedPaths.add(image.path);
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '选择图片失败: $e',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onInverseSurface,
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
    
    return selectedPaths;
  }
}

