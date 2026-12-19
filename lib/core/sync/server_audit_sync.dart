import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../features/Audit_Report/data/models/audit_report_model.dart';
import '../../features/Corrective_Action/data/models/corrective_action_model.dart';
import '../../features/List_of_questions/data/models/audit_model.dart';
import '../../features/List_of_questions/data/models/question_item_model.dart';
import '../database/app_database.dart';
import '../utils/arabic_pdf_service.dart';
import 'server_config_sync.dart';
import 'server_sync_models.dart';

class ServerAuditSync {
  final AppDatabase database;
  final ServerConfigSync configSync;

  const ServerAuditSync(this.database, this.configSync);

  Future<void> pushAuditToServer(int auditId) async {
    try {
      final serverPath = await configSync.getServerPath();
      if (!await configSync.testConnection(serverPath)) return;

      final db = await database.database;
      final auditRows = await db.query(
        'audits',
        where: 'id = ?',
        whereArgs: [auditId],
        limit: 1,
      );
      if (auditRows.isEmpty) return;

      final audit = AuditModel.fromMap(auditRows.first);
      final itemRows = await db.query(
        'question_items',
        where: 'audit_id = ?',
        whereArgs: [auditId],
        orderBy: 'item_number ASC',
      );
      final items = itemRows.map(QuestionItemModel.fromMap).toList();
      final reportRows = await db.query(
        'audit_reports',
        where: 'audit_id = ?',
        whereArgs: [auditId],
        limit: 1,
      );
      final report = reportRows.isNotEmpty
          ? AuditReportModel.fromMap(reportRows.first)
          : null;
      final carRows = await db.query(
        'corrective_actions',
        where: 'audit_id = ?',
        whereArgs: [auditId],
      );
      final cars = carRows.map(CorrectiveActionModel.fromMap).toList();

      final pdfDir = Directory(p.join(serverPath, 'pdfs', audit.auditNumber));
      await pdfDir.create(recursive: true);

      final f06Path = p.join(pdfDir.path, 'QSE04_F06.pdf');
      await File(f06Path).writeAsBytes(
        await ArabicPdfService.generateChecklistPdf(audit: audit, items: items),
        flush: true,
      );

      String? f10Path;
      if (report != null) {
        f10Path = p.join(pdfDir.path, 'QSE04_F10.pdf');
        await File(f10Path).writeAsBytes(
          await ArabicPdfService.generateAuditReportPdf(
            audit: audit,
            report: report,
          ),
          flush: true,
        );
      }

      String? carPath;
      if (cars.isNotEmpty) {
        carPath = p.join(
          pdfDir.path,
          'QSE03_F01_${cars.first.requestNumber}.pdf',
        );
        await File(carPath).writeAsBytes(
          await ArabicPdfService.generateCorrectiveActionPdf(
            request: cars.first,
          ),
          flush: true,
        );
      }

      final username = audit.auditorUsername.isNotEmpty
          ? audit.auditorUsername
          : 'user_${audit.auditorId}';

      final payload = {
        'audit': audit.toMap(),
        'questions_count': items.length,
        'non_conformities_count': items
            .where((i) => i.isCompliant == false)
            .length,
        'has_report': report != null,
        'checklist_pdf': f06Path,
        'report_pdf': f10Path,
        'car_pdf': carPath,
        'items': itemRows,
        'report': reportRows.isNotEmpty ? reportRows.first : null,
        'corrective_actions': carRows,
      };

      await File(
        p.join(serverPath, 'audits', '${username}_${audit.auditNumber}.json'),
      ).writeAsString(jsonEncode(payload), flush: true);

      await db.update(
        'audits',
        {'sync_status': 'synced'},
        where: 'id = ?',
        whereArgs: [auditId],
      );
    } catch (_) {}
  }

  Future<void> syncPendingAudits() async {
    final db = await database.database;
    final pending = await db.query(
      'audits',
      columns: ['id'],
      where: "sync_status != 'synced'",
    );
    for (final row in pending) {
      final id = row['id'] as int?;
      if (id != null) await pushAuditToServer(id);
    }
  }

