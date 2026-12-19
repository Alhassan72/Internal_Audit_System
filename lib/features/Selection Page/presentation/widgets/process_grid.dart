import 'package:flutter/material.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../domain/entities/process_entity.dart';

class ProcessGrid extends StatelessWidget {
  final List<ProcessEntity> processes;
  final ProcessEntity? selectedProcess;
  final Map<int, LockedProcessInfo> lockedProcesses;
  final ValueChanged<ProcessEntity> onSelect;

  const ProcessGrid({
    super.key,
    required this.processes,
    required this.selectedProcess,
    this.lockedProcesses = const {},
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (processes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            'لا توجد عمليات مسجلة لهذه الإدارة',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            ResponsiveHelper.processCrossAxisCount(constraints.maxWidth);
        const spacing = 14.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: processes.map((process) {
            final lockInfo = lockedProcesses[process.id];
            final isLocked = lockInfo != null;
            final isSelected = !isLocked && selectedProcess?.id == process.id;
            return SizedBox(
              width: itemWidth,
              child: InkWell(
                onTap: isLocked ? null : () => onSelect(process),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isLocked
                        ? const Color(0xFFF3F4F6)
                        : (isSelected
                            ? AppColors.primaryMaroonLight
                            : Colors.white),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isLocked
                          ? AppColors.borderStrong
                          : (isSelected
                              ? AppColors.primaryMaroon
                              : AppColors.border),
                      width: isSelected ? 1.6 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  process.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: isLocked
                                        ? AppColors.textSecondary
                                        : (isSelected
                                            ? AppColors.primaryMaroon
                                            : AppColors.textPrimary),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.goldBadgeBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    AppStrings.formCode,
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.goldBadgeText,
                                    ),
                                  ),
                                ),
                                if (isLocked)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.dangerRedBg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'مقفولة — ${lockInfo.auditorName}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.dangerRed,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isLocked
                                  ? 'الحالة: ${lockInfo.status} (${lockInfo.auditNumber})'
                                  : process.description,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        isLocked
                            ? Icons.lock_outline
                            : (isSelected
                                ? Icons.check_circle
                                : Icons.arrow_back_ios_new_rounded),
                        size: isLocked ? 20 : (isSelected ? 22 : 16),
                        color: isLocked
                            ? AppColors.dangerRed
                            : (isSelected
                                ? AppColors.primaryMaroon
                                : AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
