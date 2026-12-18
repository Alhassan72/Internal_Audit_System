import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../../core/widgets/giza_logo.dart';
import '../../../Audit_Report/domain/usecases/load_or_init_audit_report_usecase.dart';
import '../../../Audit_Report/domain/usecases/save_audit_report_usecase.dart';
import '../../../List_of_questions/domain/entities/audit_entity.dart';
import '../../../List_of_questions/domain/usecases/create_or_load_audit_usecase.dart';
import '../../../List_of_questions/domain/usecases/get_user_audits_usecase.dart';
import '../../../List_of_questions/domain/usecases/save_questions_usecase.dart';
import '../../../List_of_questions/presentation/cubit/questions_cubit.dart';
import '../../../List_of_questions/presentation/pages/list_of_questions_page.dart';
import '../../../Signin/domain/entities/user_entity.dart';
import '../cubit/selection_cubit.dart';
import '../cubit/selection_state.dart';
import '../widgets/department_grid.dart';
import '../widgets/process_grid.dart';

class SelectionPage extends StatefulWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final CreateOrLoadAuditUseCase createOrLoadAuditUseCase;
  final SaveQuestionsUseCase saveQuestionsUseCase;
  final GetUserAuditsUseCase getUserAuditsUseCase;
  final LoadOrInitAuditReportUseCase loadOrInitAuditReportUseCase;
  final SaveAuditReportUseCase saveAuditReportUseCase;

  const SelectionPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.createOrLoadAuditUseCase,
    required this.saveQuestionsUseCase,
    required this.getUserAuditsUseCase,
    required this.loadOrInitAuditReportUseCase,
    required this.saveAuditReportUseCase,
  });

  @override
  State<SelectionPage> createState() => _SelectionPageState();
}

class _SelectionPageState extends State<SelectionPage> {
  SidebarSection _activeSection = SidebarSection.newAudit;
  List<AuditEntity> _savedAudits = const [];
  bool _loadingAudits = false;

