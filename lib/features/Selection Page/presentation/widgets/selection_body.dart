import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_theme.dart';
import '../cubit/selection_cubit.dart';
import '../cubit/selection_state.dart';
import 'selection_departments_section.dart';
import 'selection_processes_section.dart';

class SelectionBody extends StatelessWidget {
  final void Function(SelectionLoaded state) onStartAudit;

  const SelectionBody({super.key, required this.onStartAudit});

  Future<void> _pickPlannedDate(
    BuildContext context,
    SelectionLoaded state,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('ar'),
    );
    if (picked != null && context.mounted) {
      final formatted =
          '${picked.year}/${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}';
      context.read<SelectionCubit>().updatePlannedDate(formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectionCubit, SelectionState>(
      builder: (context, state) {
        if (state is SelectionLoading || state is SelectionInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is SelectionError) {
          return Center(child: Text(state.message));
        }

        final loaded = state as SelectionLoaded;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SelectionHeader(
                    plannedDate: loaded.plannedDate,
                    onPickDate: () => _pickPlannedDate(context, loaded),
                  ),
                  const SizedBox(height: 20),
                  SelectionDepartmentsSection(state: loaded),
                  const SizedBox(height: 20),
                  SelectionProcessesSection(
                    state: loaded,
                    onStartAudit: () => onStartAudit(loaded),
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

class _SelectionHeader extends StatelessWidget {
  final String plannedDate;
  final VoidCallback onPickDate;

  const _SelectionHeader({
    required this.plannedDate,
    required this.onPickDate,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'لوحة المراجع  ‹  بدء مراجعة جديدة',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primaryMaroon,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'اختيار الإدارة والعملية',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        InkWell(
          onTap: onPickDate,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.goldAccent,
                ),
                const SizedBox(width: 8),
                Text(
                  'التاريخ المخطط: $plannedDate',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
