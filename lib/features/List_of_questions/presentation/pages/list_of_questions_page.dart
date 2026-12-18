import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/arabic_pdf_service.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../Audit_Report/domain/usecases/load_or_init_audit_report_usecase.dart';
import '../../../Audit_Report/domain/usecases/save_audit_report_usecase.dart';
import '../../../Audit_Report/presentation/cubit/audit_report_cubit.dart';
import '../../../Audit_Report/presentation/pages/audit_report_page.dart';
import '../../../Signin/domain/entities/user_entity.dart';
import '../cubit/questions_cubit.dart';
import '../cubit/questions_state.dart';
import '../widgets/questions_header_card.dart';
import '../widgets/questions_metadata_card.dart';
import '../widgets/questions_table_card.dart';

class ListOfQuestionsPage extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final LoadOrInitAuditReportUseCase loadOrInitAuditReportUseCase;
  final SaveAuditReportUseCase saveAuditReportUseCase;

  const ListOfQuestionsPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.loadOrInitAuditReportUseCase,
    required this.saveAuditReportUseCase,
  });

  Future<void> _previewPdf(BuildContext context, QuestionsLoaded state) async {
    await context.read<QuestionsCubit>().save();
    if (!context.mounted) return;
    final latest = context.read<QuestionsCubit>().state;
    if (latest is! QuestionsLoaded) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        child: SizedBox(
          width: 900,
          height: 760,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: AppColors.primaryMaroon,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'معاينة وطباعة قائمة الأسئلة (QSE:04 / F:06)',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PdfPreview(
                  canChangeOrientation: false,
                  canChangePageFormat: false,
                  pdfFileName: '${latest.audit.auditNumber}_QSE04_F06.pdf',
                  build: (_) => ArabicPdfService.generateChecklistPdf(
                    audit: latest.audit,
                    items: latest.items,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportPdf(
    BuildContext context,
    QuestionsLoaded state,
  ) async {
    await context.read<QuestionsCubit>().save();
    if (!context.mounted) return;
    final latest = context.read<QuestionsCubit>().state;
    if (latest is! QuestionsLoaded) return;

    final savedPath = await ArabicPdfService.savePdfWithDialog(
      suggestedName: '${latest.audit.auditNumber}_QSE04_F06.pdf',
      buildBytes: () => ArabicPdfService.generateChecklistPdf(
        audit: latest.audit,
        items: latest.items,
      ),
    );

    if (savedPath != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ ملف PDF في: $savedPath'),
          backgroundColor: AppColors.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _printDirectly(
    BuildContext context,
    QuestionsLoaded state,
  ) async {
    await context.read<QuestionsCubit>().save();
    if (!context.mounted) return;
    final latest = context.read<QuestionsCubit>().state;
    if (latest is! QuestionsLoaded) return;

    await Printing.layoutPdf(
      name: '${latest.audit.auditNumber}_QSE04_F06.pdf',
      onLayout: (_) => ArabicPdfService.generateChecklistPdf(
        audit: latest.audit,
        items: latest.items,
      ),
    );
  }

  Future<void> _goToAuditReport(BuildContext context) async {
    final saved = await context.read<QuestionsCubit>().save();
    if (!saved || !context.mounted) return;

    final state = context.read<QuestionsCubit>().state;
    if (state is! QuestionsLoaded) return;

    final nonConformities =
        state.items.where((item) => item.isCompliant == false).length;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => AuditReportCubit(
            loadOrInitUseCase: loadOrInitAuditReportUseCase,
            saveReportUseCase: saveAuditReportUseCase,
          )..loadReport(
              audit: state.audit,
              nonConformitiesCount: nonConformities,
            ),
          child: AuditReportPage(
            user: user,
            onLogout: onLogout,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);

    final sidebar = AppSidebar(
      userFullName: user.fullName,
      userTitle: user.title,
      activeSection: SidebarSection.newAudit,
      onSelectSection: (section) {
        if (!isDesktop) Navigator.of(context).pop();
        if (section == SidebarSection.home ||
            section == SidebarSection.newAudit ||
            section == SidebarSection.myAudits) {
          Navigator.of(context).pop();
        }
      },
      onLogout: onLogout,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isDesktop ? null : Drawer(child: sidebar),
      body: Row(
        children: [
          if (isDesktop) sidebar,
          Expanded(
            child: BlocConsumer<QuestionsCubit, QuestionsState>(
              listener: (context, state) {
                if (state is QuestionsLoaded &&
                    state.feedbackMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.feedbackMessage!),
                      backgroundColor: AppColors.successGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is QuestionsLoading || state is QuestionsInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is QuestionsError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('العودة'),
                        ),
                      ],
                    ),
                  );
                }

                final loaded = state as QuestionsLoaded;
                return Column(
                  children: [
                    _TopActionBar(
                      isDesktop: isDesktop,
                      isSaving: loaded.isSaving,
                      onBack: () => Navigator.of(context).pop(),
                      onSave: () => context.read<QuestionsCubit>().save(),
                      onPreview: () => _previewPdf(context, loaded),
                      onExportPdf: () => _exportPdf(context, loaded),
                      onPrint: () => _printDirectly(context, loaded),
                      onNextReport: () => _goToAuditReport(context),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(22),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1120),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const QuestionsHeaderCard(),
                                const SizedBox(height: 16),
                                QuestionsMetadataCard(
                                  audit: loaded.audit,
                                  onChanged: (updated) => context
                                      .read<QuestionsCubit>()
                                      .updateAuditMetadata(updated),
                                ),
                                const SizedBox(height: 16),
                                QuestionsTableCard(
                                  items: loaded.items,
                                  onAddItem: () =>
                                      context.read<QuestionsCubit>().addItem(),
                                  onUpdateItem: (index, updated) => context
                                      .read<QuestionsCubit>()
                                      .updateItem(index, updated),
                                  onRemoveItem: (index) => context
                                      .read<QuestionsCubit>()
                                      .removeItem(index),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TopActionBar extends StatelessWidget {
  final bool isDesktop;
  final bool isSaving;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onPreview;
  final VoidCallback onExportPdf;
  final VoidCallback onPrint;
  final VoidCallback onNextReport;

  const _TopActionBar({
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
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.borderStrong),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: onPreview,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('معاينة المستند'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryMaroon,
                  side: const BorderSide(color: AppColors.primaryMaroon),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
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
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.borderStrong),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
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
}
