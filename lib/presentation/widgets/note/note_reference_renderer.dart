import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/presentation/widgets/note/note_reference_block.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/presentation/screens/note/moment_edit_screen.dart';

/// 笔记引用渲染器（用于在编辑器中渲染引用链接）
class NoteReferenceRenderer {
  /// 解析文本中的引用链接并渲染为引用块
  /// 格式: [REF:noteId]
  static List<Widget> parseAndRender(
    BuildContext context,
    String text,
    TextEditingController controller,
  ) {
    final regex = RegExp(r'\[REF:([^\]]+)\]');
    final matches = regex.allMatches(text);
    
    if (matches.isEmpty) {
      // 没有引用，返回普通文本
      return [Text(text)];
    }
    
    final widgets = <Widget>[];
    int lastEnd = 0;
    
    for (final match in matches) {
      // 添加引用前的文本
      if (match.start > lastEnd) {
        widgets.add(Text(text.substring(lastEnd, match.start)));
      }
      
      // 添加引用块
      final noteId = match.group(1)!;
      widgets.add(
        _ReferenceLinkWidget(
          noteId: noteId,
          onTap: () {
            _navigateToReferencedNote(context, noteId);
          },
        ),
      );
      
      lastEnd = match.end;
    }
    
    // 添加剩余的文本
    if (lastEnd < text.length) {
      widgets.add(Text(text.substring(lastEnd)));
    }
    
    return widgets;
  }
  
  /// 跳转到被引用的笔记
  static void _navigateToReferencedNote(BuildContext context, String noteId) {
    final noteProvider = context.read<NoteProvider>();
    noteProvider.getNoteById(noteId).then((note) {
      if (note != null && context.mounted) {
        if (note.type == NoteType.moment) {
          // 一刻使用Dialog在当前页面弹出
          MomentEditScreen.show(context, noteId: noteId);
        } else {
          String route;
          if (note.type == NoteType.record) {
            route = RouteNames.recordEdit;
          } else if (note.type == NoteType.expression) {
            route = RouteNames.articleEdit; // TODO: 根据子类型判断
          } else if (note.type == NoteType.anniversary) {
            route = RouteNames.anniversaryEdit;
          } else {
            route = RouteNames.momentEdit;
          }
          
          Navigator.pushNamed(context, route, arguments: noteId);
        }
      }
    });
  }
}

/// 引用链接组件（在编辑器中显示为可点击的引用块）
class _ReferenceLinkWidget extends StatelessWidget {
  final String noteId;
  final VoidCallback onTap;
  
  const _ReferenceLinkWidget({
    required this.noteId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Note?>(
      future: context.read<NoteProvider>().getNoteById(noteId),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null) {
          return NoteReferenceBlock(
            referencedNote: snapshot.data!,
            onTap: onTap,
          );
        }
        
        // 加载中或笔记不存在，显示占位符
        return Container(
          padding: const EdgeInsets.all(8),
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.link_rounded, size: 16),
              const SizedBox(width: 8),
              Text(
                '引用笔记...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}



