import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Stateless wrapper around the local SQLite database.
class DatabaseService {
  DatabaseService({this.dbName = 'risi_chart.db'});

  final String dbName;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;

    final dir = await getDatabasesPath();
    final path = p.join(dir, dbName);
    _database = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects (
            id TEXT PRIMARY KEY,
            root_node_id TEXT NOT NULL,
            name TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE nodes (
            id TEXT PRIMARY KEY,
            project_id TEXT NOT NULL,
            parent_id TEXT,
            slot_index INTEGER NOT NULL,
            title TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            is_done INTEGER NOT NULL DEFAULT 0,
            color_index INTEGER,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (project_id) REFERENCES projects (id) ON DELETE CASCADE
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_nodes_project ON nodes (project_id)',
        );
        await db.execute(
          'CREATE INDEX idx_nodes_parent ON nodes (parent_id)',
        );
      },
    );
    return _database!;
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
