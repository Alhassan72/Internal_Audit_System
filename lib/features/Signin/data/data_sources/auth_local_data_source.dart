import '../../../../core/database/app_database.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<UserModel?> authenticate({
    required String username,
    required String password,
  });
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final AppDatabase database;

  const AuthLocalDataSourceImpl(this.database);

  @override
  Future<UserModel?> authenticate({
    required String username,
    required String password,
  }) async {
    final db = await database.database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }
}
