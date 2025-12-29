import 'package:flutter/material.dart';
import 'package:kimo2/data/models/note/note.dart';
import 'package:kimo2/data/models/note/record.dart';
import 'package:kimo2/data/models/note/article.dart';
import 'package:kimo2/data/models/note/anniversary.dart';
import 'package:kimo2/core/utils/date_utils.dart' as kimo_date_utils;
import 'package:kimo2/core/theme/colors.dart';
import 'package:kimo2/core/constants/note_types.dart';

/// 笔记列表项组件
class NoteListItem extends StatefulWidget {
  final Note note;
  final bool isExpanded; // 是否展开
  final VoidCallback onTap;
  final Function(LongPressStartDetails)? onLongPress;
  
  const NoteListItem({
    super.key,
    required this.note,
    this.isExpanded = false,
    required this.onTap,
    this.onLongPress,
  });
  
  @override
  State<NoteListItem> createState() => _NoteListItemState();
}

class _NoteListItemState extends State<NoteListItem> {
  @override
  Widget build(BuildContext context) {
    // 笔记默认无颜色（colorMark为0表示无颜色）
    final hasColor = widget.note.colorMark > 0 && 
        widget.note.colorMark <= AppColors.noteColors.length;
    final color = hasColor
        ? AppColors.noteColors[widget.note.colorMark - 1]
        : Colors.transparent;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          GestureDetector(
            onLongPressStart: widget.onLongPress,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(20),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withOpacity(0.3)
                            : Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: widget.isExpanded
                      ? _buildExpandedContent(context)
                      : _buildCollapsedContent(context),
                ),
              ),
            ),
          ),
          // 彩色小标记（纯色小短条，位于左上角）
          if (hasColor)
            Positioned(
              left: 16,
              top: 6,
              child: Container(
                width: 4,
                height: 24, // 小短条高度
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomRight: Radius.circular(2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
  
  /// 构建展开内容
  Widget _buildExpandedContent(BuildContext context) {
    switch (widget.note.type) {
      case NoteType.moment:
        return _buildMomentExpanded(context);
      case NoteType.record:
        return _buildRecordExpanded(context);
      case NoteType.expression:
        return _buildArticleExpanded(context);
      case NoteType.anniversary:
        return _buildAnniversaryExpanded(context);
      default:
        return _buildDefaultExpanded(context);
    }
  }
  
  /// 构建折叠内容
  Widget _buildCollapsedContent(BuildContext context) {
    switch (widget.note.type) {
      case NoteType.moment:
        return _buildMomentCollapsed(context);
      case NoteType.record:
        return _buildRecordCollapsed(context);
      case NoteType.expression:
        return _buildArticleCollapsed(context);
      case NoteType.anniversary:
        return _buildAnniversaryCollapsed(context);
      default:
        return _buildDefaultCollapsed(context);
    }
  }
  
  /// 一刻：折叠时类型标签与时间移至右侧；展开时像"记录"一样放在左下
  Widget _buildMomentCollapsed(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.note.previewContent,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              height: 1.5,
              letterSpacing: -0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        _buildBottomInfo(context),
      ],
    );
  }
  
  Widget _buildMomentExpanded(BuildContext context) {
    return SizedBox(
      width: double.infinity, // 确保宽度占满父容器
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 内容（一行）
          Text(
            widget.note.previewContent,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              height: 1.5,
              letterSpacing: -0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          // 底部信息（左下角）
          _buildBottomInfo(context),
        ],
      ),
    );
  }
  
  /// 记录：折叠时仅显示标题；展开时标题一行+预览至多两行
  Widget _buildRecordCollapsed(BuildContext context) {
    String title = '';
    if (widget.note is Record) {
      final record = widget.note as Record;
      title = record.previewContent; // 标题
    } else {
      title = widget.note.previewContent;
    }
    
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        _buildBottomInfo(context),
      ],
    );
  }
  
  Widget _buildRecordExpanded(BuildContext context) {
    String title = '';
    String preview = '';
    
    if (widget.note is Record) {
      final record = widget.note as Record;
      title = record.previewContent;
      preview = record.previewText;
    } else {
      title = widget.note.previewContent;
    }
    
    return SizedBox(
      width: double.infinity, // 确保宽度占满父容器
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题（一行）
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          // 预览（至多两行）
          if (preview.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              preview,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                height: 1.5,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.7),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 8),
          _buildBottomInfo(context),
        ],
      ),
    );
  }
  
  /// 文章：折叠时标题一行；展开时标题一行+预览至多两行
  Widget _buildArticleCollapsed(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.note.previewContent,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        _buildBottomInfo(context),
      ],
    );
  }
  
  Widget _buildArticleExpanded(BuildContext context) {
    String title = widget.note.previewContent;
    String preview = '';
    
    if (widget.note is Article) {
      final article = widget.note as Article;
      // 提取预览内容（去除标题后的内容）
      if (article.title != null && article.title!.isNotEmpty) {
        // 有title，content就是预览
        preview = _extractPlainText(article.content);
      } else {
        // 如果没有title，第一行是标题，剩余是预览
        final lines = article.content.split('\n');
        if (lines.length > 1) {
          preview = _extractPlainText(lines.sublist(1).join('\n'));
        }
      }
    }
    
    return SizedBox(
      width: double.infinity, // 确保宽度占满父容器
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题（一行）
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          // 预览（至多两行）
          if (preview.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              preview,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                height: 1.5,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.7),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 8),
          _buildBottomInfo(context),
        ],
      ),
    );
  }
  
  /// 纪念日：折叠时左侧标题，右侧天数；展开时天数放大在正中央
  Widget _buildAnniversaryCollapsed(BuildContext context) {
    String title = widget.note.previewContent;
    int days = 0;
    
    if (widget.note is Anniversary) {
      final anniversary = widget.note as Anniversary;
      days = anniversary.getDaysUntil();
    }
    
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              height: 1.5,
              letterSpacing: -0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$days天',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        _buildBottomInfo(context),
      ],
    );
  }
  
  Widget _buildAnniversaryExpanded(BuildContext context) {
    String title = widget.note.previewContent;
    int days = 0;
    
    if (widget.note is Anniversary) {
      final anniversary = widget.note as Anniversary;
      days = anniversary.getDaysUntil();
    }
    
    return SizedBox(
      width: double.infinity, // 确保宽度占满父容器
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 天数放大显示在正中央
          Text(
            '$days',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '天',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 20,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          _buildBottomInfo(context),
        ],
      ),
    );
  }
  
  /// 默认展开内容
  Widget _buildDefaultExpanded(BuildContext context) {
    return SizedBox(
      width: double.infinity, // 确保宽度占满父容器
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.note.previewContent,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              height: 1.5,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 12),
          _buildBottomInfo(context),
        ],
      ),
    );
  }
  
  /// 默认折叠内容
  Widget _buildDefaultCollapsed(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.note.previewContent,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              height: 1.5,
              letterSpacing: -0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        _buildBottomInfo(context),
      ],
    );
  }
  
  
  /// 提取纯文本（去除Markdown标记）
  String _extractPlainText(String text) {
    return text
        .replaceAll(RegExp(r'#+\s*'), '') // 标题
        .replaceAll(RegExp(r'\*\*([^*]+)\*\*'), r'$1') // 加粗
        .replaceAll(RegExp(r'\*([^*]+)\*'), r'$1') // 斜体
        .replaceAll(RegExp(r'!\[([^\]]*)\]\([^\)]+\)'), '') // 图片
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^\)]+\)'), r'$1') // 链接
        .replaceAll(RegExp(r'\[REF:([^\]]+)\]'), '') // 引用
        .trim();
  }
  
  /// 构建底部信息栏
  Widget _buildBottomInfo(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 置顶图标（如果有）
        if (widget.note.isPinned)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.push_pin_rounded,
              size: 14,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        if (widget.note.isPinned) const SizedBox(width: 6),
        // 类型和时间（右下角）
        Text(
          widget.note.type.displayName,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withOpacity(0.6),
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),
        // 折叠时不显示时间
        if (widget.isExpanded) ...[
          const SizedBox(width: 6),
          Text(
            '·',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withOpacity(0.4),
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            kimo_date_utils.DateUtils.formatTime(widget.note.createdAt),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withOpacity(0.5),
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}
