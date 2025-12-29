import 'package:flutter/material.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/core/constants/note_types.dart';

/// 笔记扩展菜单（从一刻扩展为其他类型）
class NoteExpandMenu extends StatelessWidget {
  final String sourceNoteId;
  final String sourceContent;
  
  const NoteExpandMenu({
    super.key,
    required this.sourceNoteId,
    required this.sourceContent,
  });

  /// 显示扩展菜单
  static void show(
    BuildContext context, {
    required String sourceNoteId,
    required String sourceContent,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => NoteExpandMenu(
        sourceNoteId: sourceNoteId,
        sourceContent: sourceContent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.only(
        top: 24,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题
          Text(
            '扩展为',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '将当前一刻扩展为其他类型的笔记',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          // 扩展选项
          _ExpandOption(
            icon: Icons.note_rounded,
            label: '记录',
            description: '扩展为富文本记录',
            onTap: () {
              Navigator.pop(context);
              _expandToRecord(context);
            },
          ),
          const SizedBox(height: 12),
          _ExpandOption(
            icon: Icons.article_rounded,
            label: '文字',
            description: '扩展为文字类型表达',
            onTap: () {
              Navigator.pop(context);
              _expandToArticle(context);
            },
          ),
          const SizedBox(height: 12),
          _ExpandOption(
            icon: Icons.music_note_rounded,
            label: '声音',
            description: '扩展为声音类型表达',
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '声音功能暂未开放',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _ExpandOption(
            icon: Icons.videocam_rounded,
            label: '影像',
            description: '扩展为影像类型表达',
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '影像功能暂未开放',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _expandToRecord(BuildContext context) {
    // TODO: 实现扩展为记录
    // 1. 创建新的Record笔记
    // 2. 在内容中添加"源于一刻：[原一刻内容预览]"
    // 3. 跳转到Record编辑页面
    Navigator.pushNamed(
      context,
      RouteNames.recordEdit,
      arguments: null, // 新建笔记
    );
  }

  void _expandToArticle(BuildContext context) {
    // TODO: 实现扩展为文章
    // 1. 创建新的Article笔记
    // 2. 在内容中添加"源于一刻：[原一刻内容预览]"
    // 3. 跳转到Article编辑页面
    Navigator.pushNamed(
      context,
      RouteNames.articleEdit,
      arguments: null, // 新建笔记
    );
  }

  void _expandToVideo(BuildContext context) {
    // TODO: 实现扩展为影像
    // 1. 创建新的影像笔记
    // 2. 在内容中添加"源于一刻：[原一刻内容预览]"
    // 3. 跳转到影像编辑页面
    // 暂未实现
  }
}

/// 扩展选项
class _ExpandOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;
  
  const _ExpandOption({
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

