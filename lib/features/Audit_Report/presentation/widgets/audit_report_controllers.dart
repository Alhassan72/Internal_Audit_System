import 'package:flutter/material.dart';

import '../../domain/entities/audit_report_entity.dart';

class AuditReportControllers {
  final processName = TextEditingController();
  final departmentName = TextEditingController();
  final auditTeam = TextEditingController();
  final openingAttendees = TextEditingController();
  final List<TextEditingController> closingAttendees = [];
  final processOwner = TextEditingController();
  final processOwnerTitle = TextEditingController();
  final summary = TextEditingController();
  final positiveNotes = TextEditingController();
  final strengths = TextEditingController();
  final improvement = TextEditingController();

  int? _hydratedId;

  void hydrateIfNeeded(AuditReportEntity report) {
    if (_hydratedId == report.auditId) return;
    _hydratedId = report.auditId;
    processName.text = report.processName;
    departmentName.text = report.departmentName;
    auditTeam.text = report.auditTeam;
    openingAttendees.text = report.openingAttendees;
    processOwner.text = report.processOwner;
    processOwnerTitle.text = report.processOwnerTitle;
    summary.text = report.summary;
    positiveNotes.text = report.positiveNotes;
    strengths.text = report.strengths;
    improvement.text = report.improvementOpportunities;

    for (final c in closingAttendees) {
      c.dispose();
    }
    closingAttendees.clear();
    final lines = report.closingAttendees
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      closingAttendees.addAll([
        TextEditingController(),
        TextEditingController(),
      ]);
    } else {
      closingAttendees.addAll(lines.map((l) => TextEditingController(text: l)));
    }
  }

  AuditReportEntity applyTo(AuditReportEntity current) {
    return current.copyWith(
      processName: processName.text,
      departmentName: departmentName.text,
      auditTeam: auditTeam.text,
      openingAttendees: openingAttendees.text,
      closingAttendees: closingAttendees
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .join('\n'),
      processOwner: processOwner.text,
      processOwnerTitle: processOwnerTitle.text,
      summary: summary.text,
      positiveNotes: positiveNotes.text,
      strengths: strengths.text,
      improvementOpportunities: improvement.text,
    );
  }

  void dispose() {
    for (final c in [
      processName,
      departmentName,
      auditTeam,
      openingAttendees,
      ...closingAttendees,
      processOwner,
      processOwnerTitle,
      summary,
      positiveNotes,
      strengths,
      improvement,
    ]) {
      c.dispose();
    }
  }
}
