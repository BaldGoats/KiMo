import 'package:flutter/material.dart';
import 'dart:io';
import 'package:kimo2/core/utils/image_storage_utils.dart';

/// 图片预览页面（全屏）
class ImagePreviewScreen extends StatefulWidget {
  final List<String> imagePaths;
  final int initialIndex;
  
  const ImagePreviewScreen({
    super.key,
    required this.imagePaths,
    this.initialIndex = 0,
  });
  
  /// 显示图片预览
  static void show(
    BuildContext context, {
    required List<String> imagePaths,
    int initialIndex = 0,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImagePreviewScreen(
          imagePaths: imagePaths,
          initialIndex: initialIndex,
        ),
      ),
    );
  }
  
  @override
  State<ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<ImagePreviewScreen> {
  late PageController _pageController;
  late int _currentIndex;
  final Map<int, String?> _absolutePaths = {};
  
  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _loadImagePaths();
  }
  
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  
  Future<void> _loadImagePaths() async {
    for (int i = 0; i < widget.imagePaths.length; i++) {
      final absolutePath = await ImageStorageUtils.getImageAbsolutePath(
        widget.imagePaths[i],
      );
      if (mounted) {
        setState(() {
          _absolutePaths[i] = absolutePath;
        });
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '${_currentIndex + 1} / ${widget.imagePaths.length}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.imagePaths.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final absolutePath = _absolutePaths[index];
          return Center(
            child: absolutePath != null
                ? InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 3.0,
                    child: Image.file(
                      File(absolutePath),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.error_outline,
                            color: Colors.white,
                            size: 48,
                          ),
                        );
                      },
                    ),
                  )
                : const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  ),
          );
        },
      ),
    );
  }
}