  Future<Map<int, LockedProcessInfo>>
  getLockedProcessesForCurrentCycle() async {
    final cycle = await configSync.getCurrentCycle();
    final locked = <int, LockedProcessInfo>{};

    final db = await database.database;
    for (final row in await db.query(
      'audits',
      where: 'audit_cycle = ?',
      whereArgs: [cycle],
    )) {
      _putLock(locked, row);
    }

    try {
      final serverPath = await configSync.getServerPath();
      final auditsDir = Directory(p.join(serverPath, 'audits'));
      if (await auditsDir.exists()) {
        await for (final entity in auditsDir.list()) {
          if (entity is File && entity.path.endsWith('.json')) {
            final data =
                jsonDecode(await entity.readAsString()) as Map<String, dynamic>;
            final auditMap = data['audit'] as Map<String, dynamic>?;
            if (auditMap != null && auditMap['audit_cycle'] == cycle) {
              _putLock(locked, auditMap);
            }
          }
        }
      }
    } catch (_) {}

    return locked;
  }

  void _putLock(Map<int, LockedProcessInfo> map, Map<String, dynamic> a) {
    final pid = a['process_id'] as int;
    map[pid] = LockedProcessInfo(
      processId: pid,
      auditorName: a['auditor_name'] as String,
      auditorUsername: (a['auditor_username'] as String?) ?? '',
      auditNumber: a['audit_number'] as String,
      status: a['status'] as String,
    );
  }

