import 'dart:convert';
import '../database/database_helper.dart';
import '../models/invoice_template.dart';
import 'base_repository.dart';

class InvoiceTemplateRepository implements BaseRepository<InvoiceTemplate> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<int> create(InvoiceTemplate template) async {
    final db = await _dbHelper.database;
    
    // If this template is being set as default, unset all others
    if (template.isDefault) {
      await db.update(
        'invoice_templates',
        {'is_default': 0, 'updated_at': DateTime.now().toIso8601String()},
        where: 'is_default = ?',
        whereArgs: [1],
      );
    }
    
    final map = template.toInsertMap();
    // Convert config Map to JSON string for storage
    map['config'] = jsonEncode(template.config);
    
    return await db.insert('invoice_templates', map);
  }

  @override
  Future<InvoiceTemplate?> getById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoice_templates',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      final map = Map<String, dynamic>.from(maps.first);
      // Parse JSON config string back to Map
      map['config'] = jsonDecode(map['config'] as String);
      return InvoiceTemplate.fromMap(map);
    }
    return null;
  }

  @override
  Future<List<InvoiceTemplate>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoice_templates',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'is_default DESC, name ASC',
    );

    return maps.map((map) {
      final templateMap = Map<String, dynamic>.from(map);
      // Parse JSON config string back to Map
      templateMap['config'] = jsonDecode(templateMap['config'] as String);
      return InvoiceTemplate.fromMap(templateMap);
    }).toList();
  }

  @override
  Future<bool> update(InvoiceTemplate template) async {
    final db = await _dbHelper.database;
    
    // If this template is being set as default, unset all others
    if (template.isDefault) {
      await db.update(
        'invoice_templates',
        {'is_default': 0, 'updated_at': DateTime.now().toIso8601String()},
        where: 'is_default = ? AND id != ?',
        whereArgs: [1, template.id],
      );
    }
    
    final map = template.toUpdateMap();
    // Convert config Map to JSON string for storage
    map['config'] = jsonEncode(template.config);
    
    final count = await db.update(
      'invoice_templates',
      map,
      where: 'id = ?',
      whereArgs: [template.id],
    );
    return count > 0;
  }

  @override
  Future<bool> delete(int id) async {
    final db = await _dbHelper.database;
    
    // Don't allow deletion of default template, just deactivate it
    final template = await getById(id);
    if (template?.isDefault == true) {
      final count = await db.update(
        'invoice_templates',
        {'is_active': 0, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    }
    
    final count = await db.delete(
      'invoice_templates',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  @override
  Future<List<InvoiceTemplate>> search(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoice_templates',
      where: 'is_active = ? AND (name LIKE ? OR description LIKE ?)',
      whereArgs: [1, '%$query%', '%$query%'],
      orderBy: 'is_default DESC, name ASC',
    );

    return maps.map((map) {
      final templateMap = Map<String, dynamic>.from(map);
      // Parse JSON config string back to Map
      templateMap['config'] = jsonDecode(templateMap['config'] as String);
      return InvoiceTemplate.fromMap(templateMap);
    }).toList();
  }

  // Get default template
  Future<InvoiceTemplate?> getDefaultTemplate() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoice_templates',
      where: 'is_default = ? AND is_active = ?',
      whereArgs: [1, 1],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      final map = Map<String, dynamic>.from(maps.first);
      // Parse JSON config string back to Map
      map['config'] = jsonDecode(map['config'] as String);
      return InvoiceTemplate.fromMap(map);
    }
    return null;
  }

  // Set template as default
  Future<bool> setAsDefault(int templateId) async {
    final db = await _dbHelper.database;
    
    // Start transaction to ensure consistency
    return await db.transaction((txn) async {
      // Unset all current defaults
      await txn.update(
        'invoice_templates',
        {'is_default': 0, 'updated_at': DateTime.now().toIso8601String()},
        where: 'is_default = ?',
        whereArgs: [1],
      );
      
      // Set new default
      final count = await txn.update(
        'invoice_templates',
        {'is_default': 1, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ? AND is_active = ?',
        whereArgs: [templateId, 1],
      );
      
      return count > 0;
    });
  }

  // Get templates by type
  Future<List<InvoiceTemplate>> getByType(String templateType) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoice_templates',
      where: 'template_type = ? AND is_active = ?',
      whereArgs: [templateType, 1],
      orderBy: 'is_default DESC, name ASC',
    );

    return maps.map((map) {
      final templateMap = Map<String, dynamic>.from(map);
      // Parse JSON config string back to Map
      templateMap['config'] = jsonDecode(templateMap['config'] as String);
      return InvoiceTemplate.fromMap(templateMap);
    }).toList();
  }
}
