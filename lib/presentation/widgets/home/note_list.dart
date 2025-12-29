import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/domain/providers/space_provider.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/core/utils/date_utils.dart';
import 'package:kimo2/presentation/widgets/note/note_list_item.dart';
import 'package:kimo2/presentation/widgets/note/note_date_header.dart';
import 'package:kimo2/presentation/widgets/note/note_action_menu.dart';
import 'package:kimo2/presentation/widgets/common/loading_indicator.dart';
import 'package:kimo2/presentation/widgets/common/empty_state.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/presentation/screens/note/moment_edit_screen.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 笔记列表组件
class NoteList extends StatefulWidget {
  final ScrollController? scrollController;
  
  const NoteList({
    super.key,
    this.scrollController,
  });

  @override
  State<NoteList> createState() => _NoteListState();
}

class _NoteListState extends State<NoteList> {
  // 记录每个笔记的展开/折叠状态
  final Map<String, bool> _noteExpandedStates = {};
  
  /// 检查笔记是否展开
  bool isNoteExpanded(String noteId) {
    return _noteExpandedStates[noteId] ?? true; // 默认展开
  }
  
  /// 切换笔记的展开/折叠状态
  void toggleNoteExpand(String noteId) {
    setState(() {
      _noteExpandedStates[noteId] = !isNoteExpanded(noteId);
    });
  }
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final noteProvider = context.read<NoteProvider>();
      final spaceProvider = context.read<SpaceProvider>();
      // 根据当前空间加载笔记
      final spaceId = spaceProvider.currentSpace?.id;
      noteProvider.loadNotes(spaceId: spaceId);
    });
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 监听空间变化，重新加载笔记（延迟到build完成后）
    final spaceProvider = context.watch<SpaceProvider>();
    final noteProvider = context.read<NoteProvider>();
    final spaceId = spaceProvider.currentSpace?.id;
    // 当空间变化时，重新加载对应空间的笔记
    if (noteProvider.currentSpaceId != spaceId) {
      // 使用 addPostFrameCallback 避免在 build 期间调用 setState
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          noteProvider.setCurrentSpace(spaceId);
          // 重新加载笔记（根据spaceId筛选）
          // spaceId为null表示"全部"空间，显示所有笔记
          noteProvider.loadNotes(spaceId: spaceId);
        }
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Consumer<NoteProvider>(
      builder: (context, noteProvider, _) {
        if (noteProvider.isLoading) {
          return const Center(child: LoadingIndicator());
        }
        
        if (noteProvider.error != null) {
          return Center(
            child: Text('错误: ${noteProvider.error}'),
          );
        }
        
        final notes = noteProvider.notes;
        
        if (notes.isEmpty) {
          return const EmptyState(
            message: '还没有笔记\n',
            icon: Icons.note_add,
          );
        }
        
        // 按日期分组笔记
        final groupedNotes = _groupNotesByDate(notes);
        final entries = groupedNotes.entries.toList();
        
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 80),
          controller: widget.scrollController,
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            final date = entry.key;
            final dateNotes = entry.value;
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NoteDateHeader(date: date),
                ...dateNotes.map((note) {
                  // 获取该笔记的展开状态（默认为展开）
                  final isExpanded = _noteExpandedStates[note.id] ?? true;
                  
                  return NoteListItem(
                    note: note,
                    isExpanded: isExpanded,
                    onTap: () {
                      // 点击笔记直接跳转到编辑页面，不切换展开/折叠状态
                      _navigateToNoteEdit(context, note);
                    },
                    onLongPress: (details) {
                      // 长按时震动
                      HapticUtils.lightImpact(context);
                      // 直接使用全局位置
                      NoteActionMenu.show(
                        context,
                        note: note,
                        position: details.globalPosition,
                        isExpanded: (noteId) => isNoteExpanded(noteId),
                        toggleExpand: (noteId) => toggleNoteExpand(noteId),
                      );
                    },
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }
  
  /// 按日期分组笔记
  Map<DateTime, List<Note>> _groupNotesByDate(List<Note> notes) {
    final grouped = <DateTime, List<Note>>{};
    
    for (final note in notes) {
      final date = DateTime(
        note.createdAt.year,
        note.createdAt.month,
        note.createdAt.day,
      );
      
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      
      grouped[date]!.add(note);
    }
    
    // 按日期倒序排序
    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    
    return Map.fromEntries(sortedEntries);
  }
  
  /// 跳转到笔记编辑页面
  void _navigateToNoteEdit(BuildContext context, Note note) {
    // 打开笔记时震动
    HapticUtils.lightImpact(context);
    
    if (note.type == NoteType.moment) {
      // 一刻使用showModalBottomSheet在当前页面弹出
      MomentEditScreen.show(context, noteId: note.id);
    } else {
      String route;
      if (note.type == NoteType.record) {
        route = RouteNames.recordEdit;
      } else if (note.type == NoteType.expression) {
        // TODO: 根据子类型判断
        route = RouteNames.articleEdit;
      } else if (note.type == NoteType.anniversary) {
        route = RouteNames.anniversaryEdit;
      } else {
        route = RouteNames.momentEdit; // 默认
      }
      
      Navigator.pushNamed(
        context,
        route,
        arguments: note.id,
      );
    }
  }
  
}

