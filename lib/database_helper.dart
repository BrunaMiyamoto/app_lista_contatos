import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> abrirBanco() async {
    final caminho = join(
      await getDatabasesPath(),
      'contatos.db',
    );

    return openDatabase(
      caminho,
      version: 1,
      onCreate: (db, versao) {
        return db.execute(
          'CREATE TABLE contatos('
          'id INTEGER PRIMARY KEY AUTOINCREMENT,'
          'sigla TEXT,'
          'nome TEXT,'
          'numero INTEGER,'
          'status INTEGER'
          ')',
        );
      },
    );
  }

  static Future<Database> get database async {
    _db ??= await abrirBanco();

    return _db!;
  }

  //READ
  static Future<List<Map<String, dynamic>>> buscarContatos({
    String? filtro,
  }) async {
    final db = await DatabaseHelper.database;

    if (filtro == "favoritos") {
      return db.query("contatos", where: "status = ?", whereArgs: [1]);
    }

    if (filtro == "nfavoritos") {
      return db.query("contatos", where: "status = ?", whereArgs: [0]);
    }

    return db.query("contatos");
  }

  //CREATE
  static Future<void> inserirContato(
    String sigla,
    String nome,
    int numero,
  ) async {
    final db = await DatabaseHelper.database;
    await db.insert("contatos", {
      "sigla": sigla,
      "nome": nome,
      "numero": numero,
      "status": 0,
    });
  }

  //UPDATE
  static Future<void> atualizarContato(int id, int status) async {
    final db = await DatabaseHelper.database;

    await db.update(
      "contatos",
      {"status": status},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  //DELETE

  static Future<void> deletarContato(int id) async {
    final db = await DatabaseHelper.database;
    await db.delete(
      "contatos",
      where: "id = ?",
      whereArgs: [id],
    );
  }
}
