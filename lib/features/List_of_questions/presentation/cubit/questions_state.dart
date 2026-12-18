import 'package:equatable/equatable.dart';
import '../../domain/entities/audit_entity.dart';
import '../../domain/entities/question_item_entity.dart';

abstract class QuestionsState extends Equatable {
  const QuestionsState();

  @override
  List<Object?> get props => [];
}

class QuestionsInitial extends QuestionsState {
  const QuestionsInitial();
}

class QuestionsLoading extends QuestionsState {
  const QuestionsLoading();
}

class QuestionsLoaded extends QuestionsState {
  final AuditEntity audit;
  final List<QuestionItemEntity> items;
  final bool isSaving;
  final String? feedbackMessage;
  final bool hasUnsavedChanges;

  const QuestionsLoaded({
    required this.audit,
    required this.items,
    this.isSaving = false,
    this.feedbackMessage,
    this.hasUnsavedChanges = false,
  });

  QuestionsLoaded copyWith({
    AuditEntity? audit,
    List<QuestionItemEntity>? items,
    bool? isSaving,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? hasUnsavedChanges,
  }) {
    return QuestionsLoaded(
      audit: audit ?? this.audit,
      items: items ?? this.items,
      isSaving: isSaving ?? this.isSaving,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
    );
  }

  @override
  List<Object?> get props => [
        audit,
        items,
        isSaving,
        feedbackMessage,
        hasUnsavedChanges,
      ];
}

class QuestionsError extends QuestionsState {
  final String message;

  const QuestionsError(this.message);

  @override
  List<Object?> get props => [message];
}
