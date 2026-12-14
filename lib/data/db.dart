import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import '../models/student.dart';

class AppDb {
  static Database? _db;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
    _db = await openDatabase(
      join(await getDatabasesPath(), 'attendance_v3.db'),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        await db.execute(
            'CREATE TABLE students(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, roll TEXT NOT NULL UNIQUE, section TEXT)');
        await db.execute(
            'CREATE TABLE attendance(id INTEGER PRIMARY KEY AUTOINCREMENT, student_id INTEGER NOT NULL, date TEXT NOT NULL, status TEXT NOT NULL, UNIQUE(student_id, date), FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE CASCADE)');
      },
    );
    return _db!;
  }

  static Future<List<Student>> students() async {
    final rows = await (await instance).rawQuery('''
      SELECT s.id, s.name, s.roll, s.section,
        COALESCE(SUM(a.status='Present'),0) p,
        COALESCE(SUM(a.status='Absent'),0) ab
      FROM students s LEFT JOIN attendance a ON a.student_id = s.id
      GROUP BY s.id ORDER BY s.roll''');
    return rows.map(Student.fromMap).toList();
  }

  /// Throws if the roll number already exists.
  static Future<void> saveStudent(String name, String roll, String section,
      {int? id}) async {
    final db = await instance;
    final v = {'name': name, 'roll': roll, 'section': section};
    if (id == null) {
      await db.insert('students', v);
    } else {
      await db.update('students', v, where: 'id=?', whereArgs: [id]);
    }
  }

  static Future<void> deleteStudent(int id) async =>
      (await instance).delete('students', where: 'id=?', whereArgs: [id]);

  static Future<void> mark(int studentId, String date, String status) async =>
      (await instance).insert(
          'attendance',
          {'student_id': studentId, 'date': date, 'status': status},
          conflictAlgorithm: ConflictAlgorithm.replace);

  static Future<void> clear(int studentId, String date) async =>
      (await instance).delete('attendance',
          where: 'student_id=? AND date=?', whereArgs: [studentId, date]);

  /// Marks every student with [status] for [date].
  static Future<void> markAll(String date, String status) async =>
      (await instance).rawInsert(
          'INSERT OR REPLACE INTO attendance(student_id, date, status) SELECT id, ?, ? FROM students',
          [date, status]);

  static Future<Map<int, String>> dayRecords(String date) async {
    final rows = await (await instance)
        .query('attendance', where: 'date=?', whereArgs: [date]);
    return {for (final r in rows) r['student_id'] as int: r['status'] as String};
  }

  /// One row per date: date, p (present count), ab (absent count).
  static Future<List<Map<String, Object?>>> dateSummary() async =>
      (await instance).rawQuery('''
        SELECT date, SUM(status='Present') p, SUM(status='Absent') ab
        FROM attendance GROUP BY date ORDER BY date DESC''');

  static Future<void> seedDemo() async {
    for (final s in [
      ('Aarav Sharma', '001', 'A'),
      ('Diya Patel', '002', 'A'),
      ('Imran Khan', '003', 'A'),
      ('Meera Nair', '004', 'B'),
      ('Rohan Das', '005', 'B'),
      ('Sana Fatima', '006', 'B'),
    ]) {
      await saveStudent(s.$1, s.$2, s.$3);
    }
  }
}