import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';

class AuditReportActionsBar extends StatelessWidget {
  final bool isSaving;
  final bool isCompleted;
  final VoidCallback onSave;
  final VoidCallback onPreview;
  final VoidCallback onExportPdf;
  final VoidCallback onCompleteAudit;

  const AuditReportActionsBar({
    super.key,
    required this.isSaving,
    required this.isCompleted,
    required this.onSave,
    required this.onPreview,
    required this.onExportPdf,
    required this.onCompleteAudit,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: isSaving ? null : onSave,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('حفظ التقرير'),
              style: _outlinedStyle(AppColors.textPrimary, AppColors.borderStrong),
            ),
            OutlinedButton.icon(
              onPressed: onPreview,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('معاينة التقرير'),
              style: _outlinedStyle(
                AppColors.primaryMaroon,
                AppColors.primaryMaroon,
              ),
            ),
            ElevatedButton.icon(
              onPressed: onExportPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: const Text('تصدير PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: isSaving ? null : onCompleteAudit,
          icon: const Icon(Icons.check_circle_outline, size: 18),
          label: Text(
            isCompleted ? 'تم إنهاء المراجعة ✓' : 'إنهاء عملية المراجعة',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isCompleted ? AppColors.successGreen : AppColors.primaryMaroon,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          ),
        ),
      ],
    );
  }

  ButtonStyle _outlinedStyle(Color fg, Color border) {
    return OutlinedButton.styleFrom(
      foregroundColor: fg,
      side: BorderSide(color: border),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
