import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/presentation/widgets/home/home_header.dart';
import 'package:kimo2/presentation/widgets/home/space_bar.dart';
import 'package:kimo2/presentation/widgets/home/search_bar.dart' as home_widgets;
import 'package:kimo2/presentation/widgets/home/note_list.dart';
import 'package:kimo2/presentation/widgets/home/bottom_input.dart';
import 'package:kimo2/presentation/screens/user/user_menu_screen.dart';
import 'package:kimo2/domain/providers/settings_provider.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 主页
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showSearchBar = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // 下拉时显示搜索栏
    final shouldShow = _scrollController.offset < -50;
    if (shouldShow != _showSearchBar) {
      setState(() {
        _showSearchBar = shouldShow;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // 键盘升起时不调整布局
      endDrawer: const UserMenuScreen(),
      body: Stack(
        children: [
          // 主要内容
          Column(
            children: [
              // 顶部栏
              const HomeHeader(),
              // 搜索栏（下拉时显示）
              if (_showSearchBar) const home_widgets.HomeSearchBar(),
              // 空间栏和新建按钮（同一行）
              Row(
                children: [
                  Flexible(
                    child: SpaceBar(),
                  ),
                  Consumer<SettingsProvider>(
                    builder: (context, settingsProvider, _) {
                      return _NewNoteButton(
                        onTap: () {
                          HapticUtils.lightImpact(context);
                          // 显示新建笔记菜单（选择笔记类型）
                          NewNoteMenu.show(context);
                        },
                      );
                    },
                  ),
                  const SizedBox(width: 20),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    // bottom: MediaQuery.of(context).padding.bottom + 80, // 为悬浮按钮留出空间
                    bottom: MediaQuery.of(context).padding.bottom, // 不留出空间
                  ),
                  child: NoteList(scrollController: _scrollController),
                ),
              ),
            ],
          ),
          // 悬浮的底部输入区
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomInput(),
          ),
        ],
      ),
    );
  }
}

/// 右上角新建按钮（放大、无背景色）
class _NewNoteButton extends StatelessWidget {
  final VoidCallback onTap;
  
  const _NewNoteButton({
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.transparent, // 无背景色
          ),
          child: Icon(
            Icons.add_rounded,
            size: 28,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
          ),
        ),
      ),
    );
  }
}


