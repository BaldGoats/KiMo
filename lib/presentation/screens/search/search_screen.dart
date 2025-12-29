import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/presentation/widgets/note/note_list_item.dart';
import 'package:kimo2/presentation/widgets/common/loading_indicator.dart';
import 'package:kimo2/presentation/widgets/common/empty_state.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/presentation/screens/note/moment_edit_screen.dart';

/// 搜索页面
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  /// 显示搜索对话框（从顶部滑入）
  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭搜索',
      barrierColor: Colors.black.withOpacity(0.3),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const SearchScreen();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, -1.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  List<Note> _searchResults = [];
  bool _isSearching = false;
  String? _lastQuery;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final dialogHeight = screenHeight * 0.65;
    
    return Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: double.infinity,
          height: dialogHeight,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // 标题栏
              Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 8,
                  bottom: 8,
                  left: 16,
                  right: 16,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.keyboard_arrow_up),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: '搜索内容...',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                        onChanged: (value) {
                          setState(() {}); // 更新清除按钮显示
                          _performSearch(value);
                        },
                        onSubmitted: (_) => _performSearch(_searchController.text),
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchResults = [];
                            _lastQuery = null;
                          });
                        },
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // 内容区域
              Expanded(
                child: _buildBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_lastQuery == null || _lastQuery!.isEmpty) {
      return const EmptyState(
        message: '',
        icon: Icons.search_rounded,
      );
    }

    if (_isSearching) {
      return const Center(child: LoadingIndicator());
    }

    if (_searchResults.isEmpty) {
      return EmptyState(
        message: '没有找到相关笔记',
        icon: Icons.search_off_rounded,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final note = _searchResults[index];
        return NoteListItem(
          note: note,
          onTap: () {
            _navigateToNoteEdit(context, note);
          },
        );
      },
    );
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _lastQuery = null;
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _lastQuery = query;
    });

    _doSearch(query.trim());
  }

  Future<void> _doSearch(String query) async {
    try {
      final noteProvider = Provider.of<NoteProvider>(context, listen: false);
      final results = await noteProvider.searchNotes(query);
      
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '搜索失败: $e',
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

  /// 跳转到笔记编辑页面
  void _navigateToNoteEdit(BuildContext context, Note note) {
    if (note.type == NoteType.moment) {
      // 一刻使用Dialog在当前页面弹出
      MomentEditScreen.show(context, noteId: note.id);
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

      Navigator.pushNamed(
        context,
        route,
        arguments: note.id,
      );
    }
  }
}

