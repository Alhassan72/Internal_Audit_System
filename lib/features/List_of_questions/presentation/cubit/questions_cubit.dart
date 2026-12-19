import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/audit_entity.dart';
import '../../domain/entities/question_item_entity.dart';
import '../../domain/usecases/create_or_load_audit_usecase.dart';
import '../../domain/usecases/save_questions_usecase.dart';
import 'questions_state.dart';

class QuestionsCubit extends Cubit<QuestionsState> {
  final CreateOrLoadAuditUseCase createOrLoadAuditUseCase;
  final SaveQuestionsUseCase saveQuestionsUseCase;

  QuestionsCubit({
    required this.createOrLoadAuditUseCase,
    required this.saveQuestionsUseCase,
  }) : super(const QuestionsInitial());

  Future<void> startNewAudit({
    required int auditorId,
    required String auditorName,
    String auditorUsername = '',
    required int departmentId,
    required String departmentName,
    required int processId,
    required String processName,
    required String processCode,
    required String plannedDate,
  }) async {
    emit(const QuestionsLoading());
    try {
      final result = await createOrLoadAuditUseCase.create(
        auditorId: auditorId,
        auditorName: auditorName,
        auditorUsername: auditorUsername,
        departmentId: departmentId,
        departmentName: departmentName,
        processId: processId,
        processName: processName,
        processCode: processCode,
        plannedDate: plannedDate,
      );
      emit(QuestionsLoaded(audit: result.audit, items: result.items));
    } catch (_) {
      emit(const QuestionsError('تعذر إنشاء المراجعة الجديدة في قاعدة البيانات'));
    }
  }

  Future<void> loadExistingAudit(int auditId) async {
    emit(const QuestionsLoading());
    try {
      final result = await createOrLoadAuditUseCase.loadById(auditId);
      emit(QuestionsLoaded(audit: result.audit, items: result.items));
    } catch (_) {
      emit(const QuestionsError('تعذر تحميل بيانات المراجعة'));
    }
  }

  void updateAuditMetadata(AuditEntity updatedAudit) {
    final current = state;
    if (current is! QuestionsLoaded) return;
    emit(
      current.copyWith(
        audit: updatedAudit,
        hasUnsavedChanges: true,
        clearFeedback: true,
      ),
    );
  }

  void addItem() {
    final current = state;
    if (current is! QuestionsLoaded) return;
    final nextNumber = current.items.length + 1;
    final updatedItems = [
      ...current.items,
      QuestionItemEntity(
        auditId: current.audit.id,
        itemNumber: nextNumber,
        requirement: '',
        isCompliant: null,
        physicalEvidence: '',
      ),
    ];
    emit(
      current.copyWith(
        items: updatedItems,
        hasUnsavedChanges: true,
        clearFeedback: true,
      ),
    );
  }

  void updateItem(int index, QuestionItemEntity updated) {
    final current = state;
    if (current is! QuestionsLoaded) return;
    if (index < 0 || index >= current.items.length) return;
    final updatedItems = List<QuestionItemEntity>.from(current.items);
    updatedItems[index] = updated;
    emit(
      current.copyWith(
        items: updatedItems,
        hasUnsavedChanges: true,
        clearFeedback: true,
      ),
    );
  }

  void removeItem(int index) {
    final current = state;
    if (current is! QuestionsLoaded) return;
    if (index < 0 || index >= current.items.length) return;
    final updatedItems = List<QuestionItemEntity>.from(current.items)
      ..removeAt(index);

    final renumbered = <QuestionItemEntity>[
      for (var i = 0; i < updatedItems.length; i++)
        updatedItems[i].copyWith(itemNumber: i + 1),
    ];

    emit(
      current.copyWith(
        items: renumbered,
        hasUnsavedChanges: true,
        clearFeedback: true,
      ),
    );
  }

  Future<bool> save() async {
    final current = state;
    if (current is! QuestionsLoaded) return false;
    emit(current.copyWith(isSaving: true, clearFeedback: true));
    try {
      final result = await saveQuestionsUseCase(
        audit: current.audit,
        items: current.items,
      );
      emit(
        QuestionsLoaded(
          audit: result.audit,
          items: result.items,
          isSaving: false,
          hasUnsavedChanges: false,
          feedbackMessage: 'تم حفظ قائمة الأسئلة بنجاح',
        ),
      );
      return true;
    } catch (_) {
      emit(
        current.copyWith(
          isSaving: false,
          feedbackMessage: 'حدث خطأ أثناء حفظ البيانات',
        ),
      );
      return false;
    }
  }
}
