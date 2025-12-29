import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/domain/providers/settings_provider.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/presentation/screens/note/moment_edit_screen.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 底部输入区组件
class BottomInput extends StatelessWidget {
  const BottomInput({super.key});

  @override
  Widget build(BuildContext context) {
    // 使用 MediaQuery.removePadding 来移除键盘影响，固定底部位置
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: Container(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).padding.bottom + 16,
        ),
      decoration: const BoxDecoration(
        color: Colors.transparent, // 完全透明背景
      ),
      child: _MainInputField(),
      ),
    );
  }
}

/// 显示新建笔记菜单（选择笔记类型）
class NewNoteMenu {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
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
          children: [
            // 拖拽指示器
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              '新建笔记',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 28),
            _NoteTypeButton(
              icon: Icons.access_time,
              label: '一刻',
              noteType: NoteType.moment,
            ),
            const SizedBox(height: 12),
            _NoteTypeButton(
              icon: Icons.note,
              label: '记录',
              noteType: NoteType.record,
            ),
            const SizedBox(height: 12),
            _NoteTypeButton(
              icon: Icons.edit,
              label: '表达',
              noteType: NoteType.expression,
            ),
            const SizedBox(height: 12),
            _MoreButton(),
          ],
        ),
      ),
    );
  }
}

/// 笔记类型按钮
class _NoteTypeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final NoteType noteType;
  
  const _NoteTypeButton({
    required this.icon,
    required this.label,
    required this.noteType,
  });
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          HapticUtils.lightImpact(context);
          Navigator.pop(context);
          _navigateToNoteEdit(context, noteType);
        },
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
  
  /// 跳转到笔记编辑页面
  void _navigateToNoteEdit(BuildContext context, NoteType noteType) {
    if (noteType == NoteType.moment) {
      // 一刻使用showModalBottomSheet在当前页面弹出
      MomentEditScreen.show(context);
    } else {
      String route;
      switch (noteType) {
        case NoteType.record:
          route = RouteNames.recordEdit;
          break;
        case NoteType.expression:
          // 表达类型需要进一步选择（文章/简谱）
          _showExpressionSubMenu(context);
          return;
        case NoteType.anniversary:
          route = RouteNames.anniversaryEdit;
          break;
        default:
          route = RouteNames.momentEdit;
      }
      Navigator.pushNamed(context, route);
    }
  }
  
  /// 显示表达子菜单
  void _showExpressionSubMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '表达',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  HapticUtils.lightImpact(context);
                  Navigator.pop(context);
                  Navigator.pushNamed(context, RouteNames.articleEdit);
                },
                icon: const Icon(Icons.article),
                label: const Text('文字'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  HapticUtils.lightImpact(context);
                  Navigator.pop(context);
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
                icon: const Icon(Icons.music_note),
                label: const Text('声音'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  HapticUtils.lightImpact(context);
                  Navigator.pop(context);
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
                icon: const Icon(Icons.videocam_rounded),
                label: const Text('影像'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 更多按钮（包含日子、收支）
class _MoreButton extends StatelessWidget {
  const _MoreButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pop(context);
          _showMoreMenu(context);
        },
        icon: const Icon(Icons.more_horiz),
        label: const Text('更多'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  /// 显示更多菜单（日子、收支）
  void _showMoreMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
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
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              '更多',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, RouteNames.anniversaryEdit);
                },
                icon: const Icon(Icons.calendar_today),
                label: const Text('日子'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _showExpenseDialog(context);
                },
                icon: const Icon(Icons.account_balance_wallet),
                label: const Text('收支'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 显示收支对话框
  void _showExpenseDialog(BuildContext context) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    bool isIncome = true; // true为收入，false为支出
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('记录收支'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 收入/支出切换
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('收入'),
                        selected: isIncome,
                        onSelected: (selected) {
                          setState(() {
                            isIncome = selected;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('支出'),
                        selected: !isIncome,
                        onSelected: (selected) {
                          setState(() {
                            isIncome = !selected;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // 金额输入
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: '金额',
                    prefixIcon: const Icon(Icons.attach_money_rounded),
                    border: const OutlineInputBorder(),
                    prefixText: '¥ ',
                  ),
                ),
                const SizedBox(height: 16),
                // 备注
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: '备注（可选）',
                    prefixIcon: Icon(Icons.note_rounded),
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                // 进入账单按钮
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    // TODO: 跳转到账单笔记页面
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '账单功能开发中...',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onInverseSurface,
                          ),
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: const Icon(Icons.account_balance_wallet_rounded),
                  label: const Text('进入账单'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                final amount = amountController.text.trim();
                if (amount.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '请输入金额',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onInverseSurface,
                        ),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                  return;
                }
                // TODO: 保存收支记录到账单笔记
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '已记录${isIncome ? "收入" : "支出"}：¥$amount',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 主输入框（气泡形式）- 现在用于立即创建默认类型笔记
class _MainInputField extends StatelessWidget {
  const _MainInputField();
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, _) {
        final defaultNoteType = settingsProvider.settings.defaultNoteType;
        
        return Container(
          width: double.infinity, // 占据整个宽度
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: isDark
                ? Theme.of(context).colorScheme.surfaceContainerHighest
                : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(36), // 圆形气泡
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.6)
                    : Colors.black.withOpacity(0.25),
                blurRadius: 24,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.black.withOpacity(0.12),
                blurRadius: 12,
                spreadRadius: -1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: GestureDetector(
            onTap: () {
              HapticUtils.lightImpact(context);
              // 立即新建默认类型笔记
              _createDefaultNote(context, defaultNoteType);
            },
            child: Row(
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.6),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '此刻是……',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.5),
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  // 音频和图片图标
                  IconButton(
                    icon: Icon(
                      Icons.audiotrack_rounded,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.6),
                    ),
                    onPressed: () {
                      HapticUtils.lightImpact(context);
                      // TODO: 实现音频选择功能
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '音频选择功能待实现',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onInverseSurface,
                            ),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      Icons.image_rounded,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.6),
                    ),
                    onPressed: () {
                      HapticUtils.lightImpact(context);
                      // TODO: 实现图片选择功能，选择后创建新的"一刻"并保存
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '图片选择功能待实现',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onInverseSurface,
                            ),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
          ),
        );
      },
    );
  }
  
  /// 立即创建默认类型笔记
  void _createDefaultNote(BuildContext context, NoteType noteType) {
    if (noteType == NoteType.moment) {
      // 一刻使用Dialog在当前页面弹出
      MomentEditScreen.show(context);
    } else {
      String route;
      switch (noteType) {
        case NoteType.record:
          route = RouteNames.recordEdit;
          break;
        case NoteType.expression:
          route = RouteNames.articleEdit; // 默认文字
          break;
        case NoteType.anniversary:
          route = RouteNames.anniversaryEdit;
          break;
        default:
          route = RouteNames.momentEdit;
      }
      Navigator.pushNamed(context, route);
    }
  }
}

