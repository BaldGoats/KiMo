import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/settings_provider.dart';

/// AI设置页面
class AISettingsScreen extends StatelessWidget {
  const AISettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI功能管理'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          final settings = settingsProvider.settings;
          
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              // AI总开关
              _SettingsSection(
                title: 'AI建议',
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.smart_toy_rounded),
                    title: const Text('AI建议开关'),
                    subtitle: const Text('关闭后所有AI功能不触发'),
                    value: settings.aiSuggestionsEnabled,
                    onChanged: (value) {
                      settingsProvider.updateAISettings(
                        aiSuggestionsEnabled: value,
                      );
                    },
                  ),
                ],
              ),
              
              // AI子功能（仅在总开关开启时显示）
              if (settings.aiSuggestionsEnabled) ...[
                _SettingsSection(
                  title: 'AI功能',
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.volume_down_rounded),
                      title: const Text('低声建议者'),
                      subtitle: const Text('在用户长时间停留时提供建议'),
                      value: settings.lowVoiceSuggestion,
                      onChanged: (value) {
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
                        settingsProvider.updateAISettings(
                          inspirationEcho: value,
                        );
                      },
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.music_note_rounded),
                      title: const Text('和弦建议'),
                      subtitle: const Text('在简谱编辑时提供和弦建议'),
                      value: settings.chordSuggestion,
                      onChanged: (value) {
                        settingsProvider.updateAISettings(
                          chordSuggestion: value,
                        );
                      },
                    ),
                  ],
                ),
              ],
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