  Future<List<ServerAuditSummary>> loadAllAuditsForManager() async {
    final byNumber = <String, ServerAuditSummary>{};
    try {
      final serverPath = await configSync.getServerPath();
      final auditsDir = Directory(p.join(serverPath, 'audits'));
      if (await auditsDir.exists()) {
        await for (final entity in auditsDir.list()) {
          if (entity is File && entity.path.endsWith('.json')) {
            final data =
                jsonDecode(await entity.readAsString()) as Map<String, dynamic>;
            final a = data['audit'] as Map<String, dynamic>?;
            if (a == null) continue;
            final num = a['audit_number'] as String;
            byNumber[num] = ServerAuditSummary(
              auditNumber: num,
              auditorName: a['auditor_name'] as String,
              auditorUsername: (a['auditor_username'] as String?) ?? '',
              departmentName: a['department_name'] as String,
              processName: a['process_name'] as String,
              processCode: a['process_code'] as String,
              plannedDate: a['planned_date'] as String,
              status: a['status'] as String,
              auditCycle:
                  (a['audit_cycle'] as String?) ??
                  ServerConfigSync.defaultCycle,
              updatedAt: a['updated_at'] as String,
              questionsCount: (data['questions_count'] as int?) ?? 0,
              hasReport: (data['has_report'] as bool?) ?? false,
              nonConformitiesCount:
                  (data['non_conformities_count'] as int?) ?? 0,
              checklistPdfPath: data['checklist_pdf'] as String?,
              reportPdfPath: data['report_pdf'] as String?,
              carPdfPath: data['car_pdf'] as String?,
            );
          }
        }
      }
    } catch (_) {}

    return byNumber.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> pushCorrectiveActionToServer(CorrectiveActionModel car) async {
    try {
      final serverPath = await configSync.getServerPath();
      if (!await configSync.testConnection(serverPath)) return;

      final carsDir = Directory(p.join(serverPath, 'cars'));
      await carsDir.create(recursive: true);

      final userKey = car.requesterUsername.isNotEmpty
          ? car.requesterUsername
          : 'user';
      final file = File(
        p.join(carsDir.path, '${userKey}_${car.requestNumber}.json'),
      );
      await file.writeAsString(jsonEncode(car.toMap()), flush: true);
    } catch (_) {}
  }

  Future<List<CorrectiveActionModel>>
  loadAllCorrectiveActionsFromServer() async {
    final byReqNum = <String, CorrectiveActionModel>{};
    try {
      final serverPath = await configSync.getServerPath();
      final carsDir = Directory(p.join(serverPath, 'cars'));
      if (await carsDir.exists()) {
        await for (final entity in carsDir.list()) {
          if (entity is File && entity.path.endsWith('.json')) {
            final data =
                jsonDecode(await entity.readAsString()) as Map<String, dynamic>;
            final model = CorrectiveActionModel.fromMap(data);
            byReqNum[model.requestNumber] = model;
          }
        }
      }
    } catch (_) {}
    final list = byReqNum.values.toList()
      ..sort((a, b) => b.requestNumber.compareTo(a.requestNumber));
    return list;
  }

  Future<List<AuditModel>> loadAllSavedAuditsMerged() async {
    final db = await database.database;
    final localRows = await db.query('audits', orderBy: 'id DESC');
    final byNum = <String, AuditModel>{
      for (final r in localRows)
        (r['audit_number'] as String): AuditModel.fromMap(r),
    };

    try {
      final serverPath = await configSync.getServerPath();
      final auditsDir = Directory(p.join(serverPath, 'audits'));
      if (await auditsDir.exists()) {
        await for (final entity in auditsDir.list()) {
          if (entity is File && entity.path.endsWith('.json')) {
            final data =
                jsonDecode(await entity.readAsString()) as Map<String, dynamic>;
            final a = data['audit'] as Map<String, dynamic>?;
            if (a == null) continue;
            final num = a['audit_number'] as String;
            if (!byNum.containsKey(num)) {
              byNum[num] = AuditModel.fromMap({...a, 'id': null});
            }
          }
        }
      }
    } catch (_) {}

    final list = byNum.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Future<int?> ensureAuditInLocalDb(AuditModel audit) async {
    if (audit.id != null) return audit.id;
    final db = await database.database;
    final existing = await db.query(
      'audits',
      columns: ['id'],
      where: 'audit_number = ?',
      whereArgs: [audit.auditNumber],
      limit: 1,
    );
    if (existing.isNotEmpty) return existing.first['id'] as int;

    try {
      final serverPath = await configSync.getServerPath();
      final auditsDir = Directory(p.join(serverPath, 'audits'));
      if (!await auditsDir.exists()) return null;

      await for (final entity in auditsDir.list()) {
        if (entity is File && entity.path.endsWith('.json')) {
          final data =
              jsonDecode(await entity.readAsString()) as Map<String, dynamic>;
          final a = data['audit'] as Map<String, dynamic>?;
          if (a == null || a['audit_number'] != audit.auditNumber) continue;

          return await db.transaction((txn) async {
            final auditMap = Map<String, dynamic>.from(a)..remove('id');
            final newAuditId = await txn.insert('audits', auditMap);

            final items = (data['items'] as List<dynamic>? ?? [])
                .cast<Map<String, dynamic>>();
            for (final item in items) {
              final itemMap = Map<String, dynamic>.from(item)
                ..remove('id')
                ..['audit_id'] = newAuditId;
              await txn.insert('question_items', itemMap);
            }

            final report = data['report'] as Map<String, dynamic>?;
            if (report != null) {
              final repMap = Map<String, dynamic>.from(report)
                ..remove('id')
                ..['audit_id'] = newAuditId;
              await txn.insert('audit_reports', repMap);
            }

            final cars = (data['corrective_actions'] as List<dynamic>? ?? [])
                .cast<Map<String, dynamic>>();
            for (final car in cars) {
              final carMap = Map<String, dynamic>.from(car)
                ..remove('id')
                ..['audit_id'] = newAuditId;
              await txn.insert(
                'corrective_actions',
                carMap,
                conflictAlgorithm: ConflictAlgorithm.ignore,
              );
            }
            return newAuditId;
          });
        }
      }
    } catch (_) {}
    return null;
  }
}
