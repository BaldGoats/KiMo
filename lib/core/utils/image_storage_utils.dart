import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

/// 图片存储工具类
/// 负责图片文件的存储、删除等操作
class ImageStorageUtils {
  /// 获取应用图片存储根目录
  static Future<Directory> getImageStorageDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final imageDir = Directory(path.join(appDir.path, 'images'));
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }
    return imageDir;
  }
  
  /// 获取指定笔记的图片存储目录
  static Future<Directory> getNoteImageDirectory(String noteId) async {
    final imageDir = await getImageStorageDirectory();
    final noteImageDir = Directory(path.join(imageDir.path, noteId));
    if (!await noteImageDir.exists()) {
      await noteImageDir.create(recursive: true);
    }
    return noteImageDir;
  }
  
  /// 将临时路径的图片复制到应用目录
  /// 返回新的相对路径（相对于应用数据目录）
  /// [tempPath] 临时文件路径
  /// [noteId] 笔记ID
  /// 返回格式：images/{noteId}/{uuid}.{ext}
  static Future<String> copyImageToStorage(
    String tempPath,
    String noteId,
  ) async {
    try {
      final sourceFile = File(tempPath);
      if (!await sourceFile.exists()) {
        throw Exception('源文件不存在: $tempPath');
      }
      
      // 获取笔记图片目录
      final noteImageDir = await getNoteImageDirectory(noteId);
      
      // 生成唯一文件名
      final extension = path.extension(tempPath);
      final fileName = '${const Uuid().v4()}$extension';
      final targetFile = File(path.join(noteImageDir.path, fileName));
      
      // 复制文件
      await sourceFile.copy(targetFile.path);
      
      // 返回相对路径（相对于应用数据目录）
      final appDir = await getApplicationDocumentsDirectory();
      final relativePath = path.relative(targetFile.path, from: appDir.path);
      
      // 统一使用正斜杠作为路径分隔符（跨平台兼容）
      return relativePath.replaceAll('\\', '/');
    } catch (e) {
      throw Exception('复制图片失败: $e');
    }
  }
  
  /// 批量复制图片到应用目录
  /// 返回新的路径列表
  static Future<List<String>> copyImagesToStorage(
    List<String> tempPaths,
    String noteId,
  ) async {
    final List<String> newPaths = [];
    for (final tempPath in tempPaths) {
      try {
        final newPath = await copyImageToStorage(tempPath, noteId);
        newPaths.add(newPath);
      } catch (e) {
        // 如果某个图片复制失败，记录错误但继续处理其他图片
        print('复制图片失败: $tempPath, 错误: $e');
      }
    }
    return newPaths;
  }
  
  /// 检查路径是否是临时路径（不在应用目录中）
  static bool isTemporaryPath(String imagePath) {
    // 如果路径包含常见的临时目录标识，认为是临时路径
    // 或者路径不在应用数据目录下
    return imagePath.contains('/tmp/') ||
           imagePath.contains('/cache/') ||
           imagePath.contains('Android/data/') ||
           !imagePath.startsWith('images/');
  }
  
  /// 将相对路径转换为绝对路径
  static Future<String> getAbsolutePath(String relativePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    return path.join(appDir.path, relativePath);
  }
  
  /// 删除图片文件
  static Future<void> deleteImage(String imagePath) async {
    try {
      // 如果已经是绝对路径，直接使用
      File imageFile;
      if (path.isAbsolute(imagePath)) {
        imageFile = File(imagePath);
      } else {
        // 相对路径，转换为绝对路径
        final absolutePath = await getAbsolutePath(imagePath);
        imageFile = File(absolutePath);
      }
      
      if (await imageFile.exists()) {
        await imageFile.delete();
      }
    } catch (e) {
      // 删除失败不影响主流程，只记录错误
      print('删除图片失败: $imagePath, 错误: $e');
    }
  }
  
  /// 批量删除图片文件
  static Future<void> deleteImages(List<String> imagePaths) async {
    for (final imagePath in imagePaths) {
      await deleteImage(imagePath);
    }
  }
  
  /// 删除笔记的所有图片
  static Future<void> deleteNoteImages(String noteId) async {
    try {
      final noteImageDir = await getNoteImageDirectory(noteId);
      if (await noteImageDir.exists()) {
        await noteImageDir.delete(recursive: true);
      }
    } catch (e) {
      print('删除笔记图片目录失败: $noteId, 错误: $e');
    }
  }
  
  /// 获取图片文件的绝对路径（用于显示）
  static Future<String?> getImageAbsolutePath(String imagePath) async {
    try {
      if (path.isAbsolute(imagePath)) {
        // 已经是绝对路径
        final file = File(imagePath);
        if (await file.exists()) {
          return imagePath;
        }
      } else {
        // 相对路径，转换为绝对路径
        final absolutePath = await getAbsolutePath(imagePath);
        final file = File(absolutePath);
        if (await file.exists()) {
          return absolutePath;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  /// 处理图片路径列表：将临时路径转换为存储路径
  /// [imagePaths] 图片路径列表（可能包含临时路径）
  /// [noteId] 笔记ID
  /// [existingPaths] 已存在的路径列表（用于比较，避免重复复制）
  /// 返回处理后的路径列表
  static Future<List<String>> processImagePaths(
    List<String> imagePaths,
    String noteId, {
    List<String>? existingPaths,
  }) async {
    final List<String> processedPaths = [];
    final existingSet = existingPaths?.toSet() ?? <String>{};
    
    for (final imagePath in imagePaths) {
      if (isTemporaryPath(imagePath)) {
        // 临时路径，需要复制到应用目录
        try {
          final newPath = await copyImageToStorage(imagePath, noteId);
          processedPaths.add(newPath);
        } catch (e) {
          print('处理图片路径失败: $imagePath, 错误: $e');
          // 如果复制失败，跳过该图片
        }
      } else {
        // 已经是存储路径，直接使用
        processedPaths.add(imagePath);
      }
    }
    
    // 删除不再使用的图片文件
    if (existingPaths != null) {
      final processedSet = processedPaths.toSet();
      final toDelete = existingSet.difference(processedSet);
      if (toDelete.isNotEmpty) {
        await deleteImages(toDelete.toList());
      }
    }
    
    return processedPaths;
  }
}


