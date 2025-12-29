import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/user_provider.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/presentation/widgets/auth/login_dialog.dart';
import 'package:kimo2/presentation/widgets/user/user_menu_popup.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';
import 'package:kimo2/presentation/screens/about/about_screen.dart';
import 'package:kimo2/presentation/screens/search/search_screen.dart';

/// 主页顶部栏
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: MediaQuery.of(context).padding.top + 12,
            bottom: 16,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Logo - 现代化设计（可点击）
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticUtils.lightImpact(context);
                    AboutScreen.show(context);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                      ],
                    ).createShader(bounds),
                    child: const Text(
                      'KiMo',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              // 搜索按钮
              Builder(
                builder: (searchContext) => IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () {
                    HapticUtils.lightImpact(searchContext);
                    SearchScreen.show(searchContext);
                  },
                  tooltip: '搜索',
                ),
              ),
              // 用户头像按钮或登录按钮
              Builder(
                builder: (builderContext) {
                  if (userProvider.isAuthenticated && userProvider.user != null) {
                    // 已登录：显示头像
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          HapticUtils.lightImpact(builderContext);
                          // 获取头像位置
                          final RenderBox? box = builderContext.findRenderObject() as RenderBox?;
                          if (box != null) {
                            final position = box.localToGlobal(Offset.zero);
                            UserMenuPopup.show(builderContext, position);
                          }
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            backgroundImage: userProvider.user?.avatar != null
                                ? NetworkImage(userProvider.user!.avatar!)
                                : null,
                            child: userProvider.user?.avatar == null
                                ? Icon(
                                    Icons.person_rounded,
                                    size: 20,
                                    color: Theme.of(context).colorScheme.primary,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    );
                  } else {
                    // 未登录：显示登录按钮，点击后弹出菜单
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          HapticUtils.lightImpact(builderContext);
                          // 获取按钮位置
                          final RenderBox? box = builderContext.findRenderObject() as RenderBox?;
                          if (box != null) {
                            final position = box.localToGlobal(Offset.zero);
                            UserMenuPopup.show(builderContext, position);
                          }
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Text(
                            '登录',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

