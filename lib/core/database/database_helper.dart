import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gestcrm.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE gestantes (
          id TEXT PRIMARY KEY,
          nome TEXT NOT NULL,
          telefone TEXT NOT NULL,
          cidade TEXT,
          uf TEXT,
          pais TEXT,
          dataContato INTEGER NOT NULL,
          dpp INTEGER,
          status TEXT NOT NULL,
          origemLead TEXT,
          prioridade INTEGER NOT NULL DEFAULT 2,
          valorOrcamentoCentavos INTEGER,
          valorFechadoCentavos INTEGER,
          dataOrcamento INTEGER,
          dataFechamento INTEGER,
          descricaoPacote TEXT,
          motivoPerdido TEXT,
          dataParaRetorno INTEGER,
          observacoes TEXT,
          createdAt INTEGER NOT NULL,
          updatedAt INTEGER NOT NULL,
          deletedAt INTEGER
        )
      ''');
    } catch (e) {
      print("Erro ao criar banco de dados: $e");
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
