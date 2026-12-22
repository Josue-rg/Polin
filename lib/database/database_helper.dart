import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/turno.dart';
import '../models/registro.dart';

import 'package:path_provider/path_provider.dart';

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
    String path;

    if (kIsWeb) {
      // En web la base de datos se guarda en IndexedDB mediante
      // sqflite_common_ffi_web (no se usa path_provider).
      path = 'polin.db';
    } else {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      path = join(documentsDirectory.path, 'polin.db');
    }

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Crear tabla de turnos
    await db.execute('''
      CREATE TABLE turnos (
        id TEXT PRIMARY KEY,
        nombre_trabajador TEXT NOT NULL,
        fecha_inicio TEXT NOT NULL,
        fecha_fin TEXT,
        estado TEXT NOT NULL,
        precio REAL NOT NULL DEFAULT 0,
        tiempo INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Crear tabla de registros vinculada al turno
    await db.execute('''
      CREATE TABLE registros (
        id TEXT PRIMARY KEY,
        turno_id TEXT NOT NULL,
        fecha_hora_entrada TEXT NOT NULL,
        estado TEXT NOT NULL,
        genero TEXT,
        prenda_superior TEXT,
        color_superior TEXT,
        prenda_inferior TEXT,
        color_inferior TEXT,
        descripcion TEXT,
        FOREIGN KEY (turno_id) REFERENCES turnos (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Persistir precio/tiempo configurados en el turno
      await db.execute(
        'ALTER TABLE turnos ADD COLUMN precio REAL NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE turnos ADD COLUMN tiempo INTEGER NOT NULL DEFAULT 0',
      );

      // Persistir los datos de la prenda en los registros
      await db.execute('ALTER TABLE registros ADD COLUMN genero TEXT');
      await db.execute('ALTER TABLE registros ADD COLUMN prenda_superior TEXT');
      await db.execute('ALTER TABLE registros ADD COLUMN color_superior TEXT');
      await db.execute('ALTER TABLE registros ADD COLUMN prenda_inferior TEXT');
      await db.execute('ALTER TABLE registros ADD COLUMN color_inferior TEXT');
      await db.execute('ALTER TABLE registros ADD COLUMN descripcion TEXT');
    }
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
