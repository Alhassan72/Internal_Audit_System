import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';

class ClosingAttendeesEditor extends StatelessWidget {
  final List<TextEditingController> controllers;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onChanged;

  const ClosingAttendeesEditor({
    super.key,
    required this.controllers,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'الحاضرين للجلسة الختامية',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 17),
                label: const Text('إضافة حاضر'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryMaroon,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < controllers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}-',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryMaroon,
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: controllers[i],
                      onChanged: (_) => onChanged(),
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'اسم الحاضر رقم ${i + 1}...',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  if (controllers.length > 1)
                    IconButton(
                      onPressed: () => onRemove(i),
                      tooltip: 'حذف',
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.dangerRed,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
