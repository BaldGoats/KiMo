import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/domain/providers/space_provider.dart';
import 'package:kimo2/data/models/note/anniversary.dart';

/// 纪念日编辑页面
class AnniversaryEditScreen extends StatefulWidget {
  final String? noteId; // 如果为null，则是新建
  
  const AnniversaryEditScreen({
    super.key,
    this.noteId,
  });
  
  @override
  State<AnniversaryEditScreen> createState() => _AnniversaryEditScreenState();
}

class _AnniversaryEditScreenState extends State<AnniversaryEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isRepeating = false;
  int? _reminderDays;
  bool _reminderEnabled = false;
  String? _currentSpaceId;
  
  @override
  void initState() {
    super.initState();
    _loadNote();
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
  
  /// 加载笔记
  Future<void> _loadNote() async {
    if (widget.noteId != null) {
      final noteProvider = context.read<NoteProvider>();
      final note = await noteProvider.getNoteById(widget.noteId!);
      if (note != null && note is Anniversary) {
        _nameController.text = note.name;
        _selectedDate = note.date;
        _isRepeating = note.isRepeating;
        _reminderDays = note.reminderDays;
        _reminderEnabled = note.reminderEnabled;
        _currentSpaceId = note.spaceId;
      }
    } else {
      final spaceProvider = context.read<SpaceProvider>();
      _currentSpaceId = spaceProvider.currentSpace?.id ?? 'default';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _saveNote(skipValidation: true);
        if (mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () async {
              // 关闭页面时触发保存（跳过验证，允许保存未完成的表单）
              await _saveNote(skipValidation: true);
              if (mounted) {
                Navigator.pop(context);
              }
            },
          ),
        title: const Text('纪念日'),
        actions: [
          TextButton(
            onPressed: _saveNote,
            child: const Text('保存'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // 基本信息
            Text(
              '基本信息',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            // 纪念日名称
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '纪念日名称',
                hintText: '请输入纪念日名称',
                prefixIcon: Icon(Icons.cake_rounded),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '请输入纪念日名称';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            // 日期选择
            ListTile(
              leading: const Icon(Icons.calendar_today_rounded),
              title: const Text('日期'),
              subtitle: Text(
                '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  setState(() {
                    _selectedDate = date;
                  });
                }
              },
            ),
            const SizedBox(height: 20),
            // 重复开关
            SwitchListTile(
              secondary: const Icon(Icons.repeat_rounded),
              title: const Text('年重复'),
              subtitle: const Text('每年提醒此纪念日'),
              value: _isRepeating,
              onChanged: (value) {
                setState(() {
                  _isRepeating = value;
                });
              },
            ),
            const SizedBox(height: 32),
            // 提醒设置
            Text(
              '提醒设置',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_rounded),
              title: const Text('启用提醒'),
              value: _reminderEnabled,
              onChanged: (value) {
                setState(() {
                  _reminderEnabled = value;
                });
              },
            ),
            if (_reminderEnabled) ...[
              const SizedBox(height: 16),
              // 提前提醒天数
              ListTile(
                leading: const Icon(Icons.schedule_rounded),
                title: const Text('提前提醒'),
                subtitle: Text(
                  _reminderDays != null
                      ? '提前$_reminderDays天提醒'
                      : '未设置',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  _showReminderDaysDialog();
                },
              ),
            ],
            const SizedBox(height: 32),
            // 关联笔记区域（TODO: 后续实现）
            Text(
              '关联笔记',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '纪念日前记录',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '暂无关联笔记',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.5),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '纪念日后记录',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '暂无关联笔记',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.5),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
  
  /// 显示提醒天数选择对话框
  void _showReminderDaysDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('提前提醒'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [1, 3, 7, 30].map((days) {
            return RadioListTile<int>(
              title: Text('提前$days天'),
              value: days,
              groupValue: _reminderDays,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _reminderDays = value;
                  });
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _reminderDays = null;
              });
              Navigator.pop(context);
            },
            child: const Text('取消提醒'),
          ),
        ],
      ),
    );
  }
  
  /// 保存笔记
  Future<void> _saveNote({bool skipValidation = false}) async {
    if (!skipValidation && !_formKey.currentState!.validate()) return;
    
    if (_nameController.text.trim().isEmpty && widget.noteId == null) return;
    
    try {
      final noteProvider = context.read<NoteProvider>();
      
      if (widget.noteId != null) {
        final existingNote = await noteProvider.getNoteById(widget.noteId!);
        if (existingNote != null && existingNote is Anniversary) {
          final updatedNote = existingNote.copyWith(
            name: _nameController.text.trim(),
            date: _selectedDate,
            isRepeating: _isRepeating,
            reminderDays: _reminderDays,
            reminderEnabled: _reminderEnabled,
            updatedAt: DateTime.now(),
          );
          await noteProvider.updateNote(updatedNote);
        }
      } else if (_nameController.text.trim().isNotEmpty) {
        String? spaceId = _currentSpaceId;
        if (spaceId == null) {
          final spaceProvider = context.read<SpaceProvider>();
          spaceId = spaceProvider.currentSpace?.id ?? 'default';
        }
        
        final newNote = Anniversary(
          id: const Uuid().v4(),
          spaceId: spaceId,
          name: _nameController.text.trim(),
          date: _selectedDate,
          isRepeating: _isRepeating,
          reminderDays: _reminderDays,
          reminderEnabled: _reminderEnabled,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await noteProvider.addNote(newNote);
      }
      
      if (mounted && !skipValidation) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted && !skipValidation) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '保存失败: $e',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onInverseSurface,
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}








