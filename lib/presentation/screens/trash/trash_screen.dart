import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/presentation/widgets/note/note_list_item.dart';
import 'package:kimo2/presentation/widgets/note/note_action_menu.dart';
import 'package:kimo2/presentation/widgets/common/loading_indicator.dart';
import 'package:kimo2/presentation/widgets/common/empty_state.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/core/constants/note_types.dart';

/// 回收站页面
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('回收站'),
        actions: [
          Consumer<NoteProvider>(
            builder: (context, noteProvider, _) {
              final deletedNotes = noteProvider.notes
                  .where((note) => note.isDeleted)
                  .toList();
              
              if (deletedNotes.isEmpty) {
                return const SizedBox.shrink();
              }
              
              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (value) {
                  if (value == 'clear_all') {
                    _showClearAllDialog(context, noteProvider, deletedNotes);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'clear_all',
                    child: Row(
                      children: [
                        Icon(Icons.delete_forever_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('清空回收站'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<NoteProvider>(
        builder: (context, noteProvider, _) {
          if (noteProvider.isLoading) {
            return const Center(child: LoadingIndicator());
          }

          final deletedNotes = noteProvider.notes
              .where((note) => note.isDeleted)
              .toList();

          if (deletedNotes.isEmpty) {
            return const EmptyState(
              message: '回收站是空的',
              icon: Icons.delete_outline_rounded,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: deletedNotes.length,
            itemBuilder: (context, index) {
              final note = deletedNotes[index];
              return Dismissible(
                key: Key(note.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(
                    Icons.delete_forever_rounded,
                    color: Colors.white,
                  ),
                ),
                confirmDismiss: (direction) async {
                  return await _showPermanentDeleteDialog(context, noteProvider, note);
                },
                child: NoteListItem(
                  note: note,
                  onTap: () {
                    _showRestoreDialog(context, noteProvider, note);
                  },
                  onLongPress: (details) {
                    // 获取触摸位置
                    NoteActionMenu.show(
                      context,
                      note: note,
                      position: details.globalPosition,
                      // 回收站中不需要展开/折叠功能
                      isExpanded: null,
                      toggleExpand: null,
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showRestoreDialog(
    BuildContext context,
    NoteProvider noteProvider,
    Note note,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('恢复笔记'),
        content: const Text('确定要恢复这条笔记吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // TODO: 实现恢复笔记功能
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '恢复功能待实现',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: const Text('恢复'),
          ),
        ],
      ),
    );
  }

  Future<bool> _showPermanentDeleteDialog(
    BuildContext context,
    NoteProvider noteProvider,
    Note note,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('永久删除'),
        content: const Text('确定要永久删除这条笔记吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('永久删除'),
          ),
        ],
      ),
    );

    if (result == true) {
      try {
        await noteProvider.deleteNote(note.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '已永久删除',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onInverseSurface,
                ),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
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

    return result ?? false;
  }

  void _showClearAllDialog(
    BuildContext context,
    NoteProvider noteProvider,
    List<Note> notes,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清空回收站'),
        content: Text('确定要永久删除回收站中的 ${notes.length} 条笔记吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // TODO: 实现批量永久删除
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '批量删除功能待实现',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('清空'),
          ),
        ],
      ),
    );
  }

  void _showNoteMenu(
    BuildContext context,
    NoteProvider noteProvider,
    Note note,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.restore_rounded),
              title: const Text('恢复'),
              onTap: () {
                Navigator.pop(context);
                _showRestoreDialog(context, noteProvider, note);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever_rounded, color: Colors.red),
              title: const Text('永久删除', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showPermanentDeleteDialog(context, noteProvider, note);
              },
            ),
          ],
        ),
      ),
    );
  }
}

