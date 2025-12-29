import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/user_provider.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/core/constants/app_constants.dart';
import 'package:kimo2/presentation/widgets/auth/login_dialog.dart';

/// 用户菜单弹窗（在头像旁边弹出）
class UserMenuPopup {
  static void show(BuildContext context, Offset position) {
    final RenderBox? overlay = Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;
    
    final screenSize = MediaQuery.of(context).size;
    final menuWidth = 200.0; // 缩小宽度
    final menuHeight = _calculateMenuHeight(context);
    final padding = 16.0;
    
    // 计算弹窗位置（固定在屏幕右上角）
    double left = screenSize.width - menuWidth - padding;
    double top = MediaQuery.of(context).padding.top + padding;
    
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => Stack(
        children: [
          // 半透明背景
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                color: Colors.black.withOpacity(0.3),
              ),
            ),
          ),
          // 菜单内容
          Positioned(
            left: left,
            top: top,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: menuWidth,
                constraints: BoxConstraints(
                  maxHeight: screenSize.height - top - 16,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Consumer<UserProvider>(
                  builder: (context, userProvider, _) {
                    final user = userProvider.user;
                    final isAuthenticated = userProvider.isAuthenticated;
                    
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 账户状态区（透明背景+下边框）
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            border: Border(
                              bottom: BorderSide(
                                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Column(
                            children: [
                              if (isAuthenticated && user != null) ...[
                                // 已登录状态
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Theme.of(context).colorScheme.primary,
                                  backgroundImage: user.avatar != null
                                      ? NetworkImage(user.avatar!)
                                      : null,
                                  child: user.avatar == null
                                      ? Text(
                                          user.nickname.isNotEmpty
                                              ? user.nickname[0].toUpperCase()
                                              : 'U',
                                          style: TextStyle(
                                            fontSize: 24,
                                            color: Theme.of(context).colorScheme.onPrimary,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  user.nickname,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user.bio ?? AppConstants.defaultUserBio,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer
                                        .withOpacity(0.7),
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ] else ...[
                                // 未登录状态 - 显示登录按钮
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    LoginDialog.show(context);
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    '登录',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        // 菜单项
                        _MenuTile(
                          icon: Icons.settings_rounded,
                          title: '设置',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, RouteNames.settings);
                          },
                        ),
                        _MenuTile(
                          icon: Icons.more_horiz_rounded,
                          title: '更多',
                          // margin: const EdgeInsets.only(bottom: 10),
                          onTap: () {
                            Navigator.pop(context);
                            _showMoreMenu(context);
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  /// 计算菜单高度
  static double _calculateMenuHeight(BuildContext context) {
    // 使用 Consumer 来获取 UserProvider，但这里只是估算高度
    // 实际高度由内容决定，使用固定值即可
    double baseHeight = 120; // 账户状态区
    baseHeight += 48 * 2; // 设置、更多
    baseHeight += 24; // 增加底部间距
    return baseHeight;
  }

  /// 显示更多菜单（回收站、账本、日程）
  static void _showMoreMenu(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _MoreMenuScreen(),
      ),
    );
  }
}

/// 更多菜单页面
class _MoreMenuScreen extends StatelessWidget {
  const _MoreMenuScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('更多'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded),
            title: const Text('回收站'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.pushNamed(context, RouteNames.trash);
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_rounded),
            title: const Text('账本'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // TODO: 实现账本页面
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '账本功能开发中...',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today_rounded),
            title: const Text('日程'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // TODO: 实现日程页面
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '日程功能开发中...',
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
}

/// 菜单项
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  
  const _MenuTile({
    required this.icon,
    required this.title,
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
              Icon(icon, size: 20),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

