import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import 'user_repository.dart';

class SqliteUserRepository implements UserRepository {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final pathString = join(dbPath, 'user_manager.db');
    return await openDatabase(
      pathString,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fullName TEXT NOT NULL,
            email TEXT NOT NULL,
            avatar TEXT NOT NULL
          )
        ''');
      },
    );
  }

  @override
  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users');
    return List.generate(maps.length, (i) {
      return UserModel(
        id: maps[i]['id'] as int,
        fullName: maps[i]['fullName'] as String,
        email: maps[i]['email'] as String,
        avatar: maps[i]['avatar'] as String,
      );
    });
  }

  @override
  Future<void> addUser(UserModel user) async {
    final db = await database;
    await db.insert(
      'users',
      {
        'fullName': user.fullName,
        'email': user.email,
        'avatar': user.avatar,
      },
    );
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final db = await database;
    await db.update(
      'users',
      {
        'fullName': user.fullName,
        'email': user.email,
        'avatar': user.avatar,
      },
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  @override
  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
