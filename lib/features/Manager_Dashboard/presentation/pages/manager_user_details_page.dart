import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:review/features/Manager_Dashboard/presentation/widgets/manager_audits_table.dart';
import 'package:review/features/Manager_Dashboard/presentation/widgets/user_form_dialog.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/stat_summary_grid.dart';
import '../../../Corrective_Action/domain/entities/corrective_action_entity.dart';
import '../../../Signin/domain/entities/user_entity.dart';
import '../cubit/manager_dashboard_cubit.dart';

class ManagerUserDetailsPage extends StatefulWidget {
  final UserEntity targetUser;
  final List<ServerAuditSummary> allAudits;
  final List<CorrectiveActionEntity> allCars;

  const ManagerUserDetailsPage({
    super.key,
    required this.targetUser,
    required this.allAudits,
    required this.allCars,
  });

  @override
  State<ManagerUserDetailsPage> createState() => _ManagerUserDetailsPageState();
}

class _ManagerUserDetailsPageState extends State<ManagerUserDetailsPage> {
  late UserEntity _user;

  @override
  void initState() {
    super.initState();
    _user = widget.targetUser;
  }

  Future<void> _editUser() async {
    final updated = await UserFormDialog.show(context, existingUser: _user);
    if (updated != null && mounted) {
      setState(() => _user = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAudits = widget.allAudits
        .where(
          (a) =>
              a.auditorUsername == _user.username ||
              a.auditorName == _user.fullName,
        )
        .toList();

    final userCars = widget.allCars
        .where(
          (c) =>
              c.requesterUsername == _user.username ||
              c.requesterName == _user.fullName,
        )
        .toList();

    final completedCount = userAudits.where((a) => a.status == 'مكتملة').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text('ملف المستخدم: ${_user.fullName}'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ElevatedButton.icon(
              onPressed: _editUser,
              icon: const Icon(Icons.edit_outlined, size: 17),
              label: const Text('تعديل البيانات'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildProfileCard(),
                const SizedBox(height: 16),
                StatSummaryGrid(
                  items: [
                    StatSummaryItem(
                      title: 'إجمالي المراجعات',
                      value: '${userAudits.length}',
                      icon: Icons.assignment_outlined,
                      color: AppColors.primaryMaroon,
                    ),
                    StatSummaryItem(
                      title: 'المكتملة',
                      value: '$completedCount',
                      icon: Icons.check_circle_outline,
                      color: AppColors.successGreen,
                    ),
                    StatSummaryItem(
                      title: 'قيد التنفيذ',
                      value: '${userAudits.length - completedCount}',
                      icon: Icons.pending_actions_outlined,
                      color: AppColors.goldAccent,
                    ),
                    StatSummaryItem(
                      title: 'الطلبات التصحيحية',
                      value: '${userCars.length}',
                      icon: Icons.assignment_late_outlined,
                      color: AppColors.primaryMaroon,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _buildAuditsSection(userAudits),
                const SizedBox(height: 18),
                _buildCarsSection(userCars),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: _user.isManager
                ? AppColors.goldAccent
                : AppColors.primaryMaroon,
            child: Icon(
              _user.isManager
                  ? Icons.admin_panel_settings_outlined
                  : Icons.person_outline,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _user.fullName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'اسم المستخدم: ${_user.username}  •  المسمى الوظيفي: ${_user.title}  •  الصلاحية: ${_user.isManager ? "مدير" : "مراجع"}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditsSection(List<ServerAuditSummary> userAudits) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'مراجعات المستخدم',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (userAudits.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'لا توجد مراجعات مسجلة لهذا المستخدم حتى الآن.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ManagerAuditsTable(items: userAudits),
        ],
      ),
    );
  }

  Widget _buildCarsSection(List<CorrectiveActionEntity> userCars) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'طلبات الأعمال التصحيحية الخاصة بالمستخدم',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (userCars.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'لا توجد طلبات أعمال تصحيحية لهذا المستخدم.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            for (final car in userCars)
              ListTile(
                title: Text(
                  'طلب رقم ${car.requestNumber} — ${car.requestDate}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  car.nonConformityDescription.isEmpty
                      ? '—'
                      : car.nonConformityDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Chip(label: Text(car.isClosed ? 'مغلق' : 'مفتوح')),
              ),
        ],
      ),
    );
  }
}
