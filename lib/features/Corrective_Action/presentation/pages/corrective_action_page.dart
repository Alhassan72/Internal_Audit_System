import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../Signin/domain/entities/user_entity.dart';
import '../widgets/corrective_action_body.dart';

class CorrectiveActionPage extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;

  const CorrectiveActionPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onNavigateSection,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: Drawer(
        child: AppSidebar(
          userFullName: user.fullName,
          userTitle: user.title,
          activeSection: SidebarSection.correctiveActionsLog,
          onSelectSection: onNavigateSection,
          onLogout: onLogout,
        ),
      ),
      body: Column(
        children: [
          AppTopBar(user: user),
          const Expanded(child: CorrectiveActionBody()),
        ],
      ),
    );
  }
}
