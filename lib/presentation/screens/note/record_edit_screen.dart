import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/domain/providers/space_provider.dart';
import 'package:kimo2/data/models/note/record.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/presentation/widgets/editor/rich_text_toolbar.dart';
import 'package:kimo2/presentation/widgets/editor/toolbar_menus.dart';
import 'package:kimo2/presentation/widgets/note/note_reference_picker.dart';
import 'package:kimo2/presentation/widgets/editor/image_picker_widget.dart';
import 'package:kimo2/presentation/widgets/editor/image_gallery_widget.dart';

/// 记录编辑页面
class RecordEditScreen extends StatefulWidget {
  final String? noteId;
  
  const RecordEditScreen({
    super.key,
    this.noteId,
  });
  
  @override
  State<RecordEditScreen> createState() => _RecordEditScreenState();
}

class _RecordEditScreenState extends State<RecordEditScreen> {
  late TextEditingController _contentController;
  List<String> _imagePaths = [];
  String? _currentSpaceId;
  bool _isSaving = false;
  String? _savedNoteId;
  
  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController();
    _loadNote();
  }
  
  Timer? _autoSaveTimer;
  
  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    if (mounted) {
      _autoSave();
    }
    _contentController.dispose();
    super.dispose();
  }
  
  /// 加载笔记
  Future<void> _loadNote() async {
    if (widget.noteId != null) {
      final noteProvider = context.read<NoteProvider>();
      final note = await noteProvider.getNoteById(widget.noteId!);
      if (note != null && note is Record) {
        setState(() {
          _contentController.text = note.content;
          _imagePaths = List<String>.from(note.imagePaths);
          _currentSpaceId = note.spaceId;
        });
      }
    } else {
      final spaceProvider = context.read<SpaceProvider>();
      _currentSpaceId = spaceProvider.currentSpace?.id ?? 'default';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _autoSave();
        if (mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () async {
              await _autoSave();
              if (mounted) {
                Navigator.pop(context);
              }
            },
          ),
        title: const Text('记录'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: IconButton(
              icon: const Icon(Icons.more_vert_rounded),
              onPressed: () {
                _showMoreMenu();
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 编辑区域
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 文字编辑区域
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: TextField(
                      controller: _contentController,
                      maxLines: null,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: const InputDecoration(
                        hintText: '开始记录...',
                        border: InputBorder.none,
                      ),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                        height: 1.6,
                      ),
                      autofocus: widget.noteId == null,
                      onChanged: (_) {
                        // 自动保存
                        _scheduleAutoSave();
                      },
                    ),
                  ),
                  // 图片展示区域
                  // ImageGalleryWidget(
                  //   imagePaths: _imagePaths,
                  //   onImagesChanged: (newPaths) {
                  //     setState(() {
                  //       _imagePaths = newPaths;
                  //     });
                  //     _scheduleAutoSave();
                  //   },
                  // ),
                ],
              ),
            ),
          ),
          RichTextToolbar(
            onInsertTap: () {
              _showInsertMenu(context);
            },
            onMoreTap: () {
              ToolbarMenus.showMoreMenu(context);
            },
          ),
        ],
      ),
      ),
    );
  }
  
  /// 安排自动保存
  void _scheduleAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(seconds: 2), () {
      _autoSave();
    });
  }
  
  Future<void> _autoSave() async {
    if (_isSaving || !mounted) return;
    
    final content = _contentController.text.trim();
    if (content.isEmpty && _imagePaths.isEmpty && widget.noteId == null && _savedNoteId == null) return;
    
    if (!mounted) return;
    if (!mounted) return;
    
    setState(() => _isSaving = true);
    
    try {
      if (!mounted) return;
      final noteProvider = context.read<NoteProvider>();
      
      if (widget.noteId != null || _savedNoteId != null) {
        final noteId = widget.noteId ?? _savedNoteId;
        final existingNote = await noteProvider.getNoteById(noteId!);
        if (existingNote != null && existingNote is Record) {
          final updatedNote = existingNote.copyWith(
            content: content,
            imagePaths: _imagePaths,
            updatedAt: DateTime.now(),
          );
          await noteProvider.updateNote(updatedNote);
        }
      } else if (content.isNotEmpty || _imagePaths.isNotEmpty) {
        String? spaceId = _currentSpaceId;
        if (spaceId == null) {
          final spaceProvider = context.read<SpaceProvider>();
          spaceId = spaceProvider.currentSpace?.id ?? 'default';
        }
        
        final newNote = Record(
          id: const Uuid().v4(),
          spaceId: spaceId,
          content: content,
          imagePaths: _imagePaths,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await noteProvider.addNote(newNote);
        _savedNoteId = newNote.id;
      }
    } catch (e) {
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
  
  /// 显示更多菜单
  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('分享'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现分享功能
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('删除', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirm();
              },
            ),
          ],
        ),
      ),
    );
  }
  
  /// 显示删除确认
  void _showDeleteConfirm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除记录'),
        content: const Text('确定要删除这条记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (widget.noteId != null) {
                try {
                  await context.read<NoteProvider>().deleteNote(widget.noteId!);
                  if (mounted) {
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '删除失败: $e',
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
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  /// 显示插入菜单
  void _showInsertMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image_rounded),
              title: const Text('图片'),
              subtitle: const Text('功能暂未实现'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '图片功能暂未实现',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                      ),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              // onTap: () async {
              //   Navigator.pop(context);
              //   final selectedPaths = await ImagePickerWidget.showImagePicker(
              //     context,
              //     allowMultiple: true,
              //   );
              //   if (selectedPaths.isNotEmpty && mounted) {
              //     setState(() {
              //       _imagePaths.addAll(selectedPaths);
              //     });
              //     _scheduleAutoSave();
              //   }
              // },
            ),
            ListTile(
              leading: const Icon(Icons.link_rounded),
              title: const Text('引用'),
              subtitle: const Text('插入对其他笔记的引用'),
              onTap: () {
                Navigator.pop(context);
                NoteReferencePicker.show(
                  context,
                  onReferenceSelected: (note) {
                    // 创建引用链接（使用特殊标记格式）
                    // 格式: [REF:noteId] 用于标识这是一个引用链接
                    final referenceLink = '\n\n[REF:${note.id}]\n\n';
                    final currentText = _contentController.text;
                    final selection = _contentController.selection;
                    // 确保选择范围有效
                    final start = selection.start >= 0 ? selection.start : currentText.length;
                    final end = selection.end >= 0 && selection.end <= currentText.length 
                        ? selection.end 
                        : start;
                    final newText = currentText.replaceRange(
                      start,
                      end,
                      referenceLink,
                    );
                    _contentController.text = newText;
                    _contentController.selection = TextSelection.collapsed(
                      offset: selection.start + referenceLink.length,
                    );
                    // TODO: 保存引用关系到笔记的 referencedNoteIds 字段
                  },
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.mic_rounded),
              title: const Text('录音'),
              subtitle: const Text('录制并插入音频'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现录音功能
              },
            ),
            ListTile(
              leading: const Icon(Icons.horizontal_rule_rounded),
              title: const Text('分割线'),
              onTap: () {
                Navigator.pop(context);
                final currentText = _contentController.text;
                final selection = _contentController.selection;
                final dividerText = '\n\n---\n\n';
                final newText = currentText.replaceRange(
                  selection.start,
                  selection.end,
                  dividerText,
                );
                _contentController.text = newText;
                _contentController.selection = TextSelection.collapsed(
                  offset: selection.start + dividerText.length,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

