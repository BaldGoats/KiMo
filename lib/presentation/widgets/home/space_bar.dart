import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/space_provider.dart';
import 'package:kimo2/domain/providers/settings_provider.dart';
import 'package:kimo2/core/constants/app_constants.dart';
import 'package:kimo2/presentation/widgets/home/space_selector_screen.dart';

/// 空间栏组件
class SpaceBar extends StatefulWidget {
  const SpaceBar({super.key});

  @override
  State<SpaceBar> createState() => _SpaceBarState();
}

class _SpaceBarState extends State<SpaceBar> {
  /// 从颜色代码获取颜色
  Color _getColorFromCode(String colorCode) {
    return Color(int.parse('FF$colorCode', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<SpaceProvider, SettingsProvider>(
      builder: (context, spaceProvider, settingsProvider, _) {
        final currentSpace = spaceProvider.currentSpace;
        
        // 确定竖线颜色
        Color indicatorColor;
        if (currentSpace == null) {
          // 默认"全部"空间使用主题氛围色
          final atmosphere = settingsProvider.settings.atmosphere;
          indicatorColor = _getColorFromCode(atmosphere);
        } else {
          // 用户创建的空间使用空间颜色
          indicatorColor = Color(currentSpace.color);
        }
        
        return GestureDetector(
          onTap: () {
            SpaceSelectorScreen.show(context);
          },
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                // 指示图标
                Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                    color: indicatorColor.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  currentSpace?.name ?? AppConstants.defaultSpaceName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

