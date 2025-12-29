import 'package:flutter/material.dart';
import 'package:kimo2/core/utils/haptic_utils.dart';

/// 语音输入按钮（用于一刻编辑）
class VoiceInputButton extends StatefulWidget {
  final Function(String) onTranscriptionComplete;
  
  const VoiceInputButton({
    super.key,
    required this.onTranscriptionComplete,
  });

  @override
  State<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends State<VoiceInputButton> {
  bool _isRecording = false;
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleRecording,
      onLongPressStart: (_) {
        _startRecording();
      },
      onLongPressEnd: (_) {
        _stopRecording();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: _isRecording
              ? Colors.red
              : Theme.of(context).colorScheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(
          _isRecording ? Icons.mic_rounded : Icons.mic_none_rounded,
          color: _isRecording
              ? Colors.white
              : Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }

  void _toggleRecording() {
    if (_isRecording) {
      _stopRecording();
    } else {
      _startRecording();
    }
  }

  void _startRecording() {
    if (!mounted) return;
    HapticUtils.lightImpact(context);
    setState(() {
      _isRecording = true;
    });
    // TODO: 实现录音功能
    // 1. 开始录音
    // 2. 显示录音状态
  }

  void _stopRecording() {
    if (!mounted) return;
    HapticUtils.lightImpact(context);
    setState(() {
      _isRecording = false;
    });
    // TODO: 实现录音转文字功能
    // 1. 停止录音
    // 2. 调用语音识别API
    // 3. 将识别结果传递给onTranscriptionComplete
    // 模拟识别结果
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        widget.onTranscriptionComplete('这是语音识别的结果');
      }
    });
  }
}








