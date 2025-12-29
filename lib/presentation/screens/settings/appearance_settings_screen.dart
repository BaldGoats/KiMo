import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/settings_provider.dart';
import 'package:kimo2/core/constants/app_constants.dart';

/// 外观设置页面
class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('外观设置'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          final settings = settingsProvider.settings;
          
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              // 主题模式
              _SettingsSection(
                title: '主题',
                children: [
                  RadioListTile<String>(
                    title: const Text('浅色'),
                    subtitle: const Text('使用浅色主题'),
                    value: '浅色',
                    groupValue: settings.themeMode,
                    onChanged: (value) {
                      if (value != null) {
                        settingsProvider.updateThemeMode(value);
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('深色'),
                    subtitle: const Text('使用深色主题'),
                    value: '深色',
                    groupValue: settings.themeMode,
                    onChanged: (value) {
                      if (value != null) {
                        settingsProvider.updateThemeMode(value);
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('自动'),
                    subtitle: const Text('跟随系统设置'),
                    value: '自动',
                    groupValue: settings.themeMode,
                    onChanged: (value) {
                      if (value != null) {
                        settingsProvider.updateThemeMode(value);
                      }
                    },
                  ),
                ],
              ),
              
              // 氛围
              _SettingsSection(
                title: '氛围',
                children: [
                  _AtmosphereOption(
                    name: '夜紫',
                    colorCode: '8b5cf6',
                    color: const Color(0xFF8b5cf6),
                    isSelected: settings.atmosphere == '8b5cf6',
                    onTap: () {
                      settingsProvider.updateAtmosphere('8b5cf6');
                    },
                  ),
                  _AtmosphereOption(
                    name: '静绿',
                    colorCode: '34d399',
                    color: const Color(0xFF34d399),
                    isSelected: settings.atmosphere == '34d399',
                    onTap: () {
                      settingsProvider.updateAtmosphere('34d399');
                    },
                  ),
                  _AtmosphereOption(
                    name: '深蓝',
                    colorCode: '3b82f6',
                    color: const Color(0xFF3b82f6),
                    isSelected: settings.atmosphere == '3b82f6',
                    onTap: () {
                      settingsProvider.updateAtmosphere('3b82f6');
                    },
                  ),
                  _AtmosphereOption(
                    name: '暖橙',
                    colorCode: 'f59e0b',
                    color: const Color(0xFFf59e0b),
                    isSelected: settings.atmosphere == 'f59e0b',
                    onTap: () {
                      settingsProvider.updateAtmosphere('f59e0b');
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

/// 氛围选项组件
class _AtmosphereOption extends StatelessWidget {
  final String name;
  final String colorCode;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _AtmosphereOption({
    required this.name,
    required this.colorCode,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              // 颜色圆点
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // 名称
              Expanded(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              // 选中标记
              if (isSelected)
                Icon(
                  Icons.check_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}








