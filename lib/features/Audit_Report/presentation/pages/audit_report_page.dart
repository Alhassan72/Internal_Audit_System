import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/arabic_pdf_service.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../../core/widgets/giza_logo.dart';
import '../../../Signin/domain/entities/user_entity.dart';
import '../../domain/entities/audit_report_entity.dart';
import '../cubit/audit_report_cubit.dart';
import '../cubit/audit_report_state.dart';
import '../widgets/audit_report_header_card.dart';

class AuditReportPage extends StatefulWidget {
  final UserEntity user;
  final VoidCallback onLogout;

  const AuditReportPage({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<AuditReportPage> createState() => _AuditReportPageState();
}

class _AuditReportPageState extends State<AuditReportPage> {
  final _processNameCtrl = TextEditingController();
  final _departmentNameCtrl = TextEditingController();
  final _auditTeamCtrl = TextEditingController();
  final _openingAttendeesCtrl = TextEditingController();
  final List<TextEditingController> _closingAttendeeCtrls = [];
  final _processOwnerCtrl = TextEditingController();
  final _processOwnerTitleCtrl = TextEditingController();
  final _summaryCtrl = TextEditingController();
  final _positiveNotesCtrl = TextEditingController();
  final _strengthsCtrl = TextEditingController();
  final _improvementCtrl = TextEditingController();

  int? _hydratedReportId;

  @override
  void dispose() {
    _processNameCtrl.dispose();
    _departmentNameCtrl.dispose();
    _auditTeamCtrl.dispose();
    _openingAttendeesCtrl.dispose();
    for (final ctrl in _closingAttendeeCtrls) {
      ctrl.dispose();
    }
    _processOwnerCtrl.dispose();
    _processOwnerTitleCtrl.dispose();
    _summaryCtrl.dispose();
    _positiveNotesCtrl.dispose();
    _strengthsCtrl.dispose();
    _improvementCtrl.dispose();
    super.dispose();
  }

  void _hydrateControllers(AuditReportEntity report) {
    if (_hydratedReportId == report.auditId) return;
    _hydratedReportId = report.auditId;
    _processNameCtrl.text = report.processName;
    _departmentNameCtrl.text = report.departmentName;
    _auditTeamCtrl.text = report.auditTeam;
    _openingAttendeesCtrl.text = report.openingAttendees;
    for (final ctrl in _closingAttendeeCtrls) {
      ctrl.dispose();
    }
    _closingAttendeeCtrls.clear();
    final lines = report.closingAttendees
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      _closingAttendeeCtrls.add(TextEditingController());
      _closingAttendeeCtrls.add(TextEditingController());
    } else {
      for (final line in lines) {
        _closingAttendeeCtrls.add(TextEditingController(text: line));
      }
    }
    _processOwnerCtrl.text = report.processOwner;
    _processOwnerTitleCtrl.text = report.processOwnerTitle;
    _summaryCtrl.text = report.summary;
    _positiveNotesCtrl.text = report.positiveNotes;
    _strengthsCtrl.text = report.strengths;
    _improvementCtrl.text = report.improvementOpportunities;
  }

  void _pushUpdates(AuditReportEntity current) {
    context.read<AuditReportCubit>().updateReport(
          current.copyWith(
            processName: _processNameCtrl.text,
            departmentName: _departmentNameCtrl.text,
            auditTeam: _auditTeamCtrl.text,
            openingAttendees: _openingAttendeesCtrl.text,
            closingAttendees: _closingAttendeeCtrls
                .map((c) => c.text.trim())
                .where((t) => t.isNotEmpty)
                .join('\n'),
            processOwner: _processOwnerCtrl.text,
            processOwnerTitle: _processOwnerTitleCtrl.text,
            summary: _summaryCtrl.text,
            positiveNotes: _positiveNotesCtrl.text,
            strengths: _strengthsCtrl.text,
            improvementOpportunities: _improvementCtrl.text,
          ),
        );
  }

  Future<void> _previewPdf(BuildContext context) async {
    await context.read<AuditReportCubit>().save();
    if (!context.mounted) return;
    final state = context.read<AuditReportCubit>().state;
    if (state is! AuditReportLoaded) return;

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.primaryMaroon,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'معاينة تقرير مراجعة الجودة (QSE:04 / F:10)',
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
                  pdfFileName: '${state.audit.auditNumber}_QSE04_F10.pdf',
                  build: (_) => ArabicPdfService.generateAuditReportPdf(
                    audit: state.audit,
                    report: state.report,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportPdf(BuildContext context) async {
    await context.read<AuditReportCubit>().save();
    if (!context.mounted) return;
    final state = context.read<AuditReportCubit>().state;
    if (state is! AuditReportLoaded) return;

    final savedPath = await ArabicPdfService.savePdfWithDialog(
      suggestedName: '${state.audit.auditNumber}_QSE04_F10.pdf',
      buildBytes: () => ArabicPdfService.generateAuditReportPdf(
        audit: state.audit,
        report: state.report,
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

  @override
  Widget build(BuildContext context) {
    final sidebar = AppSidebar(
      userFullName: widget.user.fullName,
      userTitle: widget.user.title,
      activeSection: SidebarSection.newAudit,
      onSelectSection: (_) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      onLogout: widget.onLogout,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: Drawer(child: sidebar),
      body: Column(
        children: [
          _ReportTopHeader(user: widget.user),
          Expanded(
            child: BlocConsumer<AuditReportCubit, AuditReportState>(
              listener: (context, state) {
                if (state is AuditReportLoaded &&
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
                if (state is AuditReportLoading ||
                    state is AuditReportInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is AuditReportError) {
                  return Center(child: Text(state.message));
                }

                final loaded = state as AuditReportLoaded;
                _hydrateControllers(loaded.report);

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      InkWell(
                                        onTap: () => Navigator.of(context)
                                            .popUntil((r) => r.isFirst),
                                        child: const Text(
                                          'بدء مراجعة جديدة',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      const Text(
                                        '  ‹  ',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () =>
                                            Navigator.of(context).pop(),
                                        child: const Text(
                                          'قائمة الأسئلة',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      const Text(
                                        '  ‹  ',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const Text(
                                        'تقرير مراجعة جودة',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primaryMaroon,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'تقرير مراجعة جودة',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextButton.icon(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    icon: const Icon(
                                      Icons.arrow_forward,
                                      size: 18,
                                    ),
                                    label: const Text('العودة لقائمة الأسئلة'),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.goldBadgeBg,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.goldAccent
                                            .withValues(alpha: 0.4),
                                      ),
                                    ),
                                    child: const Text(
                                      'QSE:04 / F:10',
                                      textDirection: TextDirection.ltr,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.goldBadgeText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Container(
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
                                _buildMetadataGrid(loaded.report),
                                const SizedBox(height: 18),
                                _ReportTextArea(
                                  label: 'ملخص المراجعة',
                                  hint:
                                      'اكتب ملخصاً شاملاً لنتائج المراجعة الداخلية...',
                                  controller: _summaryCtrl,
                                  minLines: 4,
                                  onChanged: () => _pushUpdates(loaded.report),
                                ),
                                const SizedBox(height: 16),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    if (constraints.maxWidth < 720) {
                                      return Column(
                                        children: [
                                          _ReportTextArea(
                                            label: 'الملاحظات الإيجابية',
                                            hint: 'أدخل الملاحظات الإيجابية...',
                                            controller: _positiveNotesCtrl,
                                            minLines: 3,
                                            onChanged: () =>
                                                _pushUpdates(loaded.report),
                                          ),
                                          const SizedBox(height: 14),
                                          _ReportTextArea(
                                            label: 'نقاط القوة',
                                            hint: 'أدخل نقاط القوة المرصودة...',
                                            controller: _strengthsCtrl,
                                            minLines: 3,
                                            onChanged: () =>
                                                _pushUpdates(loaded.report),
                                          ),
                                        ],
                                      );
                                    }
                                    return Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _ReportTextArea(
                                            label: 'الملاحظات الإيجابية',
                                            hint: 'أدخل الملاحظات الإيجابية...',
                                            controller: _positiveNotesCtrl,
                                            minLines: 3,
                                            onChanged: () =>
                                                _pushUpdates(loaded.report),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _ReportTextArea(
                                            label: 'نقاط القوة',
                                            hint: 'أدخل نقاط القوة المرصودة...',
                                            controller: _strengthsCtrl,
                                            minLines: 3,
                                            onChanged: () =>
                                                _pushUpdates(loaded.report),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 16),
                                _ReportTextArea(
                                  label: 'فرص التحسين / الملاحظات العامة',
                                  hint:
                                      'أدخل فرص التحسين الممكنة والملاحظات العامة...',
                                  controller: _improvementCtrl,
                                  minLines: 3,
                                  onChanged: () => _pushUpdates(loaded.report),
                                ),
                                const SizedBox(height: 20),
                                const Divider(height: 1, color: AppColors.border),
                                const SizedBox(height: 16),
                                Wrap(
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
                                          onPressed: loaded.isSaving
                                              ? null
                                              : () => context
                                                  .read<AuditReportCubit>()
                                                  .save(),
                                          icon: const Icon(
                                            Icons.save_outlined,
                                            size: 18,
                                          ),
                                          label: const Text('حفظ التقرير'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                AppColors.textPrimary,
                                            side: const BorderSide(
                                              color: AppColors.borderStrong,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 12,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                        ),
                                        OutlinedButton.icon(
                                          onPressed: () => _previewPdf(context),
                                          icon: const Icon(
                                            Icons.visibility_outlined,
                                            size: 18,
                                          ),
                                          label: const Text('معاينة التقرير'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                AppColors.primaryMaroon,
                                            side: const BorderSide(
                                              color: AppColors.primaryMaroon,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 12,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                        ),
                                        ElevatedButton.icon(
                                          onPressed: () => _exportPdf(context),
                                          icon: const Icon(
                                            Icons.picture_as_pdf_outlined,
                                            size: 18,
                                          ),
                                          label: const Text('تصدير PDF'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.goldAccent,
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
                                      onPressed: loaded.isSaving
                                          ? null
                                          : () => context
                                              .read<AuditReportCubit>()
                                              .save(completeAudit: true),
                                      icon: const Icon(
                                        Icons.check_circle_outline,
                                        size: 18,
                                      ),
                                      label: Text(
                                        loaded.isCompleted
                                            ? 'تم إنهاء المراجعة ✓'
                                            : 'إنهاء عملية المراجعة',
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: loaded.isCompleted
                                            ? AppColors.successGreen
                                            : AppColors.primaryMaroon,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataGrid(AuditReportEntity report) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCols = constraints.maxWidth >= 700;
        final colWidth = twoCols
            ? (constraints.maxWidth - 16) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            _ReportInputField(
              width: colWidth,
              label: 'اسم العمليات المراجع عليها',
              controller: _processNameCtrl,
              onChanged: () => _pushUpdates(report),
            ),
            _ReportInputField(
              width: colWidth,
              label: 'الإدارة / القسم',
              controller: _departmentNameCtrl,
              onChanged: () => _pushUpdates(report),
            ),
            _ReportInputField(
              width: colWidth,
              label: 'فريق المراجعة',
              controller: _auditTeamCtrl,
              onChanged: () => _pushUpdates(report),
            ),
            _ReportInputField(
              width: colWidth,
              label: 'الحاضرين للجلسة الافتتاحية',
              hint: 'أدخل أسماء الحاضرين...',
              controller: _openingAttendeesCtrl,
              onChanged: () => _pushUpdates(report),
            ),
            _ReportInputField(
              width: colWidth,
              label: 'مسؤول العملية',
              controller: _processOwnerCtrl,
              onChanged: () => _pushUpdates(report),
            ),
            _ReportInputField(
              width: colWidth,
              label: 'الوظيفة',
              hint: 'مثال: مدير الإنتاج / منسق الجودة',
              controller: _processOwnerTitleCtrl,
              onChanged: () => _pushUpdates(report),
            ),
            SizedBox(
              width: colWidth,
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
                          color: report.nonConformitiesCount > 0
                              ? AppColors.dangerRedBg
                              : AppColors.successGreenBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: report.nonConformitiesCount > 0
                                ? AppColors.dangerRed.withValues(alpha: 0.5)
                                : AppColors.successGreen.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          '${report.nonConformitiesCount}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: report.nonConformitiesCount > 0
                                ? AppColors.dangerRed
                                : AppColors.successGreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'مرتبطة تلقائياً ببنود قائمة الأسئلة',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              width: constraints.maxWidth,
              child: _ClosingAttendeesEditor(
                controllers: _closingAttendeeCtrls,
                onAdd: () {
                  setState(() {
                    _closingAttendeeCtrls.add(TextEditingController());
                  });
                  _pushUpdates(report);
                },
                onRemove: (index) {
                  setState(() {
                    final removed = _closingAttendeeCtrls.removeAt(index);
                    removed.dispose();
                  });
                  _pushUpdates(report);
                },
                onChanged: () => _pushUpdates(report),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ClosingAttendeesEditor extends StatelessWidget {
  final List<TextEditingController> controllers;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onChanged;

  const _ClosingAttendeesEditor({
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

class _ReportTopHeader extends StatelessWidget {
  final UserEntity user;

  const _ReportTopHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Builder(
            builder: (ctx) => InkWell(
              onTap: () => Scaffold.of(ctx).openDrawer(),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GizaLogo(size: 42),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          AppStrings.appTitle,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          AppStrings.sectorName,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 17,
                  color: AppColors.primaryMaroon,
                ),
                const SizedBox(width: 8),
                Text(
                  '${user.isManager ? "المدير" : "المراجع"}: ${user.fullName}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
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

class _ReportInputField extends StatelessWidget {
  final double width;
  final String label;
  final String? hint;
  final TextEditingController controller;
  final VoidCallback onChanged;

  const _ReportInputField({
    required this.width,
    required this.label,
    this.hint,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            onChanged: (_) => onChanged(),
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportTextArea extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final int minLines;
  final VoidCallback onChanged;

  const _ReportTextArea({
    required this.label,
    required this.hint,
    required this.controller,
    required this.minLines,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          minLines: minLines,
          maxLines: null,
          onChanged: (_) => onChanged(),
          style: const TextStyle(fontSize: 13, height: 1.5),
          decoration: InputDecoration(
            hintText: hint,
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}
