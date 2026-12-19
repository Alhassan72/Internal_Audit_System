import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/arabic_pdf_service.dart';
import '../../../../core/utils/pdf_actions_helper.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../Corrective_Action/domain/usecases/create_corrective_action_usecase.dart';
import '../../../Corrective_Action/domain/usecases/save_corrective_action_usecase.dart';
import '../../../Corrective_Action/presentation/cubit/corrective_action_form_cubit.dart';
import '../../../Corrective_Action/presentation/pages/corrective_action_page.dart';
import '../../../Signin/domain/entities/user_entity.dart';
import '../../domain/entities/audit_report_entity.dart';
import '../cubit/audit_report_cubit.dart';
import '../cubit/audit_report_state.dart';
import 'audit_report_actions_bar.dart';
import 'audit_report_breadcrumb.dart';
import 'audit_report_controllers.dart';
import 'audit_report_fields.dart';
import 'audit_report_header_card.dart';
import 'audit_report_metadata_grid.dart';

class AuditReportBody extends StatefulWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;
  final CreateCorrectiveActionUseCase createCorrectiveActionUseCase;
  final SaveCorrectiveActionUseCase saveCorrectiveActionUseCase;

  const AuditReportBody({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onNavigateSection,
    required this.createCorrectiveActionUseCase,
    required this.saveCorrectiveActionUseCase,
  });

  @override
  State<AuditReportBody> createState() => _AuditReportBodyState();
}

class _AuditReportBodyState extends State<AuditReportBody> {
  final _ctrls = AuditReportControllers();

  @override
  void dispose() {
    _ctrls.dispose();
    super.dispose();
  }

  void _push(AuditReportEntity current) =>
      context.read<AuditReportCubit>().updateReport(_ctrls.applyTo(current));

  Future<AuditReportLoaded?> _saveAndGet() async {
    await context.read<AuditReportCubit>().save();
    if (!mounted) return null;
    final st = context.read<AuditReportCubit>().state;
    return st is AuditReportLoaded ? st : null;
  }

  Future<void> _completeAndAskCar(AuditReportLoaded loaded) async {
    final saved =
        await context.read<AuditReportCubit>().save(completeAudit: true);
    if (!saved || !mounted) return;

    final wantsCar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إجراء تصحيحي'),
        content: const Text(
          'تم إنهاء تقرير المراجعة بنجاح.\nهل تريد عمل طلب إجراء تصحيحي الآن؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('لا'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('نعم، إنشاء طلب'),
          ),
        ],
      ),
    );

    if (wantsCar == true && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => CorrectiveActionFormCubit(
              createUseCase: widget.createCorrectiveActionUseCase,
              saveUseCase: widget.saveCorrectiveActionUseCase,
            )..initNew(
                auditId: loaded.audit.id,
                auditNumber: loaded.audit.auditNumber,
                requesterName: widget.user.fullName,
                requesterUsername: widget.user.username,
              ),
            child: CorrectiveActionPage(
              user: widget.user,
              onLogout: widget.onLogout,
              onNavigateSection: widget.onNavigateSection,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuditReportCubit, AuditReportState>(
      listener: (context, state) {
        if (state is AuditReportLoaded && state.feedbackMessage != null) {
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
        if (state is AuditReportLoading || state is AuditReportInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is AuditReportError) return Center(child: Text(state.message));

        final loaded = state as AuditReportLoaded;
        _ctrls.hydrateIfNeeded(loaded.report);

        Future<Uint8List> buildPdf() async {
          final latest = await _saveAndGet() ?? loaded;
          return ArabicPdfService.generateAuditReportPdf(
            audit: latest.audit,
            report: latest.report,
          );
        }

        final fileName = '${loaded.audit.auditNumber}_QSE04_F10.pdf';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuditReportBreadcrumb(
                    onBackToQuestions: () => Navigator.of(context).pop(),
                    onBackToHome: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                  ),
                  const SizedBox(height: 18),
                  _buildCard(loaded, fileName, buildPdf),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(
    AuditReportLoaded loaded,
    String fileName,
    Future<Uint8List> Function() buildPdf,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuditReportHeaderCard(),
          const SizedBox(height: 18),
          AuditReportMetadataGrid(
            report: loaded.report,
            processNameCtrl: _ctrls.processName,
            departmentNameCtrl: _ctrls.departmentName,
            auditTeamCtrl: _ctrls.auditTeam,
            openingAttendeesCtrl: _ctrls.openingAttendees,
            processOwnerCtrl: _ctrls.processOwner,
            processOwnerTitleCtrl: _ctrls.processOwnerTitle,
            closingAttendeeCtrls: _ctrls.closingAttendees,
            onAddClosingAttendee: () {
              setState(
                () => _ctrls.closingAttendees.add(TextEditingController()),
              );
              _push(loaded.report);
            },
            onRemoveClosingAttendee: (i) {
              setState(() => _ctrls.closingAttendees.removeAt(i).dispose());
              _push(loaded.report);
            },
            onChanged: () => _push(loaded.report),
          ),
          const SizedBox(height: 18),
          ReportTextArea(
            label: 'ملخص المراجعة',
            hint: 'اكتب ملخصاً شاملاً لنتائج المراجعة الداخلية...',
            controller: _ctrls.summary,
            minLines: 4,
            onChanged: () => _push(loaded.report),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ReportTextArea(
                  label: 'الملاحظات الإيجابية',
                  hint: 'أدخل الملاحظات الإيجابية...',
                  controller: _ctrls.positiveNotes,
                  minLines: 3,
                  onChanged: () => _push(loaded.report),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ReportTextArea(
                  label: 'نقاط القوة',
                  hint: 'أدخل نقاط القوة المرصودة...',
                  controller: _ctrls.strengths,
                  minLines: 3,
                  onChanged: () => _push(loaded.report),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ReportTextArea(
            label: 'فرص التحسين / الملاحظات العامة',
            hint: 'أدخل فرص التحسين الممكنة والملاحظات العامة...',
            controller: _ctrls.improvement,
            minLines: 3,
            onChanged: () => _push(loaded.report),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 16),
          AuditReportActionsBar(
            isSaving: loaded.isSaving,
            isCompleted: loaded.isCompleted,
            onSave: () => context.read<AuditReportCubit>().save(),
            onPreview: () => PdfActionsHelper.preview(
              context,
              title: 'معاينة تقرير مراجعة الجودة (QSE:04 / F:10)',
              fileName: fileName,
              buildBytes: buildPdf,
            ),
            onExportPdf: () => PdfActionsHelper.exportWithDialog(
              context,
              suggestedName: fileName,
              buildBytes: buildPdf,
            ),
            onCompleteAudit: () => _completeAndAskCar(loaded),
          ),
        ],
      ),
    );
  }
}
