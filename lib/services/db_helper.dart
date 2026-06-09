import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/laporan.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  static Database? _database;
  factory DbHelper() => _instance;
  DbHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pelaporan.db');
    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE laporan(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          judul TEXT NOT NULL, deskripsi TEXT NOT NULL,
          latitude REAL NOT NULL, longitude REAL NOT NULL,
          fotoPath TEXT NOT NULL, tanggal TEXT NOT NULL
        )
      ''');
    });
  }

  Future<int> insert(Laporan l) async {
    final db = await database;
    return await db.insert('laporan', l.toMap());
  }

  Future<List<Laporan>> getAll() async {
    final db = await database;
    final maps = await db.query('laporan', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => Laporan.fromMap(maps[i]));
  }

  Future<void> delete(int id) async {
    final db = await database;
    await db.delete('laporan', where: 'id = ?', whereArgs: [id]);
  }
}