  Future<void> _loadSavedAudits() async {
    setState(() => _loadingAudits = true);
    try {
      final audits = await widget.getUserAuditsUseCase(widget.user.id);
      if (mounted) {
        setState(() {
          _savedAudits = audits;
          _loadingAudits = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingAudits = false);
    }
  }

  Future<void> _openNewChecklist(SelectionLoaded state) async {
    final dept = state.selectedDepartment;
    final proc = state.selectedProcess;
    if (dept == null || proc == null) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => QuestionsCubit(
            createOrLoadAuditUseCase: widget.createOrLoadAuditUseCase,
            saveQuestionsUseCase: widget.saveQuestionsUseCase,
          )..startNewAudit(
              auditorId: widget.user.id,
              auditorName: widget.user.fullName,
              departmentId: dept.id,
              departmentName: dept.name,
              processId: proc.id,
              processName: proc.name,
              processCode: proc.code,
              plannedDate: state.plannedDate,
            ),
          child: ListOfQuestionsPage(
            user: widget.user,
            onLogout: widget.onLogout,
            loadOrInitAuditReportUseCase: widget.loadOrInitAuditReportUseCase,
            saveAuditReportUseCase: widget.saveAuditReportUseCase,
          ),
        ),
      ),
    );
    if (_activeSection == SidebarSection.myAudits) {
      _loadSavedAudits();
    }
  }

  Future<void> _openExistingAudit(AuditEntity audit) async {
    if (audit.id == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => QuestionsCubit(
            createOrLoadAuditUseCase: widget.createOrLoadAuditUseCase,
            saveQuestionsUseCase: widget.saveQuestionsUseCase,
          )..loadExistingAudit(audit.id!),
          child: ListOfQuestionsPage(
            user: widget.user,
            onLogout: widget.onLogout,
            loadOrInitAuditReportUseCase: widget.loadOrInitAuditReportUseCase,
            saveAuditReportUseCase: widget.saveAuditReportUseCase,
          ),
        ),
      ),
    );
    _loadSavedAudits();
  }

  Future<void> _pickPlannedDate(SelectionLoaded state) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('ar'),
    );
    if (picked != null && mounted) {
      final formatted =
          '${picked.year}/${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}';
      context.read<SelectionCubit>().updatePlannedDate(formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sidebar = AppSidebar(
      userFullName: widget.user.fullName,
      userTitle: widget.user.title,
      activeSection: _activeSection,
      onSelectSection: (section) {
        Navigator.of(context).pop();
        setState(() => _activeSection = section);
        if (section == SidebarSection.myAudits) {
          _loadSavedAudits();
        }
      },
      onLogout: widget.onLogout,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: Drawer(child: sidebar),
      body: Column(
        children: [
          _SelectionTopBar(user: widget.user),
          Expanded(
            child: _activeSection == SidebarSection.myAudits
                ? _buildSavedAuditsBody()
                : _buildSelectionBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionBody() {
    return BlocBuilder<SelectionCubit, SelectionState>(
      builder: (context, state) {
        if (state is SelectionLoading || state is SelectionInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is SelectionError) {
          return Center(child: Text(state.message));
        }

        final loaded = state as SelectionLoaded;
        final filteredDepartments = loaded.filteredDepartments;
        final selectedDept = loaded.selectedDepartment;
        final selectedProc = loaded.selectedProcess;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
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
                        onTap: () => _pickPlannedDate(loaded),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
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
                                'التاريخ المخطط: ${loaded.plannedDate}',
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
                  ),
                  const SizedBox(height: 20),
                  // Card 1: Departments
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
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'أولاً: اختر الإدارة المراد مراجعتها',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'عند اختيار الإدارة، تظهر العمليات المعتمدة التابعة لها فقط في القسم التالي.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.goldBadgeBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${loaded.departments.length} إدارة متاحة',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.goldBadgeText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          onChanged: (q) =>
                              context.read<SelectionCubit>().updateSearchQuery(q),
                          decoration: const InputDecoration(
                            hintText: 'ابحث باسم الإدارة أو العملية...',
                            prefixIcon: Icon(Icons.search, size: 20),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DepartmentGrid(
                          departments: filteredDepartments,
                          selectedDepartment: selectedDept,
                          onSelect: (dept) => context
                              .read<SelectionCubit>()
                              .selectDepartment(dept),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Card 2: Processes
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
                        Row(
                          children: [
                            const Text(
                              'ثانياً: اختر العملية التابعة لـ ',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                selectedDept?.name ?? '',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryMaroon,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'حدد العملية للانتقال مباشرة إلى نموذج قائمة الأسئلة (${AppStrings.formCode}).',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ProcessGrid(
                          processes: selectedDept?.processes ?? const [],
                          selectedProcess: selectedProc,
                          onSelect: (proc) => context
                              .read<SelectionCubit>()
                              .selectProcess(proc),
                        ),
                        const SizedBox(height: 20),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 12,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.goldBadgeBg,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.fact_check_outlined,
                                    color: AppColors.goldBadgeText,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'الاختيار الحالي للمراجعة',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      selectedDept != null &&
                                              selectedProc != null
                                          ? '${selectedDept.name} — ${selectedProc.name}'
                                          : 'يرجى اختيار الإدارة والعملية',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            ElevatedButton.icon(
                              onPressed: selectedDept != null &&
                                      selectedProc != null
                                  ? () => _openNewChecklist(loaded)
                                  : null,
                              icon: const Icon(Icons.arrow_back, size: 18),
                              label: const Text('الانتقال إلى شاشة قائمة الأسئلة'),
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
    );
  }

  Widget _buildSavedAuditsBody() {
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
                    onPressed: () {
                      setState(() => _activeSection = SidebarSection.newAudit);
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('بدء مراجعة جديدة'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loadingAudits
                    ? const Center(child: CircularProgressIndicator())
                    : _savedAudits.isEmpty
                        ? Container(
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
                          )
                        : ListView.separated(
                            itemCount: _savedAudits.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final audit = _savedAudits[index];
                              return ListTile(
                                tileColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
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
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  'التاريخ المخطط: ${audit.plannedDate} • الحالة: ${audit.status}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: ElevatedButton(
                                  onPressed: () => _openExistingAudit(audit),
                                  child: const Text('فتح / استكمال'),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionTopBar extends StatelessWidget {
  final UserEntity user;

  const _SelectionTopBar({
    required this.user,
  });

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
