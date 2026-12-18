import 'package:equatable/equatable.dart';
import '../../../List_of_questions/domain/entities/audit_entity.dart';
import '../../domain/entities/audit_report_entity.dart';

abstract class AuditReportState extends Equatable {
  const AuditReportState();

  @override
  List<Object?> get props => [];
}

class AuditReportInitial extends AuditReportState {
  const AuditReportInitial();
}

class AuditReportLoading extends AuditReportState {
  const AuditReportLoading();
}

class AuditReportLoaded extends AuditReportState {
  final AuditEntity audit;
  final AuditReportEntity report;
  final bool isSaving;
  final String? feedbackMessage;
  final bool isCompleted;

  const AuditReportLoaded({
    required this.audit,
    required this.report,
    this.isSaving = false,
    this.feedbackMessage,
    this.isCompleted = false,
  });

  AuditReportLoaded copyWith({
    AuditEntity? audit,
    AuditReportEntity? report,
    bool? isSaving,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? isCompleted,
  }) {
    return AuditReportLoaded(
      audit: audit ?? this.audit,
      report: report ?? this.report,
      isSaving: isSaving ?? this.isSaving,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
        audit,
        report,
        isSaving,
        feedbackMessage,
        isCompleted,
      ];
}

class AuditReportError extends AuditReportState {
  final String message;

  const AuditReportError(this.message);

  @override
  List<Object?> get props => [message];
}
