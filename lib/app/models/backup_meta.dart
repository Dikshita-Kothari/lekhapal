import 'base_model.dart';

class BackupMeta extends BaseModel {
  final String backupDate;
  final String filePath;
  final int fileSize;
  final String? checksum;
  final String status;
  final String? driveFileId;

  BackupMeta({
    int? id,
    required this.backupDate,
    required this.filePath,
    required this.fileSize,
    this.checksum,
    required this.status,
    this.driveFileId,
    String? createdAt,
    String? updatedAt,
  }) : super(
          id: id,
          createdAt: createdAt ?? DateTime.now().toIso8601String(),
          updatedAt: updatedAt ?? DateTime.now().toIso8601String(),
        );

  factory BackupMeta.fromMap(Map<String, dynamic> map) {
    return BackupMeta(
      id: map['id'],
      backupDate: map['backup_date'],
      filePath: map['file_path'],
      fileSize: map['file_size'],
      checksum: map['checksum'],
      status: map['status'],
      driveFileId: map['drive_file_id'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'backup_date': backupDate,
      'file_path': filePath,
      'file_size': fileSize,
      'checksum': checksum,
      'status': status,
      'drive_file_id': driveFileId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Map<String, dynamic> toInsertMap() {
    final map = toMap();
    map.remove('id');
    return map;
  }

  Map<String, dynamic> toUpdateMap() {
    final map = toMap();
    map.remove('id');
    map.remove('created_at');
    map['updated_at'] = DateTime.now().toIso8601String();
    return map;
  }

  BackupMeta copyWith({
    int? id,
    String? backupDate,
    String? filePath,
    int? fileSize,
    String? checksum,
    String? status,
    String? driveFileId,
    String? createdAt,
    String? updatedAt,
  }) {
    return BackupMeta(
      id: id ?? this.id,
      backupDate: backupDate ?? this.backupDate,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      checksum: checksum ?? this.checksum,
      status: status ?? this.status,
      driveFileId: driveFileId ?? this.driveFileId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'BackupMeta{id: $id, backupDate: $backupDate, filePath: $filePath, fileSize: $fileSize, status: $status}';
  }
}
