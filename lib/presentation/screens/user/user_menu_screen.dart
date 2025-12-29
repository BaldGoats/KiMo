import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/user_provider.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/core/constants/app_constants.dart';

/// 用户菜单页面
class UserMenuScreen extends StatelessWidget {
  const UserMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final user = userProvider.user;
        final isAuthenticated = userProvider.isAuthenticated;
        
        return Drawer(
          child: Column(
            children: [
              // 账户状态区
              Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  bottom: 20,
                  left: 20,
                  right: 20,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
                child: Column(
                  children: [
                    if (isAuthenticated && user != null) ...[
                      // 已登录状态
                      CircleAvatar(
                        radius: 40,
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
                                  fontSize: 32,
                                  color: Theme.of(context).colorScheme.onPrimary,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.nickname,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.bio ?? AppConstants.defaultUserBio,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer
                              .withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[
                      // 未登录状态 - 显示登录按钮
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, RouteNames.login);
                          },
                          child: const Text(
                            '登录',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // 菜单项
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // 我的账户（已登录）或登录按钮（未登录）
                    if (isAuthenticated)
                      ListTile(
                        leading: const Icon(Icons.person_rounded),
                        title: const Text('我的账户'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, RouteNames.profile);
                        },
                      )
                    else
                      ListTile(
                        leading: const Icon(Icons.login_rounded),
                        title: const Text('登录'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, RouteNames.login);
                        },
                      ),
                    // 设置（所有人都能看到）
                    ListTile(
                      leading: const Icon(Icons.settings_rounded),
                      title: const Text('设置'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, RouteNames.settings);
                      },
                    ),
                    // 查看回收站（所有人都能看到）
                    ListTile(
                      leading: const Icon(Icons.delete_outline_rounded),
                      title: const Text('查看回收站'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, RouteNames.trash);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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

