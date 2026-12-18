import 'package:equatable/equatable.dart';

class AuditEntity extends Equatable {
  final int? id;
  final String auditNumber;
  final int auditorId;
  final String auditorName;
  final int departmentId;
  final String departmentName;
  final int processId;
  final String processName;
  final String processCode;
  final String plannedDate;
  final String actualDate;
  final String auditeeName;
  final String status;
  final String createdAt;
  final String updatedAt;

  const AuditEntity({
    this.id,
    required this.auditNumber,
    required this.auditorId,
    required this.auditorName,
    required this.departmentId,
    required this.departmentName,
    required this.processId,
    required this.processName,
    required this.processCode,
    required this.plannedDate,
    required this.actualDate,
    required this.auditeeName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  AuditEntity copyWith({
    int? id,
    String? auditNumber,
    int? auditorId,
    String? auditorName,
    int? departmentId,
    String? departmentName,
    int? processId,
    String? processName,
    String? processCode,
    String? plannedDate,
    String? actualDate,
    String? auditeeName,
    String? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return AuditEntity(
      id: id ?? this.id,
      auditNumber: auditNumber ?? this.auditNumber,
      auditorId: auditorId ?? this.auditorId,
      auditorName: auditorName ?? this.auditorName,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      processId: processId ?? this.processId,
      processName: processName ?? this.processName,
      processCode: processCode ?? this.processCode,
      plannedDate: plannedDate ?? this.plannedDate,
      actualDate: actualDate ?? this.actualDate,
      auditeeName: auditeeName ?? this.auditeeName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        auditNumber,
        auditorId,
        auditorName,
        departmentId,
        departmentName,
        processId,
        processName,
        processCode,
        plannedDate,
        actualDate,
        auditeeName,
        status,
        createdAt,
        updatedAt,
      ];
}
