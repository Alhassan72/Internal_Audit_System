import '../../../List_of_questions/domain/entities/audit_entity.dart';
import '../entities/audit_report_entity.dart';
import '../repositories/audit_report_repository.dart';

class LoadOrInitAuditReportUseCase {
  final AuditReportRepository repository;

  const LoadOrInitAuditReportUseCase(this.repository);

  Future<AuditReportEntity> call({
    required AuditEntity audit,
    required int nonConformitiesCount,
  }) {
    return repository.loadOrInitReport(
      audit: audit,
      nonConformitiesCount: nonConformitiesCount,
    );
  }
}
