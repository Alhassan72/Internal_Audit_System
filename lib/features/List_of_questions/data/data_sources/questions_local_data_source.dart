import 'dart:async';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/server_sync_service.dart';
import '../../domain/entities/audit_entity.dart';
import '../../domain/entities/question_item_entity.dart';
import '../../domain/repositories/questions_repository.dart';
import '../models/audit_model.dart';
import '../models/question_item_model.dart';

abstract class QuestionsLocalDataSource {
  Future<AuditWithQuestions> createAudit({
    required int auditorId,
    required String auditorName,
    String auditorUsername = '',
    required int departmentId,
    required String departmentName,
    required int processId,
    required String processName,
    required String processCode,
    required String plannedDate,
  });

  Future<AuditWithQuestions> loadAuditById(int auditId);

  Future<AuditWithQuestions> saveAuditAndQuestions({
    required AuditEntity audit,
    required List<QuestionItemEntity> items,
  });

  Future<List<AuditModel>> getUserAudits(int auditorId);
}

class QuestionsLocalDataSourceImpl implements QuestionsLocalDataSource {
  final AppDatabase database;
  final ServerSyncService? syncService;

  const QuestionsLocalDataSourceImpl(this.database, [this.syncService]);

  @override
  Future<AuditWithQuestions> createAudit({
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
    final db = await database.database;
    final now = DateTime.now();
    final nowIso = now.toIso8601String();
    final cycle = (await syncService?.getCurrentCycle()) ?? '2026-H1';

    final countRows = await db.rawQuery('SELECT COUNT(*) AS cnt FROM audits');
    final nextSeq = ((countRows.first['cnt'] as int?) ?? 0) + 1;
    final prefix = auditorUsername.isNotEmpty
        ? auditorUsername.toUpperCase().substring(
            0,
            auditorUsername.length >= 2 ? 2 : 1,
          )
        : 'IA';
    final auditNumber =
        '$prefix-${now.year}-${nextSeq.toString().padLeft(3, '0')}';

    final auditModel = AuditModel(
      auditNumber: auditNumber,
      auditorId: auditorId,
      auditorName: auditorName,
      auditorUsername: auditorUsername,
      departmentId: departmentId,
      departmentName: departmentName,
      processId: processId,
      processName: processName,
      processCode: processCode,
      plannedDate: plannedDate,
      actualDate: plannedDate,
      auditeeName: '',
      status: 'قائمة الأسئلة قيد التنفيذ',
      auditCycle: cycle,
      syncStatus: 'pending',
      createdAt: nowIso,
      updatedAt: nowIso,
    );

    final auditId = await db.insert('audits', auditModel.toMap());
    final savedAudit = auditModel.copyWith(id: auditId);

    const initialItem = QuestionItemModel(
      itemNumber: 1,
      requirement: '',
      isCompliant: null,
      physicalEvidence: '',
    );
    final itemId = await db.insert('question_items', initialItem.toMap(auditId));
    final savedItem = initialItem.copyWith(id: itemId, auditId: auditId);

    if (syncService != null) {
      unawaited(syncService!.pushAuditToServer(auditId));
    }

    return AuditWithQuestions(audit: savedAudit, items: [savedItem]);
  }

  @override
  Future<AuditWithQuestions> loadAuditById(int auditId) async {
    final db = await database.database;
    final auditMaps = await db.query(
      'audits',
      where: 'id = ?',
      whereArgs: [auditId],
      limit: 1,
    );
    final audit = AuditModel.fromMap(auditMaps.first);

    final itemMaps = await db.query(
      'question_items',
      where: 'audit_id = ?',
      whereArgs: [auditId],
      orderBy: 'item_number ASC',
    );
    final items = itemMaps.map(QuestionItemModel.fromMap).toList();

    return AuditWithQuestions(audit: audit, items: items);
  }

  @override
  Future<AuditWithQuestions> saveAuditAndQuestions({
    required AuditEntity audit,
    required List<QuestionItemEntity> items,
  }) async {
    final db = await database.database;
    final nowIso = DateTime.now().toIso8601String();
    final updatedAudit = AuditModel.fromEntity(
      audit.copyWith(updatedAt: nowIso, syncStatus: 'pending'),
    );

    final auditId = updatedAudit.id!;
    await db.transaction((txn) async {
      await txn.update(
        'audits',
        updatedAudit.toMap(),
        where: 'id = ?',
        whereArgs: [auditId],
      );

      await txn.delete(
        'question_items',
        where: 'audit_id = ?',
        whereArgs: [auditId],
      );

      for (var i = 0; i < items.length; i++) {
        final normalized = QuestionItemModel.fromEntity(
          items[i].copyWith(auditId: auditId, itemNumber: i + 1),
        );
        await txn.insert('question_items', normalized.toMap(auditId));
      }
    });

    if (syncService != null) {
      unawaited(syncService!.pushAuditToServer(auditId));
    }

    return loadAuditById(auditId);
  }

  @override
  Future<List<AuditModel>> getUserAudits(int auditorId) async {
    final db = await database.database;
    final rows = await db.query(
      'audits',
      where: 'auditor_id = ?',
      whereArgs: [auditorId],
      orderBy: 'id DESC',
    );
    return rows.map(AuditModel.fromMap).toList();
  }
}
