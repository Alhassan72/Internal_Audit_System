import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../List_of_questions/domain/entities/audit_entity.dart';

class SavedAuditsView extends StatelessWidget {
  final bool isLoading;
  final List<AuditEntity> audits;
  final VoidCallback onStartNew;
  final ValueChanged<AuditEntity> onOpenAudit;

  const SavedAuditsView({
    super.key,
    required this.isLoading,
    required this.audits,
    required this.onStartNew,
    required this.onOpenAudit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'مراجعاتي المحفوظة محلياً',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: onStartNew,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('بدء مراجعة جديدة'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : audits.isEmpty
                    ? _emptyState()
                    : _auditsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Text(
          'لا توجد مراجعات محفوظة حتى الآن.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }

  Widget _auditsList() {
    return ListView.separated(
      itemCount: audits.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final audit = audits[index];
        return ListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          leading: CircleAvatar(
            backgroundColor: AppColors.primaryMaroonLight,
            child: const Icon(
              Icons.assignment_outlined,
              color: AppColors.primaryMaroon,
            ),
          ),
          title: Text(
            '${audit.auditNumber} — ${audit.departmentName} (${audit.processName})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          subtitle: Text(
            'المراجع: ${audit.auditorName} • التاريخ المخطط: ${audit.plannedDate} • الحالة: ${audit.status}',
            style: const TextStyle(fontSize: 12),
          ),
          trailing: ElevatedButton(
            onPressed: () => onOpenAudit(audit),
            child: const Text('فتح / استكمال'),
          ),
        );
      },
    );
  }
}
