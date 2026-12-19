import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../domain/entities/audit_report_entity.dart';
import 'audit_report_fields.dart';
import 'closing_attendees_editor.dart';

class AuditReportMetadataGrid extends StatelessWidget {
  final AuditReportEntity report;
  final TextEditingController processNameCtrl;
  final TextEditingController departmentNameCtrl;
  final TextEditingController auditTeamCtrl;
  final TextEditingController openingAttendeesCtrl;
  final TextEditingController processOwnerCtrl;
  final TextEditingController processOwnerTitleCtrl;
  final List<TextEditingController> closingAttendeeCtrls;
  final VoidCallback onAddClosingAttendee;
  final ValueChanged<int> onRemoveClosingAttendee;
  final VoidCallback onChanged;

  const AuditReportMetadataGrid({
    super.key,
    required this.report,
    required this.processNameCtrl,
    required this.departmentNameCtrl,
    required this.auditTeamCtrl,
    required this.openingAttendeesCtrl,
    required this.processOwnerCtrl,
    required this.processOwnerTitleCtrl,
    required this.closingAttendeeCtrls,
    required this.onAddClosingAttendee,
    required this.onRemoveClosingAttendee,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCols = constraints.maxWidth >= 700;
        final colWidth =
            twoCols ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth;

        return Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            ReportInputField(
              width: colWidth,
              label: 'اسم العمليات المراجع عليها',
              controller: processNameCtrl,
              onChanged: onChanged,
            ),
            ReportInputField(
              width: colWidth,
              label: 'الإدارة / القسم',
              controller: departmentNameCtrl,
              onChanged: onChanged,
            ),
            ReportInputField(
              width: colWidth,
              label: 'فريق المراجعة',
              controller: auditTeamCtrl,
              onChanged: onChanged,
            ),
            ReportInputField(
              width: colWidth,
              label: 'الحاضرين للجلسة الافتتاحية',
              hint: 'أدخل أسماء الحاضرين...',
              controller: openingAttendeesCtrl,
              onChanged: onChanged,
            ),
            ReportInputField(
              width: colWidth,
              label: 'مسؤول العملية',
              controller: processOwnerCtrl,
              onChanged: onChanged,
            ),
            ReportInputField(
              width: colWidth,
              label: 'الوظيفة',
              hint: 'مثال: مدير الإنتاج / منسق الجودة',
              controller: processOwnerTitleCtrl,
              onChanged: onChanged,
            ),
            _NonConformitiesBadge(
              width: colWidth,
              count: report.nonConformitiesCount,
            ),
            SizedBox(
              width: constraints.maxWidth,
              child: ClosingAttendeesEditor(
                controllers: closingAttendeeCtrls,
                onAdd: onAddClosingAttendee,
                onRemove: onRemoveClosingAttendee,
                onChanged: onChanged,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NonConformitiesBadge extends StatelessWidget {
  final double width;
  final int count;

  const _NonConformitiesBadge({required this.width, required this.count});

  @override
  Widget build(BuildContext context) {
    final hasIssues = count > 0;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'عدد حالات عدم المطابقة المسجلة',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 72,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hasIssues
                      ? AppColors.dangerRedBg
                      : AppColors.successGreenBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: (hasIssues
                            ? AppColors.dangerRed
                            : AppColors.successGreen)
                        .withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: hasIssues
                        ? AppColors.dangerRed
                        : AppColors.successGreen,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'مرتبطة تلقائياً ببنود قائمة الأسئلة',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
