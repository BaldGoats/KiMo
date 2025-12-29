import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/domain/providers/space_provider.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/data/models/note/moment.dart';
import 'package:kimo2/data/models/note/record.dart';
import 'package:kimo2/data/models/note/article.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/presentation/widgets/note/note_expand_menu.dart';
import 'package:kimo2/presentation/widgets/editor/voice_input_button.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 一刻编辑页面
class MomentEditScreen extends StatefulWidget {
  final String? noteId; // 如果为null，则是新建
  
  const MomentEditScreen({
    super.key,
    this.noteId,
  });
  
  @override
  State<MomentEditScreen> createState() => _MomentEditScreenState();
  
  /// 显示一刻编辑小窗（在当前页面弹出）
  static void show(BuildContext context, {String? noteId}) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) => MomentEditScreen(noteId: noteId),
    );
  }
}

class _MomentEditScreenState extends State<MomentEditScreen> {
  late TextEditingController _contentController;
  String? _currentSpaceId;
  Timer? _autoSaveTimer;
  String? _savedNoteId; // 保存的笔记ID，用于扩展功能
  
  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController();
    _contentController.addListener(_onContentChanged);
    _loadNote();
  }
  
  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    if (mounted) {
      _autoSave();
    }
    _contentController.removeListener(_onContentChanged);
    _contentController.dispose();
    super.dispose();
  }
  
  void _onContentChanged() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(milliseconds: 1000), () {
      _autoSave();
    });
  }
  
  /// 加载笔记
  Future<void> _loadNote() async {
    if (widget.noteId != null) {
      final noteProvider = context.read<NoteProvider>();
      final note = await noteProvider.getNoteById(widget.noteId!);
      if (note != null && note is Moment) {
        _contentController.text = note.content;
        _currentSpaceId = note.spaceId;
      }
    } else {
      final spaceProvider = context.read<SpaceProvider>();
      _currentSpaceId = spaceProvider.currentSpace?.id ?? 'default';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _autoSave();
        if (mounted) {
          Navigator.pop(context);
        }
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
          minHeight: 200,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.5)
                  : Colors.black.withOpacity(0.15),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 顶部工具栏
                _buildToolbar(),
                // 输入区域（自适应高度，底部留出空间给按钮）
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 80), // 为底部按钮留出空间
                    child: _buildInputArea(),
                  ),
                ),
              ],
            ),
            // 语音输入按钮（右下角）
            Positioned(
              right: 24,
              bottom: 24,
              child: _buildVoiceButton(),
            ),
          ],
        ),
      ),
      ),
    );
  }
  
  /// 构建工具栏
  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          // 关闭按钮
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              await _autoSave();
              if (mounted) {
                Navigator.pop(context);
              }
            },
          ),
          const Spacer(),
          // 右上角菜单按钮
          Builder(
            builder: (builderContext) => IconButton(
              icon: const Icon(Icons.more_vert_rounded),
              onPressed: () => _showMoreMenu(builderContext),
            ),
          ),
        ],
      ),
    );
  }
  
  /// 构建输入区域
  Widget _buildInputArea() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Material(
        color: Colors.transparent,
        child: TextField(
          controller: _contentController,
          maxLines: null,
          minLines: 3,
          textAlignVertical: TextAlignVertical.top,
          mouseCursor: SystemMouseCursors.text,
          decoration: InputDecoration(
            hintText: '记录这一刻...',
            hintStyle: TextStyle(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withOpacity(0.4),
              fontSize: 16,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            hoverColor: Colors.transparent,
          ),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: 16,
            height: 1.6,
            letterSpacing: 0.2,
          ),
          autofocus: widget.noteId == null, // 新建时自动聚焦
        ),
      ),
    );
  }
  
  /// 构建语音输入按钮（右下角）
  Widget _buildVoiceButton() {
    return VoiceInputButton(
      onTranscriptionComplete: (text) {
        final currentText = _contentController.text;
        _contentController.text = currentText.isEmpty
            ? text
            : '$currentText $text';
      },
    );
  }
  
  /// 自动保存笔记
  Future<void> _autoSave() async {
    if (!mounted) return;
    
    final content = _contentController.text.trim();
    
    if (content.isEmpty && widget.noteId == null && _savedNoteId == null) {
      return;
    }
    
    if (!mounted) return;
    
    final noteProvider = context.read<NoteProvider>();
    
    try {
      if (widget.noteId != null || _savedNoteId != null) {
        final noteId = widget.noteId ?? _savedNoteId;
        final existingNote = await noteProvider.getNoteById(noteId!);
        if (existingNote != null && existingNote is Moment) {
          final updatedNote = existingNote.copyWith(
            content: content,
            updatedAt: DateTime.now(),
          );
          await noteProvider.updateNote(updatedNote);
        }
      } else if (content.isNotEmpty) {
        String spaceId = _currentSpaceId ?? 'default';
        if (_currentSpaceId == null) {
          final spaceProvider = context.read<SpaceProvider>();
          spaceId = spaceProvider.currentSpace?.id ?? 'default';
        }
        
        final newNote = Moment(
          id: const Uuid().v4(),
          spaceId: spaceId,
          content: content,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await noteProvider.addNote(newNote);
        _savedNoteId = newNote.id; // 保存笔记ID，用于后续扩展
      }
    } catch (e) {
      // 静默处理错误，不影响用户体验
      debugPrint('自动保存失败: $e');
    }
  }
  
  /// 显示更多菜单
  void _showMoreMenu(BuildContext buttonContext) {
    final RenderBox? button = buttonContext.findRenderObject() as RenderBox?;
    if (button == null) return;
    
    final RenderBox overlay = Overlay.of(buttonContext).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu<String>(
      context: buttonContext,
      position: position,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      items: [
        PopupMenuItem(
          value: 'select_image',
          child: Row(
            children: [
              Icon(
                Icons.image_rounded,
                size: 20,
                color: Theme.of(buttonContext).colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              const Text('选择图片'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'select_file',
          child: Row(
            children: [
              Icon(
                Icons.insert_drive_file_rounded,
                size: 20,
                color: Theme.of(buttonContext).colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              const Text('选择文件'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'put_to',
          child: Row(
            children: [
              Icon(
                Icons.drive_file_move_rounded,
                size: 20,
                color: Theme.of(buttonContext).colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              const Text('放到'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'expand',
          child: Row(
            children: [
              Icon(
                Icons.expand_more_rounded,
                size: 20,
                color: Theme.of(buttonContext).colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              const Text('扩展为'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value == null) return;
      if (!mounted) return;
      if (value == 'select_image') {
        // TODO: 实现选择图片功能
        ScaffoldMessenger.of(buttonContext).showSnackBar(
          SnackBar(
            content: Text(
              '选择图片功能待实现',
              style: TextStyle(
                color: Theme.of(buttonContext).colorScheme.onInverseSurface,
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      } else if (value == 'select_file') {
        // TODO: 实现选择文件功能
        ScaffoldMessenger.of(buttonContext).showSnackBar(
          SnackBar(
            content: Text(
              '选择文件功能待实现',
              style: TextStyle(
                color: Theme.of(buttonContext).colorScheme.onInverseSurface,
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      } else if (value == 'put_to') {
        _showInsertToNotePicker();
      } else if (value == 'expand') {
        _showExpandOptions();
      }
    });
  }

  /// 显示扩展选项
  void _showExpandOptions() async {
    final content = _contentController.text;
    
    // 先保存笔记
    await _autoSave();
    
    // 获取笔记ID（可能是原有的，也可能是新保存的）
    final noteId = widget.noteId ?? _savedNoteId;
    
    if (noteId != null) {
      NoteExpandMenu.show(
        context,
        sourceNoteId: noteId,
        sourceContent: content,
      );
    } else {
      // 如果保存失败，提示用户
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '请先输入内容再扩展',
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

  /// 显示插入到笔记选择器
  void _showInsertToNotePicker() {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '请先输入内容',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onInverseSurface,
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: Column(
          children: [
            // 标题栏
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    '要放到哪篇笔记？',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // 笔记列表
            Expanded(
              child: Consumer<NoteProvider>(
                builder: (context, noteProvider, _) {
                  final notes = noteProvider.notes
                      .where((note) => 
                          note is Record || note is Article)
                      .toList();
                  
                  if (notes.isEmpty) {
                    return Center(
                      child: Text(
                        '暂无可插入的笔记',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return ListTile(
                        title: Text(note.previewContent),
                        subtitle: Text(
                          note.type.displayName,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        onTap: () async {
                          Navigator.pop(context); // 关闭选择器
                          await _insertToNote(note, content);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 插入到现有笔记
  Future<void> _insertToNote(Note targetNote, String content) async {
    final noteProvider = context.read<NoteProvider>();
    final note = await noteProvider.getNoteById(targetNote.id);
    
    if (note == null) return;

    try {
      if (note is Record) {
        // 插入到记录笔记
        final newContent = note.content.isEmpty
            ? content
            : '${note.content}\n\n$content';
        final updatedNote = note.copyWith(
          content: newContent,
          updatedAt: DateTime.now(),
        );
        await noteProvider.updateNote(updatedNote);
      } else if (note is Article) {
        // 插入到文章笔记
        final newContent = note.content.isEmpty
            ? content
            : '${note.content}\n\n$content';
        final updatedNote = note.copyWith(
          content: newContent,
          updatedAt: DateTime.now(),
        );
        await noteProvider.updateNote(updatedNote);
      } else {
        // 其他类型暂不支持
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '该类型笔记暂不支持插入',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onInverseSurface,
                ),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      // 插入成功，关闭一刻编辑页面
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '已放到笔记',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onInverseSurface,
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '插入失败: $e',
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



