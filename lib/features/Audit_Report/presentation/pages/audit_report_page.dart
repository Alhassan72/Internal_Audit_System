import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../Corrective_Action/domain/usecases/create_corrective_action_usecase.dart';
import '../../../Corrective_Action/domain/usecases/save_corrective_action_usecase.dart';
import '../../../Signin/domain/entities/user_entity.dart';
import '../widgets/audit_report_body.dart';

class AuditReportPage extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;
  final CreateCorrectiveActionUseCase createCorrectiveActionUseCase;
  final SaveCorrectiveActionUseCase saveCorrectiveActionUseCase;

  const AuditReportPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onNavigateSection,
    required this.createCorrectiveActionUseCase,
    required this.saveCorrectiveActionUseCase,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: Drawer(
        child: AppSidebar(
          userFullName: user.fullName,
          userTitle: user.title,
          activeSection: SidebarSection.newAudit,
          onSelectSection: onNavigateSection,
          onLogout: onLogout,
        ),
      ),
      body: Column(
        children: [
          AppTopBar(user: user),
          Expanded(
            child: AuditReportBody(
              user: user,
              onLogout: onLogout,
              onNavigateSection: onNavigateSection,
              createCorrectiveActionUseCase: createCorrectiveActionUseCase,
              saveCorrectiveActionUseCase: saveCorrectiveActionUseCase,
            ),
          ),
        ],
      ),
    );
  }
}
