import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';

class ServerConfigSync {
  final AppDatabase database;

  const ServerConfigSync(this.database);

  static const _serverPathKey = 'server_folder_path';
  static const _auditCycleKey = 'current_audit_cycle';
  static const defaultCycle = '2026-H1';

  Future<String> getServerPath() async {
    final db = await database.database;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_serverPathKey],
      limit: 1,
    );
    if (rows.isNotEmpty) return rows.first['value'] as String;

    final docs = await getApplicationDocumentsDirectory();
    final defaultPath = p.join(docs.path, 'GizaAuditsServer');
    await setServerPath(defaultPath);
    return defaultPath;
  }

  Future<void> setServerPath(String path) async {
    final db = await database.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
      [_serverPathKey, path.trim()],
    );
  }

  Future<String> getCurrentCycle() async {
    final db = await database.database;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_auditCycleKey],
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first['value'] as String : defaultCycle;
  }

  Future<void> setCurrentCycle(String cycle) async {
    final db = await database.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
      [_auditCycleKey, cycle.trim()],
    );
  }

  Future<bool> testConnection([String? customPath]) async {
    try {
      final path = customPath ?? await getServerPath();
      for (final sub in ['', 'config', 'audits', 'pdfs']) {
        final dir = Directory(sub.isEmpty ? path : p.join(path, sub));
        if (!await dir.exists()) await dir.create(recursive: true);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> pushConfigToServer() async {
    try {
      final serverPath = await getServerPath();
      if (!await testConnection(serverPath)) return;

      final db = await database.database;
      final payload = {
        'audit_cycle': await getCurrentCycle(),
        'updated_at': DateTime.now().toIso8601String(),
        'users': await db.query('users', orderBy: 'id ASC'),
        'departments': await db.query('departments', orderBy: 'id ASC'),
        'processes': await db.query('processes', orderBy: 'id ASC'),
      };

      final file = File(
        p.join(serverPath, 'config', 'users_and_departments.json'),
      );
      await file.writeAsString(jsonEncode(payload), flush: true);
    } catch (_) {}
  }

  Future<void> pullConfigFromServer() async {
    try {
      final serverPath = await getServerPath();
      final file = File(
        p.join(serverPath, 'config', 'users_and_departments.json'),
      );
      if (!await file.exists()) return;

      final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final cycle = data['audit_cycle'] as String?;
      if (cycle != null && cycle.isNotEmpty) await setCurrentCycle(cycle);

      final db = await database.database;
      await db.transaction((txn) async {
        for (final u in (data['users'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>()) {
          await txn.rawInsert(
            'INSERT OR REPLACE INTO users (id, username, password, full_name, role, title) VALUES (?, ?, ?, ?, ?, ?)',
            [u['id'], u['username'], u['password'], u['full_name'], u['role'], u['title']],
          );
        }
        for (final d in (data['departments'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>()) {
          await txn.rawInsert(
            'INSERT OR REPLACE INTO departments (id, name, icon_key) VALUES (?, ?, ?)',
            [d['id'], d['name'], d['icon_key']],
          );
        }
        for (final pr in (data['processes'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>()) {
          await txn.rawInsert(
            'INSERT OR REPLACE INTO processes (id, department_id, name, code, description) VALUES (?, ?, ?, ?, ?)',
            [pr['id'], pr['department_id'], pr['name'], pr['code'], pr['description']],
          );
        }
      });
    } catch (_) {}
  }
}
