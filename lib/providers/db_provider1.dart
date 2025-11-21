import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'package:qr_reader/models/scan_model.dart';
import 'package:qr_reader/models/user_model.dart';

export 'package:qr_reader/models/scan_model.dart';
export 'package:qr_reader/models/user_model.dart';

class DBProvider1 {
  static late Database _database;
  static final DBProvider1 db = DBProvider1._();
  DBProvider1._();

  Future<Database> get database async {
    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'ScansDB.db');

    print(path);

    _database = await open(path);

    return _database;
  }

  Future open(String path) async {
    return await openDatabase(
      path,
      version: 2, // INCREMENTAR VERSION
      onOpen: (db) {},
      onCreate: (Database db, int version) async {
        // Tabla Scans
        await db.execute('''
          CREATE TABLE Scans(
            id INTEGER PRIMARY KEY,
            tipo TEXT,
            valor TEXT
          )
        ''');

        // Tabla Users
        await db.execute('''
          CREATE TABLE Users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT
          )
        ''');

        // Insertar usuario por defecto
        await db.insert('Users', {
          'username': 'admin',
          'password': 'admin123',
        });
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          // Crear tabla Users si no existe
          await db.execute('''
            CREATE TABLE IF NOT EXISTS Users(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              username TEXT UNIQUE,
              password TEXT
            )
          ''');

          // Insertar usuario por defecto
          await db.rawInsert('''
            INSERT OR IGNORE INTO Users(username, password) 
            VALUES('admin', 'admin123')
          ''');
        }
      },
    );
  }

  // ============ MÉTODOS DE SCANS (ya existentes) ============

  Future<int> nuevoScanRaw(ScanModel nuevoScan) async {
    final id = nuevoScan.id;
    final tipo = nuevoScan.tipo;
    final valor = nuevoScan.valor;

    final db = await database;

    final res = await db.rawInsert('''
      INSERT INTO Scans( id, tipo, valor )
        VALUES( $id, '$tipo', '$valor' )
    ''');

    return res;
  }

  Future<int> nuevoScan(ScanModel nuevoScan) async {
    final db = await database;
    final res = await db.insert('Scans', nuevoScan.toJson());
    return res;
  }

  Future<int> updateScan(ScanModel nuevoScan) async {
    final db = await database;
    final res = await db.update(
      'Scans',
      nuevoScan.toJson(),
      where: 'id = ?',
      whereArgs: [nuevoScan.id],
    );
    return res;
  }

  Future<int> deleteScan(int id) async {
    final db = await database;
    final res = await db.delete('Scans', where: 'id = ?', whereArgs: [id]);
    return res;
  }

  Future<int> deleteAllScans() async {
    final db = await database;
    final res = await db.rawDelete('''
      DELETE FROM Scans    
    ''');
    return res;
  }

  Future<ScanModel?> getScanById(int id) async {
    final db = await database;
    final res = await db.query('Scans', where: 'id = ?', whereArgs: [id]);

    return res.isNotEmpty ? ScanModel.fromJson(res.first) : null;
  }

  Future<List<ScanModel>> getTodosLosScans() async {
    final db = await database;
    final res = await db.query('Scans');

    return res.isNotEmpty ? res.map((s) => ScanModel.fromJson(s)).toList() : [];
  }

  Future<List<ScanModel>> getScansPorTipo(String tipo) async {
    final db = await database;
    final res = await db.rawQuery('''
      SELECT * FROM Scans WHERE tipo = '$tipo'    
    ''');

    return res.isNotEmpty ? res.map((s) => ScanModel.fromJson(s)).toList() : [];
  }

  // ============ MÉTODOS DE USERS (NUEVOS) ============

  Future<int> nuevoUsuario(UserModel user) async {
    final db = await database;
    try {
      final res = await db.insert('Users', user.toJson());
      return res;
    } catch (e) {
      print('Error al insertar usuario: $e');
      return -1;
    }
  }

  Future<UserModel?> getUsuarioPorUsername(String username) async {
    final db = await database;
    final res = await db.query(
      'Users',
      where: 'username = ?',
      whereArgs: [username],
    );

    return res.isNotEmpty ? UserModel.fromJson(res.first) : null;
  }

  Future<UserModel?> loginUsuario(String username, String password) async {
    final db = await database;
    final res = await db.query(
      'Users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    return res.isNotEmpty ? UserModel.fromJson(res.first) : null;
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}