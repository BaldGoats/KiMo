import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/presentation/widgets/note/note_list_item.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/presentation/screens/note/moment_edit_screen.dart';

/// 笔记引用选择器（用于在编辑时插入其他笔记的引用）
class NoteReferencePicker extends StatelessWidget {
  final Function(Note) onReferenceSelected;
  
  const NoteReferencePicker({
    super.key,
    required this.onReferenceSelected,
  });

  /// 显示引用选择器
  static void show(
    BuildContext context, {
    required Function(Note) onReferenceSelected,
  }) {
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
        child: NoteReferencePicker(
          onReferenceSelected: onReferenceSelected,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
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
                '选择要引用的笔记',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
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
        // 搜索框
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: '搜索笔记...',
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onChanged: (query) {
              // TODO: 实现搜索功能
            },
          ),
        ),
        // 笔记列表
        Expanded(
          child: Consumer<NoteProvider>(
            builder: (context, noteProvider, _) {
              final notes = noteProvider.notes
                  .where((note) => !note.isDeleted)
                  .toList();
              
              if (notes.isEmpty) {
                return const Center(
                  child: Text('暂无笔记'),
                );
              }
              
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return Dismissible(
                    key: Key(note.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: Theme.of(context).colorScheme.primary,
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                      ),
                    ),
                    onDismissed: (direction) {
                      onReferenceSelected(note);
                      Navigator.pop(context);
                    },
                    child: NoteListItem(
                      note: note,
                      onTap: () {
                        onReferenceSelected(note);
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// 笔记引用块显示组件（在编辑器中显示）
class NoteReferenceBlock extends StatelessWidget {
  final Note referencedNote;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  
  const NoteReferenceBlock({
    super.key,
    required this.referencedNote,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {
        // 默认行为：打开原笔记
        if (referencedNote.type == NoteType.moment) {
          // 一刻使用Dialog在当前页面弹出
          MomentEditScreen.show(context, noteId: referencedNote.id);
        } else {
          Navigator.pushNamed(
            context,
            _getRouteForNote(referencedNote),
            arguments: referencedNote.id,
          );
        }
      },
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 分隔线
            Container(
              height: 1,
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
            const SizedBox(height: 12),
            // 笔记标题
            if (referencedNote.title != null)
              Text(
                referencedNote.title!,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 8),
            // 笔记预览
            Text(
              referencedNote.previewContent,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            // 分隔线
            Container(
              height: 1,
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ],
        ),
      ),
    );
  }

  String _getRouteForNote(Note note) {
    if (note.type == NoteType.moment) {
      return RouteNames.momentEdit;
    } else if (note.type == NoteType.record) {
      return RouteNames.recordEdit;
    } else if (note.type == NoteType.expression) {
      return RouteNames.articleEdit; // TODO: 根据子类型判断
    } else if (note.type == NoteType.anniversary) {
      return RouteNames.anniversaryEdit;
    }
    return RouteNames.momentEdit;
  }
}



