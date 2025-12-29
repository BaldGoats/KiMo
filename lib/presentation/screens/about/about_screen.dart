import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/user_provider.dart';

/// 关于页面
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  static void show(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const AboutScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(-1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;

          var tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> with SingleTickerProviderStateMixin {
  bool _isArticleExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    // 柔和的淡入动画，稍微延后开始，使用更平滑的曲线
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.15, 0.85, curve: Curves.easeOutQuart),
    ));
    // 微妙的滑动效果，只保留纵向滑动，避免左边框裁切
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.9, curve: Curves.easeOutQuart),
    ));
    // 轻微的缩放效果，让展开更有层次
    _scaleAnimation = Tween<double>(
      begin: 0.96,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOutQuart),
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        // 尝试获取用户注册时间，如果没有则使用硬编码的日期
        final registerDate = userProvider.user?.createdAt ?? DateTime(2025, 10, 10);
        final now = DateTime.now();
        final daysSince = now.difference(registerDate).inDays;

        return Scaffold(
          body: SafeArea(
            child: GestureDetector(
              // 左滑关闭
              onHorizontalDragEnd: (details) {
                if (details.primaryVelocity != null && details.primaryVelocity! < -500) {
                  Navigator.of(context).pop();
                }
              },
              child: Column(
                children: [
                  // 可滚动区域：包含 KiMo、相遇、写在这里
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // KiMo 标题（居中）
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.2,
                            child: Center(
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
                                    fontSize: 48,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // 日期信息
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            child: Text(
                              '${registerDate.year}年${registerDate.month}月${registerDate.day}日，你与KiMo相遇\n今天是第${daysSince}天',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                height: 1.6,
                              ),
                            ),
                          ),
                          // 可折叠的文章
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // 标题（可点击折叠/展开）
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _isArticleExpanded = !_isArticleExpanded;
                                      if (_isArticleExpanded) {
                                        _animationController.forward();
                                      } else {
                                        _animationController.reverse();
                                      }
                                    });
                                  },
                                  child: Text(
                                    '写在这里',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                // 正文（可折叠）- 使用流畅柔美的动画组合
                                Center(
                                  child: ClipRect(
                                    clipBehavior: Clip.none,
                                    child: AnimatedSize(
                                      duration: const Duration(milliseconds: 800),
                                      curve: Curves.easeOutQuart,
                                      alignment: Alignment.topCenter,
                                      child: _isArticleExpanded
                                          ? FadeTransition(
                                              opacity: _fadeAnimation,
                                              child: SlideTransition(
                                                position: _slideAnimation,
                                                child: ScaleTransition(
                                                  scale: _scaleAnimation,
                                                  alignment: Alignment.topCenter,
                                                  child: Padding(
                                                    padding: const EdgeInsets.only(top: 16),
                                                    child: ConstrainedBox(
                                                      constraints: const BoxConstraints(maxWidth: 600),
                                                      child: Text(
                                                        // '有些东西，只有在当下才会活着。\n\n'
                                                        '\n'
                                                        '有一个人，在某个时间，\n'
                                                        // '忽然想把这一刻留下来。\n\n'
                                                        '忽然想把某一刻留下来。\n\n'
                                                        '生活，\n'
                                                        // '是一帧一帧的moment。\n'
                                                        '是一帧一帧的瞬间。\n'
                                                        // '在眼前\n'
                                                        // '悄悄发生，又悄悄消失；\n'
                                                        // '也在脑海\n'
                                                        // '停留在很久以前。\n\n'
                                                        '在眼前\n'
                                                            '也在脑海\n'
                                                            '悄悄发生，又悄悄消失。\n\n'
                                                        '于是\n'
                                                        '那个人开发了 KiMo，\n'
                                                        // '然后\n'
                                                        '写下了那一刻。\n\n'
                                                        '如果你愿意，\n'
                                                        '就把这里当成一个\n'
                                                        '可以随手放下时间的地方——\n\n'
                                                        '哪怕只是一句。\n'
                                                        '哪怕什么都没发生。',
                                                        textAlign: TextAlign.left,
                                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                          height: 1.8,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                          : const SizedBox(height: 0),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // 为底部文字留出空间
                          SizedBox(
                            height: MediaQuery.of(context).padding.bottom + 40,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Built since 2025（固定在底部）
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).padding.bottom + 16,
                      top: 16,
                    ),
                    child: Text(
                      'Built in 2025',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

