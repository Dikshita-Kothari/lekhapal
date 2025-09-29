import '../database/database_helper.dart';
import '../models/Invoice.dart';
import '../models/InvoiceItem.dart';

class InvoiceRepository {
  static const String _tableName = 'invoices';
  static const String _itemsTableName = 'invoice_items';

  // Create invoice with items
  Future<int?> createInvoice(Invoice invoice, List<InvoiceItem> items) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      return await db.transaction((txn) async {
        // Insert invoice
        final invoiceId = await txn.insert(_tableName, invoice.toInsertMap());
        
        // Insert invoice items
        for (final item in items) {
          final itemWithInvoiceId = item.copyWith(invoiceId: invoiceId);
          await txn.insert(_itemsTableName, itemWithInvoiceId.toInsertMap());
        }
        
        return invoiceId;
      });
    } catch (e) {
      print('Error creating invoice: $e');
      return null;
    }
  }

  // Get all invoices
  Future<List<Invoice>> getAllInvoices() async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Invoice.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting invoices: $e');
      return [];
    }
  }

  // Get invoice by ID
  Future<Invoice?> getInvoiceById(int id) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );
      
      if (maps.isNotEmpty) {
        return Invoice.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting invoice by ID: $e');
      return null;
    }
  }

  // Get invoice items by invoice ID
  Future<List<InvoiceItem>> getInvoiceItems(int invoiceId) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        _itemsTableName,
        where: 'invoice_id = ?',
        whereArgs: [invoiceId],
        orderBy: 'created_at ASC',
      );
      
      return List.generate(maps.length, (i) {
        return InvoiceItem.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting invoice items: $e');
      return [];
    }
  }

  // Update invoice
  Future<bool> updateInvoice(Invoice invoice) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final count = await db.update(
        _tableName,
        invoice.toUpdateMap(),
        where: 'id = ?',
        whereArgs: [invoice.id],
      );
      
      return count > 0;
    } catch (e) {
      print('Error updating invoice: $e');
      return false;
    }
  }

  // Update invoice with items
  Future<bool> updateInvoiceWithItems(Invoice invoice, List<InvoiceItem> items) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      return await db.transaction((txn) async {
        // Update invoice
        final invoiceCount = await txn.update(
          _tableName,
          invoice.toUpdateMap(),
          where: 'id = ?',
          whereArgs: [invoice.id],
        );
        
        if (invoiceCount == 0) return false;
        
        // Delete existing items
        await txn.delete(
          _itemsTableName,
          where: 'invoice_id = ?',
          whereArgs: [invoice.id],
        );
        
        // Insert new items
        for (final item in items) {
          final itemWithInvoiceId = item.copyWith(invoiceId: invoice.id!);
          await txn.insert(_itemsTableName, itemWithInvoiceId.toInsertMap());
        }
        
        return true;
      });
    } catch (e) {
      print('Error updating invoice with items: $e');
      return false;
    }
  }

  // Delete invoice
  Future<bool> deleteInvoice(int id) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final count = await db.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );
      
      return count > 0;
    } catch (e) {
      print('Error deleting invoice: $e');
      return false;
    }
  }

  // Search invoices
  Future<List<Invoice>> searchInvoices(String query) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        where: 'invoice_no LIKE ? OR notes LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Invoice.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error searching invoices: $e');
      return [];
    }
  }

  // Get invoices by status
  Future<List<Invoice>> getInvoicesByStatus(String status) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        where: 'status = ?',
        whereArgs: [status],
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Invoice.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting invoices by status: $e');
      return [];
    }
  }

  // Get invoices by client ID
  Future<List<Invoice>> getInvoicesByClientId(int clientId) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        where: 'client_id = ?',
        whereArgs: [clientId],
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Invoice.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting invoices by client: $e');
      return [];
    }
  }

  // Check if invoice number exists
  Future<bool> isInvoiceNumberExists(String invoiceNo, {int? excludeId}) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      String whereClause = 'invoice_no = ?';
      List<dynamic> whereArgs = [invoiceNo];
      
      if (excludeId != null) {
        whereClause += ' AND id != ?';
        whereArgs.add(excludeId);
      }
      
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        where: whereClause,
        whereArgs: whereArgs,
      );
      
      return maps.isNotEmpty;
    } catch (e) {
      print('Error checking invoice number: $e');
      return false;
    }
  }

  // Get invoice statistics
  Future<Map<String, dynamic>> getInvoiceStats() async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final result = await db.rawQuery('''
        SELECT 
          COUNT(*) as total_invoices,
          SUM(CASE WHEN status = 'draft' THEN 1 ELSE 0 END) as draft_count,
          SUM(CASE WHEN status = 'sent' THEN 1 ELSE 0 END) as sent_count,
          SUM(CASE WHEN status = 'paid' THEN 1 ELSE 0 END) as paid_count,
          SUM(total) as total_amount,
          SUM(CASE WHEN status = 'paid' THEN total ELSE 0 END) as paid_amount
        FROM $_tableName
      ''');
      
      return result.first;
    } catch (e) {
      print('Error getting invoice stats: $e');
      return {};
    }
  }
}
