import 'package:flutter/material.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_theme.dart';

class QuestionsTopBar extends StatelessWidget {
  final bool isDesktop;
  final bool isSaving;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onPreview;
  final VoidCallback onExportPdf;
  final VoidCallback onPrint;
  final VoidCallback onNextReport;

  const QuestionsTopBar({
    super.key,
    required this.isDesktop,
    required this.isSaving,
    required this.onBack,
    required this.onSave,
    required this.onPreview,
    required this.onExportPdf,
    required this.onPrint,
    required this.onNextReport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isDesktop)
                Builder(
                  builder: (ctx) => IconButton(
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                    icon: const Icon(Icons.menu),
                  ),
                ),
              TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('العودة'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'قائمة الأسئلة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.goldBadgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  AppStrings.formCode,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.goldBadgeText,
                  ),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: isSaving ? null : onSave,
                icon: isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: const Text('حفظ'),
                style: _outlinedStyle(AppColors.textPrimary, AppColors.borderStrong),
              ),
              OutlinedButton.icon(
                onPressed: onPreview,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('معاينة المستند'),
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
              OutlinedButton.icon(
                onPressed: onPrint,
                icon: const Icon(Icons.print_outlined, size: 18),
                label: const Text('طباعة'),
                style: _outlinedStyle(AppColors.textPrimary, AppColors.borderStrong),
              ),
              ElevatedButton.icon(
                onPressed: onNextReport,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('التالي: تقرير المراجعة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryMaroon,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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
