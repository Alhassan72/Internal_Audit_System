import 'package:equatable/equatable.dart';

class LockedProcessInfo extends Equatable {
  final int processId;
  final String auditorName;
  final String auditorUsername;
  final String auditNumber;
  final String status;

  const LockedProcessInfo({
    required this.processId,
    required this.auditorName,
    required this.auditorUsername,
    required this.auditNumber,
    required this.status,
  });

  @override
  List<Object?> get props => [
        processId,
        auditorName,
        auditorUsername,
        auditNumber,
        status,
      ];
}

class ServerAuditSummary extends Equatable {
  final String auditNumber;
  final String auditorName;
  final String auditorUsername;
  final String departmentName;
  final String processName;
  final String processCode;
  final String plannedDate;
  final String status;
  final String auditCycle;
  final String updatedAt;
  final int questionsCount;
  final bool hasReport;
  final int nonConformitiesCount;
  final String? checklistPdfPath;
  final String? reportPdfPath;
  final String? carPdfPath;

  const ServerAuditSummary({
    required this.auditNumber,
    required this.auditorName,
    required this.auditorUsername,
    required this.departmentName,
    required this.processName,
    required this.processCode,
    required this.plannedDate,
    required this.status,
    required this.auditCycle,
    required this.updatedAt,
    required this.questionsCount,
    required this.hasReport,
    required this.nonConformitiesCount,
    this.checklistPdfPath,
    this.reportPdfPath,
    this.carPdfPath,
  });

  int get progressPercent {
    switch (status) {
      case 'مكتملة':
        return 100;
      case 'تقرير المراجعة قيد التنفيذ':
        return 75;
      case 'قائمة الأسئلة مكتملة':
        return 50;
      case 'قائمة الأسئلة قيد التنفيذ':
        return questionsCount > 0 ? 30 : 15;
      case 'قيد التنفيذ':
        return 15;
      default:
        return 0;
    }
  }

  @override
  List<Object?> get props => [
        auditNumber,
        auditorName,
        auditorUsername,
        departmentName,
        processName,
        processCode,
        plannedDate,
        status,
        auditCycle,
        updatedAt,
        questionsCount,
        hasReport,
        nonConformitiesCount,
        checklistPdfPath,
        reportPdfPath,
        carPdfPath,
      ];
}
