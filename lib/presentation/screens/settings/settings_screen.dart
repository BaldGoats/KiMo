import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/settings_provider.dart';
import 'package:kimo2/domain/providers/user_provider.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/core/constants/app_constants.dart';
import 'package:kimo2/core/constants/note_types.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 设置页面
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          final settings = settingsProvider.settings;
          
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              // 外观设置
              _SettingsSection(
                title: '外观设置',
                children: [
                  ListTile(
                    leading: const Icon(Icons.palette_rounded),
                    title: const Text('主题'),
                    subtitle: Text(settings.themeMode),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.pushNamed(context, RouteNames.appearanceSettings);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.text_fields_rounded),
                    title: const Text('字体大小'),
                    subtitle: Text(settings.fontSize),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      _showFontSizeDialog(context, settingsProvider);
                    },
                  ),
                ],
              ),
              // 新建偏好
              _SettingsSection(
                title: '新建偏好',
                children: [
                  ListTile(
                    leading: const Icon(Icons.note_add_rounded),
                    title: const Text('默认新建类型'),
                    subtitle: Text(settings.defaultNoteType.displayName),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      _showDefaultNoteTypeDialog(context, settingsProvider);
                    },
                  ),
                ],
              ),
              // 交互设置
              _SettingsSection(
                title: '交互设置',
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.vibration_rounded),
                    title: const Text('震动反馈'),
                    subtitle: const Text('开启后操作时会有轻微震动'),
                    value: settings.hapticFeedbackEnabled,
                    onChanged: (value) {
                      HapticUtils.lightImpact(context);
                      settingsProvider.updateHapticFeedback(value);
                    },
                  ),
                ],
              ),
              // AI功能管理
              _SettingsSection(
                title: 'AI功能管理',
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.smart_toy_rounded),
                    title: const Text('AI建议开关'),
                    subtitle: const Text('关闭后所有AI功能不触发'),
                    value: settings.aiSuggestionsEnabled,
                    onChanged: (value) {
                      HapticUtils.lightImpact(context);
                      settingsProvider.updateAISettings(
                        aiSuggestionsEnabled: value,
                      );
                    },
                  ),
                  if (settings.aiSuggestionsEnabled) ...[
                    SwitchListTile(
                      secondary: const Icon(Icons.volume_down_rounded),
                      title: const Text('低声建议者'),
                      subtitle: const Text('在用户长时间停留时提供建议'),
                      value: settings.lowVoiceSuggestion,
                      onChanged: (value) {
                        HapticUtils.lightImpact(context);
                        settingsProvider.updateAISettings(
                          lowVoiceSuggestion: value,
                        );
                      },
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.auto_awesome_rounded),
                      title: const Text('灵感回声'),
                      subtitle: const Text('智能关联历史相似内容'),
                      value: settings.inspirationEcho,
                      onChanged: (value) {
                        HapticUtils.lightImpact(context);
                        settingsProvider.updateAISettings(
                          inspirationEcho: value,
                        );
                      },
                    ),
                  ],
                ],
              ),
              // 数据与隐私
              _SettingsSection(
                title: '数据与隐私',
                children: [
                  ListTile(
                    leading: const Icon(Icons.backup_rounded),
                    title: const Text('备份频率'),
                    subtitle: Text(settings.backupFrequency),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      _showBackupFrequencyDialog(context, settingsProvider);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.download_rounded),
                    title: const Text('导出数据'),
                    subtitle: const Text('导出所有笔记为JSON'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      // TODO: 实现导出功能
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_sweep_rounded),
                    title: const Text('清除缓存'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      _showClearCacheDialog(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_rounded),
                    title: const Text('隐私政策'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      // TODO: 显示隐私政策
                    },
                  ),
                ],
              ),
              // 我的账号（仅已登录用户显示）
              Consumer<UserProvider>(
                builder: (context, userProvider, _) {
                  if (userProvider.isAuthenticated) {
                    return _SettingsSection(
                      title: '我的账号',
                      children: [
                        ListTile(
                          leading: const Icon(Icons.person_rounded),
                          title: const Text('个人信息'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.pushNamed(context, RouteNames.profile);
                          },
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              // 更多（仅已登录用户显示）
              Consumer<UserProvider>(
                builder: (context, userProvider, _) {
                  if (userProvider.isAuthenticated) {
                    return _SettingsSection(
                      title: '更多',
                      children: [
                        ListTile(
                          leading: const Icon(Icons.logout_rounded, color: Colors.red),
                          title: const Text('退出登录', style: TextStyle(color: Colors.red)),
                          onTap: () {
                            _showLogoutConfirm(context, userProvider);
                          },
                        ),
                        ExpansionTile(
                          leading: const Icon(Icons.more_vert_rounded),
                          title: const Text('账户管理'),
                          children: [
                            ListTile(
                              leading: const Icon(Icons.person_remove_rounded, color: Colors.red),
                              title: const Text('注销账号', style: TextStyle(color: Colors.red)),
                              onTap: () {
                                _showDeleteAccountDialog(context, userProvider);
                              },
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          );
        },
      ),
    );
  }
  
  /// 显示字体大小对话框
  void _showFontSizeDialog(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('字体大小'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.fontSizes.map((size) {
            final isSelected = provider.settings.fontSize == size;
            return RadioListTile<String>(
              title: Text(size),
              value: size,
              groupValue: provider.settings.fontSize,
              onChanged: (value) {
                if (value != null) {
                  provider.updateFontSize(value);
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }
  
  /// 显示默认笔记类型对话框
  void _showDefaultNoteTypeDialog(BuildContext context, SettingsProvider provider) {
    // 定义选项列表：一刻、记录、文字、声音、影像、日子、收支
    final options = [
      {'label': '一刻', 'type': NoteType.moment},
      {'label': '记录', 'type': NoteType.record},
      {'label': '文字', 'type': NoteType.expression}, // 表达类型，默认文字
      {'label': '声音', 'type': NoteType.expression}, // 表达类型，声音子类型
      {'label': '影像', 'type': NoteType.expression}, // 表达类型，影像子类型
      {'label': '日子', 'type': NoteType.anniversary},
      {'label': '收支', 'type': NoteType.record}, // 收支暂时映射到记录类型
    ];
    
    // 获取当前选中的选项（根据NoteType匹配）
    String? currentSelection;
    final currentType = provider.settings.defaultNoteType;
    for (final option in options) {
      if (option['type'] == currentType) {
        currentSelection = option['label'] as String;
        break;
      }
    }
    // 如果没有匹配的，默认选择第一个
    currentSelection ??= options.first['label'] as String;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新建默认类型'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((option) {
            final label = option['label'] as String;
            final type = option['type'] as NoteType;
            final isSelected = currentSelection == label;
            return RadioListTile<String>(
              title: Text(label),
              value: label,
              groupValue: currentSelection,
              onChanged: (value) {
                if (value != null) {
                  provider.updateDefaultNoteType(type);
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }
  
  
  /// 显示备份频率对话框
  void _showBackupFrequencyDialog(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('备份频率'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.backupFrequencies.map((frequency) {
            return RadioListTile<String>(
              title: Text(frequency),
              value: frequency,
              groupValue: provider.settings.backupFrequency,
              onChanged: (value) {
                if (value != null) {
                  provider.updateSettings(
                    provider.settings.copyWith(backupFrequency: value),
                  );
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }
  
  /// 显示清除缓存对话框
  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除缓存'),
        content: const Text('确定要清除所有缓存吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              // TODO: 实现清除缓存
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '缓存已清除',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }
  
  /// 显示退出登录确认对话框
  void _showLogoutConfirm(BuildContext context, UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await userProvider.logout();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '已退出登录',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                      ),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }

  /// 显示注销账号对话框
  void _showDeleteAccountDialog(BuildContext context, UserProvider userProvider) {
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('注销账号'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('注销账号后，您的所有数据将被删除，此操作不可恢复。'),
            const SizedBox(height: 16),
            const Text('注意：30天内可撤销注销。'),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: '请输入密码确认',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              // TODO: 实现注销账号功能
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '注销账号功能待实现',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('确认注销'),
          ),
        ],
      ),
    );
  }
}

/// 设置分组组件
class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  
  const _SettingsSection({
    required this.title,
    required this.children,
  });
  
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...children,
        const SizedBox(height: 8),
      ],
    );
  }
}

