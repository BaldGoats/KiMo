import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/domain/providers/user_provider.dart';
import 'package:kimo2/data/models/user.dart';
import 'package:kimo2/core/constants/app_constants.dart';

/// 用户个人资料页面
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nicknameController = TextEditingController();
  final _bioController = TextEditingController();
  final _mbtiController = TextEditingController();
  bool _isEditing = false;

  // MBTI类型列表
  final List<String> _mbtiTypes = [
    'INTJ', 'INTP', 'ENTJ', 'ENTP',
    'INFJ', 'INFP', 'ENFJ', 'ENFP',
    'ISTJ', 'ISFJ', 'ESTJ', 'ESFJ',
    'ISTP', 'ISFP', 'ESTP', 'ESFP',
  ];

  @override
  void initState() {
    super.initState();
    final userProvider = context.read<UserProvider>();
    final user = userProvider.user;
    if (user != null) {
      _nicknameController.text = user.nickname;
      _bioController.text = user.bio ?? AppConstants.defaultUserBio;
      _mbtiController.text = user.mbti ?? '';
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _bioController.dispose();
    _mbtiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的账户'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            )
          else
            TextButton(
              onPressed: _saveProfile,
              child: const Text('保存'),
            ),
        ],
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          final user = userProvider.user;
          
          if (user == null) {
            return const Center(
              child: Text('请先登录'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // 头像区域
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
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
                                    fontSize: 40,
                                    color: Theme.of(context).colorScheme.onPrimary,
                                  ),
                                )
                              : null,
                        ),
                        if (_isEditing)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.camera_alt_rounded, size: 20),
                                color: Theme.of(context).colorScheme.onPrimary,
                                onPressed: () {
                                  // TODO: 实现头像上传
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '头像上传功能待实现',
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.onInverseSurface,
                                        ),
                                      ),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (!_isEditing)
                      Text(
                        user.nickname,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              // 昵称
              TextField(
                controller: _nicknameController,
                enabled: _isEditing,
                decoration: InputDecoration(
                  labelText: '昵称',
                  prefixIcon: const Icon(Icons.person_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // 手机号（只读）
              TextField(
                enabled: false,
                controller: TextEditingController(text: user.phone ?? '未绑定'),
                decoration: InputDecoration(
                  labelText: '手机号',
                  prefixIcon: const Icon(Icons.phone_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // MBTI选择（使用自定义弹窗）
              InkWell(
                onTap: _isEditing ? () => _showMBTIPicker(context) : null,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'MBTI',
                    hintText: _mbtiController.text.isEmpty 
                        ? '选择你的MBTI类型' 
                        : _mbtiController.text,
                    prefixIcon: const Icon(Icons.psychology_rounded),
                    suffixIcon: _isEditing ? const Icon(Icons.arrow_drop_down_rounded) : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabled: _isEditing,
                  ),
                  child: Text(
                    _mbtiController.text.isEmpty 
                        ? '' 
                        : _mbtiController.text,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // 个人简介
              TextField(
                controller: _bioController,
                enabled: _isEditing,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: '个人简介',
                  prefixIcon: const Icon(Icons.description_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // 其他操作
              if (!_isEditing) ...[
                ListTile(
                  leading: const Icon(Icons.lock_rounded),
                  title: const Text('修改密码'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    _showChangePasswordDialog(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.phone_rounded),
                  title: const Text('绑定手机号'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    // TODO: 实现手机号绑定
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '手机号绑定功能待实现',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _saveProfile() async {
    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.user;
    
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(
      nickname: _nicknameController.text.trim(),
      bio: _bioController.text.trim(),
      mbti: _mbtiController.text.isEmpty ? null : _mbtiController.text,
      updatedAt: DateTime.now(),
    );

    try {
      await userProvider.updateUser(updatedUser);
      setState(() {
        _isEditing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '保存成功',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '保存失败: $e',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('修改密码'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: '原密码',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: '新密码',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: '确认新密码',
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
              // TODO: 实现修改密码
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '修改密码功能待实现',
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

  /// 显示MBTI选择弹窗
  void _showMBTIPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 300, maxHeight: 400),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '选择MBTI类型',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // "不选择"选项
              InkWell(
                onTap: () {
                  setState(() {
                    _mbtiController.text = '';
                  });
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: _mbtiController.text.isEmpty
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: _mbtiController.text.isEmpty
                            ? Theme.of(context).colorScheme.onPrimaryContainer
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '不选择',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _mbtiController.text.isEmpty
                              ? Theme.of(context).colorScheme.onPrimaryContainer
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // MBTI选项列表
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: _mbtiTypes.map((mbti) {
                      final isSelected = _mbtiController.text == mbti;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _mbtiController.text = mbti;
                          });
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            mbti,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.onPrimaryContainer
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

