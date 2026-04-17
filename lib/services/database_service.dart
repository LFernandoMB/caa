import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static const _databaseName = 'caa_app.db';
  static const _databaseVersion = 1;

  Database? _database;

  Future<void> initialize() async {
    await database;
  }

  Future<Database> get database async {
    return _database ??= await _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();

    return openDatabase(
      p.join(databasePath, _databaseName),
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seedDatabase(db);
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        image_path TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        text TEXT NOT NULL,
        image_path TEXT,
        sort_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY(category_id) REFERENCES categories(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _seedDatabase(Database db) async {
    final rotinaId = await db.insert('categories', {
      'name': 'Rotina',
      'color_value': 0xFF66A3FF,
      'image_path': null,
    });

    final sentimentosId = await db.insert('categories', {
      'name': 'Sentimentos',
      'color_value': 0xFFFFC266,
      'image_path': null,
    });

    final alimentosId = await db.insert('categories', {
      'name': 'Alimentos',
      'color_value': 0xFF78D6BA,
      'image_path': null,
    });

    await db.insert('cards', {
      'category_id': rotinaId,
      'text': 'Quero brincar',
      'image_path': null,
      'sort_order': 0,
    });
    await db.insert('cards', {
      'category_id': rotinaId,
      'text': 'Hora do banho',
      'image_path': null,
      'sort_order': 1,
    });
    await db.insert('cards', {
      'category_id': sentimentosId,
      'text': 'Estou feliz',
      'image_path': null,
      'sort_order': 0,
    });
    await db.insert('cards', {
      'category_id': sentimentosId,
      'text': 'Estou cansado',
      'image_path': null,
      'sort_order': 1,
    });
    await db.insert('cards', {
      'category_id': alimentosId,
      'text': 'Quero agua',
      'image_path': null,
      'sort_order': 0,
    });
  }
}
