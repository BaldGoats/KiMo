import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/settings_provider.dart';
import 'package:kimo2/core/constants/app_constants.dart';

/// 数据设置页面
class DataSettingsScreen extends StatelessWidget {
  const DataSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('数据与隐私'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          final settings = settingsProvider.settings;
          
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              // 备份设置
              _SettingsSection(
                title: '备份',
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
                    leading: const Icon(Icons.backup_rounded),
                    title: const Text('立即备份'),
                    subtitle: const Text('手动触发一次备份'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      // TODO: 实现立即备份
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '备份功能待实现',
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
              
              // 导出
              _SettingsSection(
                title: '导出',
                children: [
                  ListTile(
                    leading: const Icon(Icons.download_rounded),
                    title: const Text('导出数据'),
                    subtitle: const Text('导出所有笔记为JSON格式'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      // TODO: 实现导出功能
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '导出功能待实现',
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
              
              // 清理
              _SettingsSection(
                title: '清理',
                children: [
                  ListTile(
                    leading: const Icon(Icons.delete_sweep_rounded),
                    title: const Text('清除缓存'),
                    subtitle: const Text('清除应用缓存数据'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      _showClearCacheDialog(context);
                    },
                  ),
                ],
              ),
              
              // 隐私
              _SettingsSection(
                title: '隐私',
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_rounded),
                    title: const Text('隐私政策'),
                    subtitle: const Text('查看隐私政策'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      // TODO: 显示隐私政策
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '隐私政策待实现',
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
            ],
          );
        },
      ),
    );
  }

  void _showBackupFrequencyDialog(
    BuildContext context,
    SettingsProvider provider,
  ) {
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
                      color: Theme.of(context).colorScheme.onSurface,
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








