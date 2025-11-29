import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/visit.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB("doctor_visits.db");
    return _db!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          email TEXT UNIQUE,
          password TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE visits(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER,
          date TEXT,
          time TEXT,
          type TEXT,
          diagnosis TEXT
        )
      ''');
    });
  }

  // ---------- USERS ----------
  Future<int?> login(String email, String password) async {
    final db = await database;
    final result = await db.query(
      "users",
      where: "email = ? AND password = ?",
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) return result.first["id"] as int;
    return null;
  }

  Future<int> register(User user) async {
    final db = await database;
    return await db.insert("users", user.toMap());
  }

  Future<User?> getUser(int id) async {
    final db = await database;
    final result = await db.query("users", where: "id = ?", whereArgs: [id]);
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update("users", user.toMap(),
        where: "id = ?", whereArgs: [user.id]);
  }

  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.delete("users", where: "id = ?", whereArgs: [id]);
    await db.delete("visits", where: "user_id = ?", whereArgs: [id]);
  }

  // ---------- VISITS ----------
  Future<List<Visit>> getVisits(int userId) async {
    final db = await database;
    final result = await db.query(
      "visits",
      where: "user_id = ?",
      whereArgs: [userId],
    );
    return result.map((e) => Visit.fromMap(e)).toList();
  }

  Future<int> insertVisit(Visit visit) async {
    final db = await database;
    return await db.insert("visits", visit.toMap());
  }

  Future<int> updateVisit(Visit visit) async {
    final db = await database;
    return await db.update("visits", visit.toMap(),
        where: "id = ?", whereArgs: [visit.id]);
  }

  Future<int> deleteVisit(int id) async {
    final db = await database;
    return await db.delete("visits", where: "id = ?", whereArgs: [id]);
  }
}
