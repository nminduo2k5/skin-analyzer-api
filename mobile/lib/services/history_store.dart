import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/analysis_history.dart';
import 'image_store.dart';

/// Nơi lưu lịch sử phân tích.
abstract class HistoryStore {
  /// Mới nhất trước.
  Future<List<AnalysisHistory>> getAll();
  Future<int> insert(AnalysisHistory history);
  Future<void> delete(int id);
  Future<void> clear();
}

/// Lưu trong bộ nhớ: dùng cho web (khi phát triển) và cho test.
class MemoryHistoryStore implements HistoryStore {
  final List<AnalysisHistory> _items = [];
  int _nextId = 1;

  @override
  Future<List<AnalysisHistory>> getAll() async {
    final list = List<AnalysisHistory>.from(_items);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<int> insert(AnalysisHistory history) async {
    final id = _nextId++;
    _items.add(history.copyWith(id: id));
    return id;
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((h) => h.id == id);
  }

  @override
  Future<void> clear() async {
    _items.clear();
  }
}

/// Lưu bằng SQLite trên thiết bị.
class SqliteHistoryStore implements HistoryStore {
  static const _table = 'analysis_history';

  // Không đọc cột annotatedImage: ở phiên bản 1 cột này chứa ảnh base64 và có
  // thể làm một dòng vượt giới hạn 2MB của CursorWindow trên Android.
  static const _columns = [
    'id',
    'uid',
    'imagePath',
    'annotatedPath',
    'score',
    'totalIssues',
    'results',
    'createdAt',
  ];

  Future<Database>? _opening;

  Future<Database> get _db => _opening ??= _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'skin_analysis.db');
    return openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            uid TEXT NOT NULL DEFAULT '',
            imagePath TEXT NOT NULL,
            annotatedImage TEXT NOT NULL DEFAULT '',
            annotatedPath TEXT NOT NULL DEFAULT '',
            score INTEGER NOT NULL,
            totalIssues INTEGER NOT NULL,
            results TEXT NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE $_table ADD COLUMN annotatedPath TEXT NOT NULL DEFAULT ''",
          );
          await _moveLegacyImagesToFiles(db);
        }
        if (oldVersion < 3) {
          // Mã đồng bộ cho tài khoản; cấp mã cho các lần phân tích cũ.
          await db.execute(
            "ALTER TABLE $_table ADD COLUMN uid TEXT NOT NULL DEFAULT ''",
          );
          final rows = await db.query(_table, columns: ['id']);
          for (final row in rows) {
            await db.update(
              _table,
              {'uid': newHistoryUid()},
              where: 'id = ?',
              whereArgs: [row['id']],
            );
          }
        }
      },
    );
  }

  /// Phiên bản 1 lưu ảnh kết quả dạng base64 ngay trong cơ sở dữ liệu.
  /// Chuyển từng ảnh ra tệp; ảnh nào không đọc được thì bỏ.
  static Future<void> _moveLegacyImagesToFiles(Database db) async {
    final ids = await db.query(_table, columns: ['id']);
    for (final row in ids) {
      final id = row['id'] as int;
      var annotatedPath = '';
      try {
        final rows = await db.query(
          _table,
          columns: ['annotatedImage'],
          where: 'id = ?',
          whereArgs: [id],
        );
        final b64 = rows.first['annotatedImage'] as String? ?? '';
        if (b64.isNotEmpty) {
          annotatedPath = await ImageStore.save(
            'legacy_${id}_annotated.jpg',
            base64Decode(b64),
          );
        }
      } catch (_) {
        annotatedPath = '';
      }
      await db.update(
        _table,
        {'annotatedImage': '', 'annotatedPath': annotatedPath},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  @override
  Future<List<AnalysisHistory>> getAll() async {
    final db = await _db;
    final rows = await db.query(
      _table,
      columns: _columns,
      orderBy: 'createdAt DESC',
    );
    return rows.map(AnalysisHistory.fromMap).toList();
  }

  @override
  Future<int> insert(AnalysisHistory history) async {
    final db = await _db;
    final map = history.toMap()..remove('id');
    return db.insert(_table, map);
  }

  @override
  Future<void> delete(int id) async {
    final db = await _db;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> clear() async {
    final db = await _db;
    await db.delete(_table);
  }
}
