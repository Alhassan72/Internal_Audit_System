import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/server_settings_dialog.dart';
import '../../../Corrective_Action/presentation/cubit/corrective_actions_log_cubit.dart';
import '../../../Corrective_Action/presentation/widgets/corrective_actions_log_view.dart';
import '../../../List_of_questions/data/models/audit_model.dart';
import '../../../List_of_questions/domain/entities/audit_entity.dart';
import '../../../List_of_questions/presentation/cubit/questions_cubit.dart';
import '../../../List_of_questions/presentation/pages/list_of_questions_page.dart';
import '../../../Selection Page/presentation/cubit/selection_cubit.dart';
import '../../../Selection Page/presentation/cubit/selection_state.dart';
import '../../../Selection Page/presentation/widgets/saved_audits_view.dart';
import '../../../Selection Page/presentation/widgets/selection_body.dart';
import '../../../Signin/domain/entities/user_entity.dart';
import '../cubit/manager_dashboard_cubit.dart';
import '../cubit/manager_dashboard_state.dart';
import '../widgets/manager_audits_tab.dart';
import '../widgets/manager_departments_tab.dart';
import '../widgets/manager_users_tab.dart';

class ManagerDashboardPage extends StatefulWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final AppDependencies deps;

  const ManagerDashboardPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.deps,
  });

  @override
  State<ManagerDashboardPage> createState() => _ManagerDashboardPageState();
}

class _ManagerDashboardPageState extends State<ManagerDashboardPage> {
  SidebarSection _activeSection = SidebarSection.home;
  List<AuditEntity> _allSavedAudits = const [];
  bool _loadingAudits = false;

