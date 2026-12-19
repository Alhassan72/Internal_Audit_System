import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/arabic_pdf_service.dart';
import '../../../../core/utils/pdf_actions_helper.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../Audit_Report/domain/usecases/load_or_init_audit_report_usecase.dart';
import '../../../Audit_Report/domain/usecases/save_audit_report_usecase.dart';
import '../../../Audit_Report/presentation/cubit/audit_report_cubit.dart';
import '../../../Audit_Report/presentation/pages/audit_report_page.dart';
import '../../../Corrective_Action/domain/usecases/create_corrective_action_usecase.dart';
import '../../../Corrective_Action/domain/usecases/save_corrective_action_usecase.dart';
import '../../../Signin/domain/entities/user_entity.dart';
import '../cubit/questions_cubit.dart';
import '../cubit/questions_state.dart';
import '../widgets/questions_header_card.dart';
import '../widgets/questions_metadata_card.dart';
import '../widgets/questions_table_card.dart';
import '../widgets/questions_top_bar.dart';

class ListOfQuestionsPage extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;
  final LoadOrInitAuditReportUseCase loadOrInitAuditReportUseCase;
  final SaveAuditReportUseCase saveAuditReportUseCase;
  final CreateCorrectiveActionUseCase createCorrectiveActionUseCase;
  final SaveCorrectiveActionUseCase saveCorrectiveActionUseCase;

  const ListOfQuestionsPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onNavigateSection,
    required this.loadOrInitAuditReportUseCase,
    required this.saveAuditReportUseCase,
    required this.createCorrectiveActionUseCase,
    required this.saveCorrectiveActionUseCase,
  });

  Future<QuestionsLoaded?> _saveAndGetLatest(BuildContext context) async {
    await context.read<QuestionsCubit>().save();
    if (!context.mounted) return null;
    final state = context.read<QuestionsCubit>().state;
    return state is QuestionsLoaded ? state : null;
  }

  Future<void> _goToAuditReport(BuildContext context) async {
    final latest = await _saveAndGetLatest(context);
    if (latest == null || !context.mounted) return;
    final nonConformities =
        latest.items.where((item) => item.isCompliant == false).length;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => AuditReportCubit(
            loadOrInitUseCase: loadOrInitAuditReportUseCase,
            saveReportUseCase: saveAuditReportUseCase,
          )..loadReport(
              audit: latest.audit,
              nonConformitiesCount: nonConformities,
            ),
          child: AuditReportPage(
            user: user,
            onLogout: onLogout,
            onNavigateSection: onNavigateSection,
            createCorrectiveActionUseCase: createCorrectiveActionUseCase,
            saveCorrectiveActionUseCase: saveCorrectiveActionUseCase,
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
      onSelectSection: onNavigateSection,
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
                if (state is QuestionsLoaded && state.feedbackMessage != null) {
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
                  return Center(child: Text(state.message));
                }

                final loaded = state as QuestionsLoaded;
                final fileName = '${loaded.audit.auditNumber}_QSE04_F06.pdf';
                Future<Uint8List> buildPdf() async {
                  final latest = await _saveAndGetLatest(context) ?? loaded;
                  return ArabicPdfService.generateChecklistPdf(
                    audit: latest.audit,
                    items: latest.items,
                  );
                }

                return Column(
                  children: [
                    QuestionsTopBar(
                      isDesktop: isDesktop,
                      isSaving: loaded.isSaving,
                      onBack: () => Navigator.of(context).pop(),
                      onSave: () => context.read<QuestionsCubit>().save(),
                      onPreview: () => PdfActionsHelper.preview(
                        context,
                        title: 'معاينة وطباعة قائمة الأسئلة (QSE:04 / F:06)',
                        fileName: fileName,
                        buildBytes: buildPdf,
                      ),
                      onExportPdf: () => PdfActionsHelper.exportWithDialog(
                        context,
                        suggestedName: fileName,
                        buildBytes: buildPdf,
                      ),
                      onPrint: () => PdfActionsHelper.printDirect(
                        name: fileName,
                        buildBytes: buildPdf,
                      ),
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
                                  onChanged: (u) => context
                                      .read<QuestionsCubit>()
                                      .updateAuditMetadata(u),
                                ),
                                const SizedBox(height: 16),
                                QuestionsTableCard(
                                  items: loaded.items,
                                  onAddItem: () =>
                                      context.read<QuestionsCubit>().addItem(),
                                  onUpdateItem: (i, u) => context
                                      .read<QuestionsCubit>()
                                      .updateItem(i, u),
                                  onRemoveItem: (i) => context
                                      .read<QuestionsCubit>()
                                      .removeItem(i),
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
