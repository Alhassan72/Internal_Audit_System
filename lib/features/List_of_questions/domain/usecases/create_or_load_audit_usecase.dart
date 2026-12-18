import '../repositories/questions_repository.dart';

class CreateOrLoadAuditUseCase {
  final QuestionsRepository repository;

  const CreateOrLoadAuditUseCase(this.repository);

  Future<AuditWithQuestions> create({
    required int auditorId,
    required String auditorName,
    required int departmentId,
    required String departmentName,
    required int processId,
    required String processName,
    required String processCode,
    required String plannedDate,
  }) {
    return repository.createAudit(
      auditorId: auditorId,
      auditorName: auditorName,
      departmentId: departmentId,
      departmentName: departmentName,
      processId: processId,
      processName: processName,
      processCode: processCode,
      plannedDate: plannedDate,
    );
  }

  Future<AuditWithQuestions> loadById(int auditId) {
    return repository.loadAuditById(auditId);
  }
}
