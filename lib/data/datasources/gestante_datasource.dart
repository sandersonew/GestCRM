import 'package:gestcrm/core/database/database_helper.dart';
import 'package:gestcrm/data/models/gestante.dart';
import 'package:sqflite/sqflite.dart';

class GestanteDatasource {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<void> saveGestante(Gestante gestante) async {
    final db = await _dbHelper.database;
    await db.insert(
      'gestantes',
      gestante.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Gestante>> getAllGestantes() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'gestantes',
      where: 'deletedAt IS NULL',
      orderBy: 'updatedAt DESC',
    );
    return List.generate(maps.length, (i) => Gestante.fromMap(maps[i]));
  }

  Future<Gestante?> getGestanteById(String id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'gestantes',
      where: 'id = ? AND deletedAt IS NULL',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Gestante.fromMap(maps.first);
  }

  Future<void> softDeleteGestante(String id) async {
    final db = await _dbHelper.database;
    await db.update(
      'gestantes',
      {
        'deletedAt': DateTime.now().millisecondsSinceEpoch,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Gestante>> getByStatus(StatusLead status) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'gestantes',
      where: 'status = ? AND deletedAt IS NULL',
      whereArgs: [status.name],
      orderBy: 'prioridade ASC',
    );
    return List.generate(maps.length, (i) => Gestante.fromMap(maps[i]));
  }

  Future<List<Gestante>> searchGestantes(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'gestantes',
      where: '(nome LIKE ? OR telefone LIKE ?) AND deletedAt IS NULL',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => Gestante.fromMap(maps[i]));
  }

  Future<int> countByStatus(StatusLead status) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM gestantes WHERE status = ? AND deletedAt IS NULL',
      [status.name],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getTotalRevenue(DateTime start, DateTime end) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      "SELECT SUM(valorFechadoCentavos) FROM gestantes WHERE status = 'fechado' AND dataFechamento BETWEEN ? AND ? AND deletedAt IS NULL",
      [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );
    return (result.first.values.first as int?) ?? 0;
  }
  
  Future<void> clearAllData() async {
    final db = await _dbHelper.database;
    await db.delete('gestantes');
  }
}
