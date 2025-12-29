import 'package:flutter/material.dart';
import 'package:kimo2/core/utils/date_utils.dart' as kimo_date_utils;

/// 笔记日期分组头
class NoteDateHeader extends StatelessWidget {
  final DateTime date;
  
  const NoteDateHeader({
    super.key,
    required this.date,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        kimo_date_utils.DateUtils.formatDateForDisplay(date),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
    );
  }
}

