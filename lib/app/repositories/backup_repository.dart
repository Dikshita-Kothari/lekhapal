import '../database/database_helper.dart';
import '../models/backup_meta.dart';
import 'base_repository.dart';

class BackupRepository extends BaseRepository<BackupMeta> {
  static const String tableName = 'backup_meta';

  @override
  String get table => tableName;

  @override
  BackupMeta fromMap(Map<String, dynamic> map) => BackupMeta.fromMap(map);

  @override
  Future<int> create(BackupMeta entity) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert(tableName, entity.toMap());
  }

  @override
  Future<BackupMeta?> getById(int id) async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isNotEmpty) {
      return BackupMeta.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<List<BackupMeta>> getAll() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query(tableName);
    return List.generate(maps.length, (i) => BackupMeta.fromMap(maps[i]));
  }

  @override
  Future<bool> update(BackupMeta entity) async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.update(
      tableName,
      entity.toMap(),
      where: 'id = ?',
      whereArgs: [entity.id],
    );
    return result > 0;
  }

  @override
  Future<bool> delete(int id) async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    return result > 0;
  }

  @override
  Future<List<BackupMeta>> search(String query) async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'backup_date LIKE ? OR status LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => BackupMeta.fromMap(maps[i]));
  }

  // Get backups ordered by date (newest first)
  Future<List<BackupMeta>> getBackupsByDate() async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final result = await db.query(
        tableName,
        orderBy: 'backup_date DESC',
      );
      
      return result.map((map) => BackupMeta.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get backups by date: $e');
    }
  }

  // Get backups by status
  Future<List<BackupMeta>> getBackupsByStatus(String status) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final result = await db.query(
        tableName,
        where: 'status = ?',
        whereArgs: [status],
        orderBy: 'backup_date DESC',
      );
      
      return result.map((map) => BackupMeta.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get backups by status: $e');
    }
  }

  // Get backup by drive file ID
  Future<BackupMeta?> getBackupByDriveFileId(String driveFileId) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final result = await db.query(
        tableName,
        where: 'drive_file_id = ?',
        whereArgs: [driveFileId],
        limit: 1,
      );
      
      if (result.isNotEmpty) {
        return BackupMeta.fromMap(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get backup by drive file ID: $e');
    }
  }

  // Update backup status
  Future<bool> updateBackupStatus(int backupId, String status) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final result = await db.update(
        tableName,
        {
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [backupId],
      );
      
      return result > 0;
    } catch (e) {
      throw Exception('Failed to update backup status: $e');
    }
  }

  // Clean up old backups (keep only last N backups)
  Future<int> cleanupOldBackups({int keepCount = 10}) async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      // Get all backups ordered by date
      final allBackups = await getBackupsByDate();
      
      if (allBackups.length <= keepCount) {
        return 0; // No cleanup needed
      }

      // Get backups to delete (older than keepCount)
      final backupsToDelete = allBackups.skip(keepCount).toList();
      int deletedCount = 0;

      for (final backup in backupsToDelete) {
        final result = await db.delete(
          tableName,
          where: 'id = ?',
          whereArgs: [backup.id],
        );
        if (result > 0) deletedCount++;
      }

      return deletedCount;
    } catch (e) {
      throw Exception('Failed to cleanup old backups: $e');
    }
  }

  // Get total backup storage size
  Future<int> getTotalBackupSize() async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final result = await db.rawQuery(
        'SELECT SUM(file_size) as total_size FROM $tableName',
      );
      
      if (result.isNotEmpty && result.first['total_size'] != null) {
        return result.first['total_size'] as int;
      }
      return 0;
    } catch (e) {
      throw Exception('Failed to get total backup size: $e');
    }
  }

  // Get backup statistics
  Future<Map<String, dynamic>> getBackupStatistics() async {
    final db = await DatabaseHelper.instance.database;
    
    try {
      final totalResult = await db.rawQuery(
        'SELECT COUNT(*) as total_count, SUM(file_size) as total_size FROM $tableName',
      );
      
      final statusResult = await db.rawQuery(
        'SELECT status, COUNT(*) as count FROM $tableName GROUP BY status',
      );
      
      final stats = <String, dynamic>{
        'total_backups': totalResult.first['total_count'] ?? 0,
        'total_size': totalResult.first['total_size'] ?? 0,
        'status_breakdown': <String, int>{},
      };
      
      for (final row in statusResult) {
        stats['status_breakdown'][row['status']] = row['count'];
      }
      
      return stats;
    } catch (e) {
      throw Exception('Failed to get backup statistics: $e');
    }
  }
}
