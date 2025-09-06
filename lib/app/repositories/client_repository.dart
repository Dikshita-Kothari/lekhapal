import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/client.dart';
import 'base_repository.dart';

class ClientRepository implements BaseRepository<Client> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<int> create(Client client) async {
    final db = await _dbHelper.database;
    return await db.insert('clients', client.toInsertMap());
  }

  @override
  Future<Client?> getById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return Client.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<List<Client>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clients',
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return Client.fromMap(maps[i]);
    });
  }

  @override
  Future<bool> update(Client client) async {
    if (client.id == null) return false;
    
    final db = await _dbHelper.database;
    final count = await db.update(
      'clients',
      client.toUpdateMap(),
      where: 'id = ?',
      whereArgs: [client.id],
    );
    return count > 0;
  }

  @override
  Future<bool> delete(int id) async {
    final db = await _dbHelper.database;
    final count = await db.delete(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  @override
  Future<List<Client>> search(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clients',
      where: 'name LIKE ? OR email LIKE ? OR mobile_no LIKE ? OR gst_no LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return Client.fromMap(maps[i]);
    });
  }

  // Business-specific methods
  Future<Client?> getClientByGstNo(String gstNo) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clients',
      where: 'gst_no = ?',
      whereArgs: [gstNo],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return Client.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Client>> getClientsByState(String state) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clients',
      where: 'state = ?',
      whereArgs: [state],
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return Client.fromMap(maps[i]);
    });
  }

  Future<List<Client>> getClientsWithGst() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clients',
      where: 'gst_no IS NOT NULL AND gst_no != ""',
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return Client.fromMap(maps[i]);
    });
  }

  Future<int> getClientCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM clients');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
