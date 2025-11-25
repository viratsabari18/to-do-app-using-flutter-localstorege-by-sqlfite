


import 'package:basic_notes_using_offline_storage/models/notes.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'todo_beauty.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE todos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            description TEXT,
            createdAt TEXT,
            isCompleted INTEGER,
            color TEXT,
            category TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertTodo(Todo t) async {
    final db = await database;
    return db.insert('todos', t.toMap());
  }

  Future<List<Todo>> getTodos() async {
    final db = await database;
    final res = await db.query('todos', orderBy: 'id DESC');
    return res.map((e) => Todo.fromMap(e)).toList();
  }

  Future<int> updateTodo(Todo t) async {
    final db = await database;
    return db.update('todos', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<int> deleteTodo(int id) async {
    final db = await database;
    return db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }
}