  Future<void> _loadAllSavedAudits() async {
    setState(() => _loadingAudits = true);
    try {
      final audits = await widget.deps.syncService.loadAllSavedAuditsMerged();
      if (mounted) {
        setState(() {
          _allSavedAudits = audits;
          _loadingAudits = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingAudits = false);
    }
  }

  void _navigateSection(SidebarSection section) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    setState(() => _activeSection = section);
    if (section == SidebarSection.myAudits) _loadAllSavedAudits();
    if (section == SidebarSection.home) {
      context.read<ManagerDashboardCubit>().loadAll(silent: true);
    }
  }

  Future<void> _pushChecklist(QuestionsCubit Function() createCubit) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => createCubit(),
          child: ListOfQuestionsPage(
            user: widget.user,
            onLogout: widget.onLogout,
            onNavigateSection: _navigateSection,
            loadOrInitAuditReportUseCase:
                widget.deps.loadOrInitAuditReportUseCase,
            saveAuditReportUseCase: widget.deps.saveAuditReportUseCase,
            createCorrectiveActionUseCase:
                widget.deps.createCorrectiveActionUseCase,
            saveCorrectiveActionUseCase:
                widget.deps.saveCorrectiveActionUseCase,
          ),
        ),
      ),
    );
    if (mounted) {
      _loadAllSavedAudits();
      context.read<ManagerDashboardCubit>().loadAll(silent: true);
    }
  }

  void _openNewChecklist(SelectionLoaded state) {
    final dept = state.selectedDepartment;
    final proc = state.selectedProcess;
    if (dept == null || proc == null) return;
    _pushChecklist(
      () => QuestionsCubit(
        createOrLoadAuditUseCase: widget.deps.createOrLoadAuditUseCase,
        saveQuestionsUseCase: widget.deps.saveQuestionsUseCase,
      )..startNewAudit(
          auditorId: widget.user.id,
          auditorName: widget.user.fullName,
          auditorUsername: widget.user.username,
          departmentId: dept.id,
          departmentName: dept.name,
          processId: proc.id,
          processName: proc.name,
          processCode: proc.code,
          plannedDate: state.plannedDate,
        ),
    );
  }

  Future<void> _openExistingAudit(AuditEntity audit) async {
    final localId = await widget.deps.syncService.ensureAuditInLocalDb(
      AuditModel.fromEntity(audit),
    );
    if (localId == null || !mounted) return;
    await _pushChecklist(
      () => QuestionsCubit(
        createOrLoadAuditUseCase: widget.deps.createOrLoadAuditUseCase,
        saveQuestionsUseCase: widget.deps.saveQuestionsUseCase,
      )..loadExistingAudit(localId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        drawer: Drawer(
          child: AppSidebar(
            userFullName: widget.user.fullName,
            userTitle: widget.user.title,
            activeSection: _activeSection,
            onSelectSection: (section) {
              Navigator.of(context).pop();
              setState(() => _activeSection = section);
              if (section == SidebarSection.myAudits) _loadAllSavedAudits();
            },
            onOpenServerSettings: () {
              Navigator.of(context).pop();
              ServerSettingsDialog.show(
                context,
                syncService: widget.deps.syncService,
              );
            },
            onLogout: widget.onLogout,
          ),
        ),
        body: Column(
          children: [
            AppTopBar(user: widget.user),
            if (_activeSection == SidebarSection.home) _buildTabBar(),
            Expanded(child: _buildActiveContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: const TabBar(
        labelColor: AppColors.primaryMaroon,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primaryMaroon,
        tabs: [
          Tab(
            icon: Icon(Icons.dashboard_outlined),
            text: 'متابعة المراجعات والمستندات',
          ),
          Tab(icon: Icon(Icons.people_outline), text: 'إدارة المستخدمين'),
          Tab(icon: Icon(Icons.apartment_outlined), text: 'الإدارات والعمليات'),
        ],
      ),
    );
  }

  Widget _buildActiveContent() {
    if (_activeSection == SidebarSection.newAudit) {
      return BlocProvider(
        create: (_) => SelectionCubit(
          getDepartmentsUseCase: widget.deps.getDepartmentsUseCase,
          syncService: widget.deps.syncService,
        )..loadDepartments(),
        child: SelectionBody(onStartAudit: _openNewChecklist),
      );
    }
    if (_activeSection == SidebarSection.myAudits) {
      return SavedAuditsView(
        isLoading: _loadingAudits,
        audits: _allSavedAudits,
        onStartNew: () =>
            setState(() => _activeSection = SidebarSection.newAudit),
        onOpenAudit: _openExistingAudit,
      );
    }
    if (_activeSection == SidebarSection.correctiveActionsLog) {
      return BlocProvider(
        create: (_) => CorrectiveActionsLogCubit(
          getAllUseCase: widget.deps.getAllCorrectiveActionsUseCase,
        )..loadRequests(
            requesterUsername: widget.user.username,
            isManager: true,
          ),
        child: CorrectiveActionsLogView(
          user: widget.user,
          onLogout: widget.onLogout,
          onBackHome: () =>
              setState(() => _activeSection = SidebarSection.home),
          onNavigateSection: _navigateSection,
          createCorrectiveActionUseCase:
              widget.deps.createCorrectiveActionUseCase,
          saveCorrectiveActionUseCase: widget.deps.saveCorrectiveActionUseCase,
        ),
      );
    }
    return BlocConsumer<ManagerDashboardCubit, ManagerDashboardState>(
      listener: (context, state) {
        if (state is ManagerDashboardLoaded && state.feedbackMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.feedbackMessage!),
              backgroundColor: state.isErrorFeedback
                  ? AppColors.dangerRed
                  : AppColors.successGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is ManagerDashboardLoading ||
            state is ManagerDashboardInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ManagerDashboardError) {
          return Center(child: Text(state.message));
        }
        final loaded = state as ManagerDashboardLoaded;
        return TabBarView(
          children: [
            ManagerAuditsTab(state: loaded),
            ManagerUsersTab(
              users: loaded.users,
              allAudits: loaded.audits,
              loadAllCars: () => widget.deps.getAllCorrectiveActionsUseCase(
                isManager: true,
              ),
            ),
            ManagerDepartmentsTab(
              departments: loaded.departments,
              currentCycle: loaded.currentCycle,
            ),
          ],
        );
      },
    );
  }
}
