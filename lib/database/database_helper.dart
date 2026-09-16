import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/turno.dart';
import '../models/registro.dart';

import 'package:path_provider/path_provider.dart';

import 'dart:io';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'polin.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // Crear tabla de turnos
    await db.execute('''
      CREATE TABLE turnos (
        id TEXT PRIMARY KEY,
        nombre_trabajador TEXT NOT NULL,
        fecha_inicio TEXT NOT NULL,
        fecha_fin TEXT,
        estado TEXT NOT NULL
      )
    ''');

    // Crear tabla de registros vinculada al turno
    await db.execute('''
      CREATE TABLE registros (
        id TEXT PRIMARY KEY,
        turno_id TEXT NOT NULL,
        fecha_hora_entrada TEXT NOT NULL,
        estado TEXT NOT NULL,
        FOREIGN KEY (turno_id) REFERENCES turnos (id) ON DELETE CASCADE
      )
    ''');
  }

  // ===== OPERACIONES DE TURNOS =====

  Future<int> insertTurno(Turno turno) async {
    final db = await database;
    return await db.insert('turnos', turno.toMap());
  }

  Future<List<Turno>> getTurnos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('turnos');
    return List.generate(maps.length, (i) => Turno.fromMap(maps[i]));
  }

  Future<Turno?> getTurnoActivo() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'turnos',
      where: 'estado = ?',
      whereArgs: ['activo'],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Turno.fromMap(maps.first);
  }

  Future<int> updateTurno(Turno turno) async {
    final db = await database;
    return await db.update(
      'turnos',
      turno.toMap(),
      where: 'id = ?',
      whereArgs: [turno.id],
    );
  }

  Future<int> deleteTurno(String id) async {
    final db = await database;
    return await db.delete('turnos', where: 'id = ?', whereArgs: [id]);
  }

  // ===== OPERACIONES DE REGISTROS =====

  Future<int> insertRegistro(Registro registro) async {
    final db = await database;
    return await db.insert('registros', registro.toMap());
  }

  Future<List<Registro>> getRegistros() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('registros');
    return List.generate(maps.length, (i) => Registro.fromMap(maps[i]));
  }

  Future<List<Registro>> getRegistrosPorTurno(String turnoId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'registros',
      where: 'turno_id = ?',
      whereArgs: [turnoId],
    );
    return List.generate(maps.length, (i) => Registro.fromMap(maps[i]));
  }

  Future<List<Registro>> getRegistrosEnCurso() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'registros',
      where: 'estado = ?',
      whereArgs: ['en_curso'],
    );
    return List.generate(maps.length, (i) => Registro.fromMap(maps[i]));
  }

  Future<int> updateRegistro(Registro registro) async {
    final db = await database;
    return await db.update(
      'registros',
      registro.toMap(),
      where: 'id = ?',
      whereArgs: [registro.id],
    );
  }

  Future<int> deleteRegistro(String id) async {
    final db = await database;
    return await db.delete('registros', where: 'id = ?', whereArgs: [id]);
  }

  // ===== UTILIDADES =====

  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
  }
}
