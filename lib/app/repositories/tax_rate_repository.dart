import '../database/database_helper.dart';
import '../models/tax_rate.dart';

class TaxRateRepository {
  final DatabaseHelper _databaseHelper;

  TaxRateRepository(this._databaseHelper);

  // Get all tax rates
  Future<List<TaxRate>> getAll() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tax_rates',
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => TaxRate.fromMap(maps[i]));
  }

  // Get tax rate by ID
  Future<TaxRate?> getById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tax_rates',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return TaxRate.fromMap(maps.first);
    }
    return null;
  }

  // Get active tax rates only
  Future<List<TaxRate>> getActive() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tax_rates',
      where: 'status = ?',
      whereArgs: ['active'],
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => TaxRate.fromMap(maps[i]));
  }

  // Search tax rates by name
  Future<List<TaxRate>> searchByName(String query) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tax_rates',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => TaxRate.fromMap(maps[i]));
  }

  // Create new tax rate
  Future<int> create(TaxRate taxRate) async {
    final db = await _databaseHelper.database;
    return await db.insert('tax_rates', taxRate.toMap());
  }

  // Update existing tax rate
  Future<bool> update(TaxRate taxRate) async {
    final db = await _databaseHelper.database;
    final count = await db.update(
      'tax_rates',
      taxRate.toMap(),
      where: 'id = ?',
      whereArgs: [taxRate.id],
    );
    return count > 0;
  }

  // Delete tax rate
  Future<bool> delete(int id) async {
    final db = await _databaseHelper.database;
    final count = await db.delete(
      'tax_rates',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  // Check if tax rate name exists (for duplicate validation)
  Future<bool> nameExists(String name, {int? excludeId}) async {
    final db = await _databaseHelper.database;
    String whereClause = 'LOWER(name) = ?';
    List<dynamic> whereArgs = [name.toLowerCase()];
    
    if (excludeId != null) {
      whereClause += ' AND id != ?';
      whereArgs.add(excludeId);
    }
    
    final List<Map<String, dynamic>> maps = await db.query(
      'tax_rates',
      where: whereClause,
      whereArgs: whereArgs,
    );
    return maps.isNotEmpty;
  }

  // Get tax rates count by status
  Future<Map<String, int>> getCountByStatus() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT status, COUNT(*) as count 
      FROM tax_rates 
      GROUP BY status
    ''');
    
    Map<String, int> counts = {'active': 0, 'inactive': 0};
    for (var row in result) {
      counts[row['status']] = row['count'];
    }
    return counts;
  }
}
