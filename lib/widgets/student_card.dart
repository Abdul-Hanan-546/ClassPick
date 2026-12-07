import 'package:flutter/material.dart';

import '../models/student.dart';
import '../utils/app_theme.dart';
import 'app_card.dart';

/// A student shown as a card.
///
/// Without [position] it is a list row (initial, name, roll number, menu).
/// With [position] it is a result row (numbered badge, name, roll number chip).
class StudentCard extends StatelessWidget {
  const StudentCard({
    super.key,
    required this.student,
    this.position,
    this.onEdit,
    this.onDelete,
  });

  final Student student;
  final int? position;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  String get _initial {
    final name = student.name.trim();
    if (name.isEmpty) return '?';
    return String.fromCharCode(name.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isResult = position != null;
    final hasMenu = onEdit != null || onDelete != null;

    return AppCard(
      padding: EdgeInsets.fromLTRB(14, isResult ? 14 : 10, hasMenu ? 4 : 14,
          isResult ? 14 : 10),
      child: Row(
        children: [
          Container(
            width: isResult ? 44 : 42,
            height: isResult ? 44 : 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: isResult ? AppColors.primaryGradient : null,
              color: isResult ? null : AppColors.skyBlue,
              shape: BoxShape.circle,
            ),
            child: Text(
              isResult ? '$position' : _initial,
              style: TextStyle(
                fontSize: isResult ? 17 : 16,
                fontWeight: FontWeight.w800,
                color: isResult ? Colors.white : AppColors.royalBlue,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: isResult
                      ? AppText.title.copyWith(fontSize: 18)
                      : AppText.title.copyWith(fontSize: 16),
                ),
                if (!isResult) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Roll no. ${student.rollNumber}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption,
                  ),
                ],
              ],
            ),
          ),
          if (isResult) ...[
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Roll ${student.rollNumber}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF0B7C76),
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
          if (hasMenu)
            PopupMenuButton<String>(
              tooltip: 'Student options',
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textSecondary,
              ),
              onSelected: (value) {
                if (value == 'edit') onEdit?.call();
                if (value == 'delete') onDelete?.call();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_rounded, size: 20, color: AppColors.navy),
                      SizedBox(width: 12),
                      Text(
                        'Edit student',
                        style: TextStyle(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: AppColors.danger,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Delete student',
                        style: TextStyle(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
