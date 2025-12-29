import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/domain/providers/space_provider.dart';
import 'package:kimo2/data/models/note/article.dart';
import 'package:kimo2/presentation/widgets/editor/rich_text_toolbar.dart';
import 'package:kimo2/presentation/widgets/editor/toolbar_menus.dart';
import 'package:kimo2/presentation/widgets/note/note_reference_picker.dart';

/// 文章编辑页面
class ArticleEditScreen extends StatefulWidget {
  final String? noteId; // 如果为null，则是新建
  
  const ArticleEditScreen({
    super.key,
    this.noteId,
  });
  
  @override
  State<ArticleEditScreen> createState() => _ArticleEditScreenState();
}

class _ArticleEditScreenState extends State<ArticleEditScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String? _currentSpaceId;
  bool _isSaving = false;
  bool _showMetadata = false;
  String? _savedNoteId; // 保存已创建的笔记ID，避免重复创建
  
  @override
  void initState() {
    super.initState();
    _loadNote();
  }
  
  Timer? _autoSaveTimer;
  
  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    if (mounted) {
      _autoSave();
    }
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }
  
  /// 加载笔记
  Future<void> _loadNote() async {
    if (widget.noteId != null) {
      final noteProvider = context.read<NoteProvider>();
      final note = await noteProvider.getNoteById(widget.noteId!);
      if (note != null && note is Article) {
        _titleController.text = note.title ?? '';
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
        title: const Text('文章'),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () {
              _showMoreMenu();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 元数据栏（折叠式）
          _buildMetadataBar(),
          // 文章工具栏（目录生成、AI续写、篇幅建议）
          _buildArticleToolbar(),
          // 编辑区域
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // 标题输入
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      hintText: '文章标题...',
                      border: InputBorder.none,
                    ),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    onChanged: (_) => _scheduleAutoSave(),
                  ),
                  const SizedBox(height: 16),
                  // 内容输入
                  Expanded(
                    child: TextField(
                      controller: _contentController,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: const InputDecoration(
                        hintText: '开始写作...',
                        border: InputBorder.none,
                      ),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                        height: 1.6,
                      ),
                      onChanged: (_) => _scheduleAutoSave(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 富文本编辑工具栏
          RichTextToolbar(
            onInsertTap: () {
              _showInsertMenu(context);
            },
          ),
        ],
      ),
      ),
    );
  }
  
  /// 构建元数据栏
  Widget _buildMetadataBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: _showMetadata ? 120 : 48,
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                setState(() {
                  _showMetadata = !_showMetadata;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded),
                    const SizedBox(width: 12),
                    const Text('创作信息'),
                    const Spacer(),
                    Icon(
                      _showMetadata
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_showMetadata)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // TODO: 添加创作标签、作者、定价等字段
                    Text(
                      '创作信息编辑（待实现）',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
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
  
  /// 自动保存
  Future<void> _autoSave() async {
    if (_isSaving || !mounted) return;
    
    final content = _contentController.text.trim();
    if (content.isEmpty && widget.noteId == null && _savedNoteId == null) return;
    
    if (!mounted) return;
    if (!mounted) return;
    
    setState(() => _isSaving = true);
    
    try {
      if (!mounted) return;
      final noteProvider = context.read<NoteProvider>();
      
      if (widget.noteId != null || _savedNoteId != null) {
        final noteId = widget.noteId ?? _savedNoteId;
        final existingNote = await noteProvider.getNoteById(noteId!);
        if (existingNote != null && existingNote is Article) {
          final updatedNote = existingNote.copyWith(
            title: _titleController.text.trim().isEmpty
                ? null
                : _titleController.text.trim(),
            content: content,
            updatedAt: DateTime.now(),
          );
          await noteProvider.updateNote(updatedNote);
        }
      } else if (content.isNotEmpty) {
        String? spaceId = _currentSpaceId;
        if (spaceId == null) {
          final spaceProvider = context.read<SpaceProvider>();
          spaceId = spaceProvider.currentSpace?.id ?? 'default';
        }
        
        final newNote = Article(
          id: const Uuid().v4(),
          spaceId: spaceId,
          title: _titleController.text.trim().isEmpty
              ? null
              : _titleController.text.trim(),
          content: content,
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
  
  /// 构建文章工具栏
  Widget _buildArticleToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
          ),
        ),
      ),
      child: Row(
        children: [
          // 目录生成
          _ArticleToolbarButton(
            icon: Icons.list_rounded,
            label: '目录',
            onTap: () {
              // TODO: 自动根据标题生成目录
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '目录生成功能待实现',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          // AI续写
          _ArticleToolbarButton(
            icon: Icons.auto_awesome_rounded,
            label: 'AI续写',
            onTap: () {
              // TODO: AI续写功能
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'AI续写功能待实现',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          const Spacer(),
          // 篇幅建议
          Text(
            '建议字数: 1000-3000',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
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
              subtitle: const Text('从相册选择或拍照'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现图片选择
              },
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
                    final start = selection.start >= 0 && selection.start <= currentText.length 
                        ? selection.start 
                        : currentText.length;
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
                      offset: start + referenceLink.length,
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
                // 确保选择范围有效
                final start = selection.start >= 0 && selection.start <= currentText.length 
                    ? selection.start 
                    : currentText.length;
                final end = selection.end >= 0 && selection.end <= currentText.length 
                    ? selection.end 
                    : start;
                final newText = currentText.replaceRange(
                  start,
                  end,
                  dividerText,
                );
                _contentController.text = newText;
                _contentController.selection = TextSelection.collapsed(
                  offset: start + dividerText.length,
                );
              },
            ),
          ],
        ),
      ),
    );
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
              leading: const Icon(Icons.info_rounded),
              title: const Text('创作信息'),
              subtitle: const Text('编辑元数据'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _showMetadata = true;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.text_snippet_rounded),
              title: const Text('添加序言'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现添加序言
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '添加序言功能待实现',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                      ),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.list_rounded),
              title: const Text('管理目录'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现目录管理
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '目录管理功能待实现',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                      ),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.text_snippet_outlined),
              title: const Text('添加后记'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现添加后记
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '添加后记功能待实现',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                      ),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: const Text('分享'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现分享功能
              },
            ),
            ListTile(
              leading: const Icon(Icons.download_rounded),
              title: const Text('导出'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现导出功能
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_rounded),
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
        title: const Text('删除文章'),
        content: const Text('确定要删除这篇文章吗？'),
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
}

/// 文章工具栏按钮
class _ArticleToolbarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ArticleToolbarButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

