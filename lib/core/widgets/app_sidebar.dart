import 'package:flutter/material.dart';
import '../strings/app_strings.dart';
import '../utils/app_theme.dart';
import 'giza_logo.dart';

enum SidebarSection { home, newAudit, myAudits, correctiveActionsLog }

class AppSidebar extends StatelessWidget {
  final String userFullName;
  final String userTitle;
  final SidebarSection activeSection;
  final ValueChanged<SidebarSection> onSelectSection;
  final VoidCallback? onOpenServerSettings;
  final VoidCallback onLogout;

  const AppSidebar({
    super.key,
    required this.userFullName,
    required this.userTitle,
    required this.activeSection,
    required this.onSelectSection,
    this.onOpenServerSettings,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          left: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
            child: Row(
              children: [
                const GizaLogo(size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'شركة GIZA',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.primaryMaroon,
                        ),
                      ),
                      Text(
                        'المراجعات الداخلية',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primaryMaroon,
                    child: Text(
                      userFullName.isNotEmpty ? userFullName.characters.first : 'م',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userFullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          userTitle,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.goldBadgeText,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _SidebarItem(
                  icon: Icons.home_outlined,
                  label: 'الرئيسية',
                  isActive: activeSection == SidebarSection.home,
                  onTap: () => onSelectSection(SidebarSection.home),
                ),
                _SidebarItem(
                  icon: Icons.add_circle_outline,
                  label: 'بدء مراجعة جديدة',
                  isActive: activeSection == SidebarSection.newAudit,
                  onTap: () => onSelectSection(SidebarSection.newAudit),
                ),
                _SidebarItem(
                  icon: Icons.fact_check_outlined,
                  label: 'مراجعاتي المحفوظة',
                  isActive: activeSection == SidebarSection.myAudits,
                  onTap: () => onSelectSection(SidebarSection.myAudits),
                ),
                _SidebarItem(
                  icon: Icons.assignment_late_outlined,
                  label: 'سجل الأعمال التصحيحية',
                  isActive:
                      activeSection == SidebarSection.correctiveActionsLog,
                  onTap: () =>
                      onSelectSection(SidebarSection.correctiveActionsLog),
                ),
                if (onOpenServerSettings != null)
                  _SidebarItem(
                    icon: Icons.dns_outlined,
                    label: 'إعدادات السيرفر والمزامنة',
                    isActive: false,
                    onTap: onOpenServerSettings!,
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                InkWell(
                  onTap: onLogout,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: const [
                        Icon(Icons.logout, size: 18, color: AppColors.dangerRed),
                        SizedBox(width: 10),
                        Text(
                          'تسجيل الخروج',
                          style: TextStyle(
                            color: AppColors.dangerRed,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  AppStrings.formCode,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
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

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isActive ? AppColors.primaryMaroon : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isActive ? Colors.white : AppColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isActive ? Colors.white : AppColors.textPrimary,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
