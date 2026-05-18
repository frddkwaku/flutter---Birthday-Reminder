import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static const String tableBirthday = 'birthday';
  static const String columnId = 'id';
  static const String columnName = 'name';
  static const String columnBirthdate = 'birthdate';
  static const String columnPosition = 'position';
  static const String columnImagePath = 'imagepath';
  static const String columnCreatedAt = 'created_at';

  Future<int> insertBirthday(Map<String, dynamic> birthday) async =>
      await insertUser(birthday);

  Future<List<Map<String, dynamic>>> getAllBirthday() async {
    return await getAllUsers();
  }

  Future<int> updateBirthday(int id, Map<String, dynamic> updates) async =>
      await updateUser(id, updates);

  Future<int> deleteBirthday(int id) async => await DeleteUserById(id);

  static final DatabaseHelper _instance = DatabaseHelper.internal();
  static Database? _database;

  DatabaseHelper.internal();
  factory DatabaseHelper() {
    return _instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'myBirthDayDatabase.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableBirthday(
      $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
      $columnName TEXT NOT NULL,
      $columnBirthdate INTEGER NOT NULL,
      $columnPosition TEXT ,
      $columnImagePath TEXT ,
      $columnCreatedAt INTEGER DEFAULT (strftime('%s', 'now'))
      )''');
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
    }
  }

  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;

    return await db.insert(
      tableBirthday,
      user,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  //GET ALL  USER
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;

    return await db.query(tableBirthday, orderBy: '$columnCreatedAt DESC');
  }

  Future<Map<String, dynamic>?> getUser(int id) async {
    final db = await database;

    // Query for a specific user
    final results = await db.query(
      tableBirthday,
      where: 'id = ?',
      whereArgs: [id],
    );

    // Return the first result or null if not found
    return results.isNotEmpty ? results.first : null;
  }

  Future<List<Map<String, dynamic>>> getUserByName(String name) async {
    final db = await database;

    return await db.query(
      tableBirthday,
      where: '$columnName LIKE ?',
      whereArgs: ['%name%'],
    );
  }

  //UPDATE
  Future<int> updateUser(int id, Map<String, dynamic> updates) async {
    final db = await database;

    return db.update(
      tableBirthday,
      updates,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateNameById(int id, String newName) async {
    final db = await database;

    return db.update(
      tableBirthday,
      {columnName: newName},
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllUsers() async {
    final db = await database;

    return await db.delete(tableBirthday);
  }

  Future<int> DeleteUserById(int id) async {
    final db = await database;

    return await db.delete(tableBirthday, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countAllUser() async {
    final db = await database;

    final results = await db.rawQuery('SELECT COUNT(*) FROM $tableBirthday');
    return Sqflite.firstIntValue(results) ?? 0;
  }
}
