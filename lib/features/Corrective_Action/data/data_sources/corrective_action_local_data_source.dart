import 'dart:async';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/server_sync_service.dart';
import '../../domain/entities/corrective_action_entity.dart';
import '../models/corrective_action_model.dart';

abstract class CorrectiveActionLocalDataSource {
  Future<List<CorrectiveActionModel>> getAllRequests({
    String? requesterUsername,
    bool isManager = false,
  });

  Future<CorrectiveActionModel> createDraft({
    int? auditId,
    String? auditNumber,
    String? requesterName,
    String? requesterUsername,
    String? initialDescription,
  });

  Future<CorrectiveActionModel> saveRequest(CorrectiveActionEntity entity);
}

class CorrectiveActionLocalDataSourceImpl
    implements CorrectiveActionLocalDataSource {
  final AppDatabase database;
  final ServerSyncService? syncService;

  const CorrectiveActionLocalDataSourceImpl(this.database, [this.syncService]);

  @override
  Future<List<CorrectiveActionModel>> getAllRequests({
    String? requesterUsername,
    bool isManager = false,
  }) async {
    final db = await database.database;
    if (isManager) {
      final localRows = await db.query('corrective_actions', orderBy: 'id DESC');
      final localList = localRows.map(CorrectiveActionModel.fromMap).toList();
      final serverList =
          await syncService?.loadAllCorrectiveActionsFromServer() ?? const [];
      final byNum = <String, CorrectiveActionModel>{
        for (final c in localList) c.requestNumber: c,
        for (final c in serverList) c.requestNumber: c,
      };
      return byNum.values.toList()
        ..sort((a, b) => b.requestNumber.compareTo(a.requestNumber));
    }

    final rows = requesterUsername != null && requesterUsername.isNotEmpty
        ? await db.query(
            'corrective_actions',
            where: 'requester_username = ?',
            whereArgs: [requesterUsername],
            orderBy: 'id DESC',
          )
        : await db.query('corrective_actions', orderBy: 'id DESC');
    return rows.map(CorrectiveActionModel.fromMap).toList();
  }

  @override
  Future<CorrectiveActionModel> createDraft({
    int? auditId,
    String? auditNumber,
    String? requesterName,
    String? requesterUsername,
    String? initialDescription,
  }) async {
    final db = await database.database;
    final countRows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM corrective_actions',
    );
    final seq = ((countRows.first['cnt'] as int?) ?? 0) + 1001;
    final now = DateTime.now();
    final today =
        '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
    final nowIso = now.toIso8601String();

    final draft = CorrectiveActionModel(
      auditId: auditId,
      requestNumber: '$seq',
      requestDate: today,
      sourceInternalAudit: auditId != null,
      sourceInternalAuditNo: auditNumber ?? '',
      nonConformityDescription: initialDescription ?? '',
      requesterName: requesterName ?? '',
      requesterUsername: requesterUsername ?? '',
      createdAt: nowIso,
      updatedAt: nowIso,
    );

    final id = await db.insert('corrective_actions', draft.toMap());
    final saved = CorrectiveActionModel.fromEntity(draft.copyWith(id: id));
    if (syncService != null) {
      unawaited(syncService!.pushCorrectiveActionToServer(saved));
    }
    return saved;
  }

  @override
  Future<CorrectiveActionModel> saveRequest(
    CorrectiveActionEntity entity,
  ) async {
    final db = await database.database;
    final nowIso = DateTime.now().toIso8601String();
    final model = CorrectiveActionModel.fromEntity(
      entity.copyWith(updatedAt: nowIso),
    );

    if (model.id == null) {
      final id = await db.insert('corrective_actions', model.toMap());
      final saved = CorrectiveActionModel.fromEntity(model.copyWith(id: id));
      if (syncService != null) {
        unawaited(syncService!.pushCorrectiveActionToServer(saved));
        if (saved.auditId != null) {
          unawaited(syncService!.pushAuditToServer(saved.auditId!));
        }
      }
      return saved;
    }

    await db.update(
      'corrective_actions',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
    if (syncService != null) {
      unawaited(syncService!.pushCorrectiveActionToServer(model));
      if (model.auditId != null) {
        unawaited(syncService!.pushAuditToServer(model.auditId!));
      }
    }
    return model;
  }
}
