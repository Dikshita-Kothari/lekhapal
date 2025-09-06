import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/transport.dart';
import 'base_repository.dart';

class TransportRepository implements BaseRepository<Transport> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<int> create(Transport transport) async {
    final db = await _dbHelper.database;
    return await db.insert('transport', transport.toInsertMap());
  }

  @override
  Future<Transport?> getById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transport',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return Transport.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<List<Transport>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transport',
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return Transport.fromMap(maps[i]);
    });
  }

  @override
  Future<bool> update(Transport transport) async {
    if (transport.id == null) return false;
    
    final db = await _dbHelper.database;
    final count = await db.update(
      'transport',
      transport.toUpdateMap(),
      where: 'id = ?',
      whereArgs: [transport.id],
    );
    return count > 0;
  }

  @override
  Future<bool> delete(int id) async {
    final db = await _dbHelper.database;
    final count = await db.delete(
      'transport',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  @override
  Future<List<Transport>> search(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transport',
      where: 'name LIKE ? OR no LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return Transport.fromMap(maps[i]);
    });
  }

  // Business-specific methods
  Future<Transport?> getTransportByVehicleNo(String vehicleNo) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transport',
      where: 'no = ?',
      whereArgs: [vehicleNo],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return Transport.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Transport>> getTransportsWithVehicles() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transport',
      where: 'no IS NOT NULL AND no != ""',
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return Transport.fromMap(maps[i]);
    });
  }

  Future<int> getTransportCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM transport');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
