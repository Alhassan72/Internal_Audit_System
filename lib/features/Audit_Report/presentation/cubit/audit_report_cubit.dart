import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../List_of_questions/domain/entities/audit_entity.dart';
import '../../domain/entities/audit_report_entity.dart';
import '../../domain/usecases/load_or_init_audit_report_usecase.dart';
import '../../domain/usecases/save_audit_report_usecase.dart';
import 'audit_report_state.dart';

class AuditReportCubit extends Cubit<AuditReportState> {
  final LoadOrInitAuditReportUseCase loadOrInitUseCase;
  final SaveAuditReportUseCase saveReportUseCase;

  AuditReportCubit({
    required this.loadOrInitUseCase,
    required this.saveReportUseCase,
  }) : super(const AuditReportInitial());

  Future<void> loadReport({
    required AuditEntity audit,
    required int nonConformitiesCount,
  }) async {
    emit(const AuditReportLoading());
    try {
      final report = await loadOrInitUseCase(
        audit: audit,
        nonConformitiesCount: nonConformitiesCount,
      );
      emit(
        AuditReportLoaded(
          audit: audit,
          report: report,
          isCompleted: audit.status == 'مكتملة',
        ),
      );
    } catch (_) {
      emit(const AuditReportError('تعذر تحميل بيانات تقرير المراجعة'));
    }
  }

  void updateReport(AuditReportEntity updated) {
    final current = state;
    if (current is! AuditReportLoaded) return;
    emit(current.copyWith(report: updated, clearFeedback: true));
  }

  Future<bool> save({bool completeAudit = false}) async {
    final current = state;
    if (current is! AuditReportLoaded) return false;
    emit(current.copyWith(isSaving: true, clearFeedback: true));
    try {
      final saved = await saveReportUseCase(
        report: current.report,
        completeAudit: completeAudit,
      );
      emit(
        AuditReportLoaded(
          audit: completeAudit
              ? current.audit.copyWith(status: 'مكتملة')
              : current.audit,
          report: saved,
          isSaving: false,
          isCompleted: completeAudit || current.isCompleted,
          feedbackMessage: completeAudit
              ? 'تم إنهاء عملية المراجعة وحفظ التقرير بنجاح'
              : 'تم حفظ تقرير مراجعة الجودة بنجاح',
        ),
      );
      return true;
    } catch (_) {
      emit(
        current.copyWith(
          isSaving: false,
          feedbackMessage: 'حدث خطأ أثناء حفظ التقرير',
        ),
      );
      return false;
    }
  }
}
