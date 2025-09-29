import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'package:get/get.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/backup_meta.dart';
import '../repositories/backup_repository.dart';

// Enum for different backup error contexts
enum BackupErrorContext {
  authentication,
  network,
  storage,
  permission,
  quota,
  corruption,
  unknown
}

// Class for structured error information
class BackupError {
  final BackupErrorContext context;
  final String message;
  final String? technicalDetails;
  final bool isRetryable;

  BackupError({
    required this.context,
    required this.message,
    this.technicalDetails,
    this.isRetryable = false,
  });
}

class BackupService extends GetxController {
  final BackupRepository _backupRepository = Get.find<BackupRepository>();

  // Observable variables
  final RxBool isBackingUp = false.obs;
  final RxBool isRestoring = false.obs;
  final RxDouble backupProgress = 0.0.obs;
  final RxString backupStatus = ''.obs;
  final RxList<BackupMeta> backupHistory = <BackupMeta>[].obs;
  final Rx<BackupError?> lastError = Rx<BackupError?>(null);
  final RxBool requiresAuthentication = false.obs;

  // Google Drive configuration
  static const List<String> _scopes = [drive.DriveApi.driveFileScope];
  static const String _appFolderName = 'Lekhapal Backups';
  static const String _prefsLastChecksumKey = 'last_uploaded_checksum';
  static const String _prefsSyncModeKey = 'sync_mode';
  static const String _syncModeAuto = 'auto';
  static const String _syncModeManual = 'manual';

// Sync mode observable
  final RxString syncMode = _syncModeAuto.obs;
  GoogleSignIn? _googleSignIn;
  drive.DriveApi? _driveApi;
  String? _appFolderId;
  Timer? _autoSyncTimer;
  String? _lastUploadedChecksum;

  @override
  void onInit() {
    super.onInit();
    _initializeGoogleSignIn(); // Initialize GoogleSignIn instance
    loadBackupHistory();
    loadSyncMode(); // Load user's sync preference
    _loadLastUploadedChecksum(); // Load last uploaded checksum for duplicate detection
  }

  void _initializeGoogleSignIn() {
    _googleSignIn = GoogleSignIn(
      scopes: _scopes,
    );
  }

  // Ensure GoogleSignIn is initialized (lazy initialization)
  Future<bool> _ensureGoogleSignInInitialized() async {
    try {
      if (_googleSignIn == null) {
        _initializeGoogleSignIn();
      }
      return _googleSignIn != null;
    } catch (e) {
      print('Failed to initialize Google Sign-In: $e');
      return false;
    }
  }

  // Load sync mode preference
  Future<void> loadSyncMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      syncMode.value = prefs.getString(_prefsSyncModeKey) ?? _syncModeAuto;
    } catch (e) {
      syncMode.value = _syncModeAuto; // Default to auto
    }
  }

// Set sync mode
  Future<void> setSyncMode(String mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsSyncModeKey, mode);
      syncMode.value = mode;

      if (mode == _syncModeAuto) {
        startAutoSync(); // Start auto-sync
      } else {
        stopAutoSync(); // Stop auto-sync
      }
    } catch (e) {
      print('Error setting sync mode: $e');
    }
  }

// Check if auto-sync is enabled
  bool get isAutoSyncEnabled => syncMode.value == _syncModeAuto;

  // Initialize Google Drive API with enhanced error handling
  Future<bool> _initializeDriveApi({bool silentFail = false}) async {
    try {
      // Ensure GoogleSignIn is initialized first
      if (!await _ensureGoogleSignInInitialized()) {
        if (!silentFail) {
          final error = BackupError(
            context: BackupErrorContext.authentication,
            message: 'Google Sign-In initialization failed',
            isRetryable: true,
          );
          lastError.value = error;
        }
        print('Failed to initialize Google Sign-In');
        return false;
      }

      final account = await _googleSignIn?.signIn();
      if (account == null) {
        if (!silentFail) {
          final error = BackupError(
            context: BackupErrorContext.authentication,
            message: 'Google Sign-In cancelled or failed',
            isRetryable: true,
          );
          lastError.value = error;
          requiresAuthentication.value = true;
        }
        
        // Enhanced error handling for manual backup context
        if (syncMode.value == _syncModeManual) {
          print('Google Sign-In cancelled or failed during manual backup');
        }
        return false;
      }

      final authHeaders = await account.authHeaders;
      final client = GoogleAuthClient(authHeaders);
      _driveApi = drive.DriveApi(client);

      // Create app folder if it doesn't exist
      await _createAppFolder();
      return true;
    } catch (e) {
      if (!silentFail) {
        final error = _categorizeError(e.toString(), context: 'Drive API initialization');
        lastError.value = error;
      }
      
      // Enhanced error logging for manual backup context
      if (syncMode.value == _syncModeManual) {
        print('Failed to initialize Drive API for manual backup: $e');
      } else {
        print('Failed to initialize Drive API: $e');
      }
      return false;
    }
  }

  // Create app folder in Google Drive
  Future<void> _createAppFolder() async {
    if (_driveApi == null) return;

    try {
      // Check if folder already exists
      final query =
          "name='$_appFolderName' and mimeType='application/vnd.google-apps.folder' and trashed=false";
      final fileList = await _driveApi!.files.list(q: query);

      if (fileList.files?.isNotEmpty == true) {
        _appFolderId = fileList.files!.first.id;
      } else {
        // Create new folder
        final folder = drive.File()
          ..name = _appFolderName
          ..mimeType = 'application/vnd.google-apps.folder';

        final createdFolder = await _driveApi!.files.create(folder);
        _appFolderId = createdFolder.id;
      }
    } catch (e) {
      print('Failed to create app folder: $e');
    }
  }

  // Create database backup
  Future<bool> createBackup({String? customName}) async {
    try {
      isBackingUp.value = true;
      backupProgress.value = 0.0;
      backupStatus.value = 'Checking for changes...';

      // Check if backup is needed based on database changes
      if (!await _shouldCreateBackup()) {
        backupStatus.value = 'No changes detected - backup not needed';
        isBackingUp.value = false;
        return true; // Return true as this is a successful "no-op"
      }

      backupStatus.value = 'Preparing backup...';

      // Get database file
      // final db = await DatabaseHelper.instance.database;
      // final dbPath = db.path;
      // final dbFile = File(dbPath);
      // Get database file
      final db = await DatabaseHelper.instance.database;

// Ensure all data is written to disk
      // await db.execute('PRAGMA wal_checkpoint(FULL)');

// Debug: Check database contents
      try {
        final clientCount =
            await db.rawQuery('SELECT COUNT(*) as count FROM clients');
        final productCount =
            await db.rawQuery('SELECT COUNT(*) as count FROM products');
        final invoiceCount =
            await db.rawQuery('SELECT COUNT(*) as count FROM invoices');
        print('Database contents before backup:');
        print('- Clients: ${clientCount.first['count']}');
        print('- Products: ${productCount.first['count']}');
        print('- Invoices: ${invoiceCount.first['count']}');
      } catch (e) {
        print('Error checking database contents: $e');
      }

      final dbPath = db.path;
      final dbFile = File(dbPath);

      if (!await dbFile.exists()) {
        throw Exception('Database file not found');
      }

      final originalSize = await dbFile.length();
      print('Original database file size: $originalSize bytes');

      if (!await dbFile.exists()) {
        throw Exception('Database file not found');
      }

      backupProgress.value = 0.2;
      backupStatus.value = 'Reading database...';

      // Create backup directory
      final appDir = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${appDir.path}/backups');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      // Generate backup filename
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final backupName = customName ?? 'lekhapal_backup_$timestamp';
      final backupFileName = '$backupName.db';
      final backupFilePath = '${backupDir.path}/$backupFileName';

      backupProgress.value = 0.4;
      backupStatus.value = 'Creating backup file...';
// Copy database file
      await dbFile.copy(backupFilePath);
      final backupFile = File(backupFilePath);
      final fileSize = await backupFile.length();
      print('Backup file size: $fileSize bytes');
      if (fileSize != originalSize) {
        print('WARNING: Backup file size differs from original!');
      }

      backupProgress.value = 0.6;
      backupStatus.value = 'Calculating checksum...';
      backupStatus.value = 'Calculating checksum...';

      // Calculate checksum
      final bytes = await backupFile.readAsBytes();
      final checksum = _calculateChecksum(bytes);

      backupProgress.value = 0.8;
      backupStatus.value = 'Uploading to Google Drive...';

      // Upload to Google Drive - ensure this works for both auto and manual modes
      bool uploadSuccess = false;
      String? driveFileId;
      String? uploadError;

      try {
        // Always attempt Google Drive upload for manual backups
        if (await _initializeDriveApi()) {
          // Use the new replacement strategy to ensure only one backup file exists
          driveFileId = await _replaceExistingDriveBackup(backupFile, checksum);
          
          uploadSuccess = driveFileId != null;
          if (uploadSuccess) {
            print('Successfully replaced backup file in Google Drive');
          } else {
            uploadError = 'Failed to upload backup file to Google Drive';
          }
        } else {
          // Drive API initialization failed - provide context-specific error
          if (syncMode.value == _syncModeManual) {
            uploadError = 'Please sign in to Google Drive to enable cloud backup';
          } else {
            uploadError = 'Google Drive authentication failed';
          }
          print('Google Drive not available: $uploadError');
        }
      } catch (e) {
        // Enhanced error handling with categorization
        final backupError = _categorizeError(e.toString(), context: 'Drive upload');
        lastError.value = backupError;
        
        if (syncMode.value == _syncModeManual) {
          uploadError = _getUserFriendlyErrorMessage(backupError);
        } else {
          uploadError = 'Google Drive upload failed: ${backupError.message}';
        }
        print('Drive upload failed: $e');
      }

      backupProgress.value = 0.9;
      backupStatus.value = 'Saving backup metadata...';

      // Save backup metadata with enhanced status handling
      String metadataStatus;
      String? errorDetails;
      
      if (uploadSuccess) {
        metadataStatus = 'completed';
      } else {
        metadataStatus = 'local_only';
        if (lastError.value != null) {
          errorDetails = '${lastError.value!.context.toString()}: ${lastError.value!.message}';
        } else if (uploadError != null) {
          errorDetails = uploadError;
        }
      }

      final backupMeta = BackupMeta(
        backupDate: DateTime.now().toIso8601String(),
        filePath: backupFilePath,
        fileSize: fileSize,
        checksum: checksum,
        status: metadataStatus,
        driveFileId: driveFileId,
        createdAt: DateTime.now().toIso8601String(),
      );

      await _backupRepository.create(backupMeta);
      
      // Update existing backup metadata if Drive file was replaced
      if (uploadSuccess && driveFileId != null) {
        await _updatePreviousBackupMetadata(driveFileId);
      }
      
      await loadBackupHistory();

      backupProgress.value = 1.0;
      
      // Provide context-specific status messages for manual backup mode
      if (uploadSuccess) {
        backupStatus.value = 'Backup completed successfully!';
        lastError.value = null; // Clear any previous errors
        requiresAuthentication.value = false;
        _lastUploadedChecksum = checksum;
        _saveLastUploadedChecksum();
      } else {
        // Enhanced error messaging for manual backup context
        if (syncMode.value == _syncModeManual && uploadError != null) {
          backupStatus.value = 'Backup saved locally - $uploadError';
          if (lastError.value?.context == BackupErrorContext.authentication) {
            backupStatus.value += '\nTap to sign in to Google Drive';
          }
        } else {
          backupStatus.value = 'Backup saved locally (Drive upload failed)';
        }
      }

      return true;
    } catch (e) {
      backupStatus.value = 'Backup failed: $e';
      print('Backup error: $e');
      return false;
    } finally {
      isBackingUp.value = false;
    }
  }

  // Upload file to Google Drive with optional appProperties
  Future<String?> _uploadToGoogleDriveWithProps(File file, String fileName,
      {Map<String, String>? appProperties}) async {
    if (_driveApi == null || _appFolderId == null) return null;

    try {
      final driveFile = drive.File()
        ..name = fileName
        ..parents = [_appFolderId!]
        ..appProperties = appProperties;

      final media = drive.Media(file.openRead(), file.lengthSync());
      final result =
          await _driveApi!.files.create(driveFile, uploadMedia: media);

      return result.id;
    } catch (e) {
      print('Failed to upload to Google Drive: $e');
      return null;
    }
  }

  // Restore database from backup
  Future<bool> restoreBackup(BackupMeta backupMeta) async {
    try {
      isRestoring.value = true;
      backupProgress.value = 0.0;
      backupStatus.value = 'Preparing restore...';

      File backupFile = File(backupMeta.filePath);

      // If local file doesn't exist, try to download from Google Drive
      if (!await backupFile.exists() && backupMeta.driveFileId != null) {
        backupProgress.value = 0.2;
        backupStatus.value = 'Downloading from Google Drive...';

        if (await _initializeDriveApi()) {
          backupFile = await _downloadFromGoogleDrive(
              backupMeta.driveFileId!, backupMeta.filePath);
        }
      }

      if (!await backupFile.exists()) {
        throw Exception('Backup file not found locally or on Google Drive');
      }

      backupProgress.value = 0.4;
      backupStatus.value = 'Verifying backup integrity...';

      // Verify checksum
      final bytes = await backupFile.readAsBytes();
      final checksum = _calculateChecksum(bytes);

      if (checksum != backupMeta.checksum) {
        throw Exception('Backup file is corrupted (checksum mismatch)');
      }

      backupProgress.value = 0.6;
      backupStatus.value = 'Closing database connections...';

      // Close current database
      final db = await DatabaseHelper.instance.database;
      await db.close();

      backupProgress.value = 0.8;
      backupStatus.value = 'Restoring database...';

      // Replace current database with backup
      final dbPath = db.path;
      await backupFile.copy(dbPath);

      backupProgress.value = 0.9;
      backupStatus.value = 'Reinitializing database...';

      // Reinitialize database
      await DatabaseHelper.instance.reinitializeDatabase();

      backupProgress.value = 1.0;
      backupStatus.value = 'Database restored successfully!';

      return true;
    } catch (e) {
      backupStatus.value = 'Restore failed: $e';
      print('Restore error: $e');
      return false;
    } finally {
      isRestoring.value = false;
    }
  }

  // Download file from Google Drive
  Future<File> _downloadFromGoogleDrive(String fileId, String localPath) async {
    if (_driveApi == null) throw Exception('Google Drive API not initialized');

    try {
      final media = await _driveApi!.files.get(fileId,
          downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
      final file = File(localPath);

      final sink = file.openWrite();
      await sink.addStream(media.stream);
      await sink.close();

      return file;
    } catch (e) {
      throw Exception('Failed to download from Google Drive: $e');
    }
  }

  // Calculate file checksum
  String _calculateChecksum(List<int> bytes) {
    // Simple checksum calculation - in production, use a proper hash function
    int sum = 0;
    for (int byte in bytes) {
      sum += byte;
    }
    return sum.toString();
  }

  // Load backup history
  Future<void> loadBackupHistory() async {
    try {
      final backups = await _backupRepository.getAll();
      backupHistory.value = backups;
    } catch (e) {
      print('Failed to load backup history: $e');
    }
  }

  // Delete backup
  Future<bool> deleteBackup(BackupMeta backupMeta) async {
    try {
      // Delete from Google Drive if exists
      if (backupMeta.driveFileId != null && await _initializeDriveApi()) {
        try {
          await _driveApi!.files.delete(backupMeta.driveFileId!);
        } catch (e) {
          print('Failed to delete from Google Drive: $e');
        }
      }

      // Delete local file
      final localFile = File(backupMeta.filePath);
      if (await localFile.exists()) {
        await localFile.delete();
      }

      // Delete from database
      await _backupRepository.delete(backupMeta.id!);
      await loadBackupHistory();

      return true;
    } catch (e) {
      print('Failed to delete backup: $e');
      return false;
    }
  }

  // Get backup file size in human readable format
  String getFormattedFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024)
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  // Sign out from Google Drive
  Future<void> signOutFromGoogleDrive() async {
    try {
      await _googleSignIn?.signOut();
      _driveApi = null;
      _appFolderId = null;
      stopAutoSync();
    } catch (e) {
      print('Failed to sign out from Google Drive: $e');
    }
  }

  // Compute checksum for current database
  Future<String> _computeLocalDbChecksum() async {
    final db = await DatabaseHelper.instance.database;
    final dbFile = File(db.path);
    final bytes = await dbFile.readAsBytes();
    return _calculateChecksum(bytes);
  }

  Future<void> _loadLastUploadedChecksum() async {
    final prefs = await SharedPreferences.getInstance();
    _lastUploadedChecksum = prefs.getString(_prefsLastChecksumKey);
  }

  Future<void> _saveLastUploadedChecksum() async {
    final prefs = await SharedPreferences.getInstance();
    if (_lastUploadedChecksum != null) {
      await prefs.setString(_prefsLastChecksumKey, _lastUploadedChecksum!);
    }
  }

  // Check if backup should be created based on database changes
  Future<bool> _shouldCreateBackup() async {
    try {
      // Calculate current database checksum
      final currentChecksum = await _computeLocalDbChecksum();
      
      // If no previous checksum exists, backup is needed
      if (_lastUploadedChecksum == null) {
        return true;
      }
      
      // Compare checksums - backup needed only if different
      return currentChecksum != _lastUploadedChecksum;
    } catch (e) {
      print('Error checking if backup should be created: $e');
      // If we can't determine, err on the side of creating backup
      return true;
    }
  }

  // Enhanced error handling and categorization
  BackupError _categorizeError(String error, {String? context}) {
    final lowerError = error.toLowerCase();
    
    if (lowerError.contains('sign') || lowerError.contains('auth') || lowerError.contains('permission')) {
      requiresAuthentication.value = true;
      return BackupError(
        context: BackupErrorContext.authentication,
        message: 'Google Drive authentication required',
        technicalDetails: error,
        isRetryable: true,
      );
    } else if (lowerError.contains('quota') || lowerError.contains('storage') || lowerError.contains('space')) {
      return BackupError(
        context: BackupErrorContext.quota,
        message: 'Google Drive storage full',
        technicalDetails: error,
        isRetryable: false,
      );
    } else if (lowerError.contains('network') || lowerError.contains('connection') || lowerError.contains('timeout')) {
      return BackupError(
        context: BackupErrorContext.network,
        message: 'Network connection failed',
        technicalDetails: error,
        isRetryable: true,
      );
    } else if (lowerError.contains('not found') || lowerError.contains('404')) {
      return BackupError(
        context: BackupErrorContext.permission,
        message: 'Google Drive folder not accessible',
        technicalDetails: error,
        isRetryable: true,
      );
    } else {
      return BackupError(
        context: BackupErrorContext.unknown,
        message: 'Upload to Google Drive failed',
        technicalDetails: error,
        isRetryable: true,
      );
    }
  }

  // Get user-friendly error message
  String _getUserFriendlyErrorMessage(BackupError error) {
    switch (error.context) {
      case BackupErrorContext.authentication:
        return 'Please sign in to Google Drive to enable cloud backup';
      case BackupErrorContext.quota:
        return 'Google Drive storage full. Please free up space or upgrade';
      case BackupErrorContext.network:
        return 'Network connection failed. Backup saved locally only';
      case BackupErrorContext.permission:
        return 'Google Drive folder not accessible. Please check permissions';
      case BackupErrorContext.storage:
        return 'Local storage error. Please check available space';
      case BackupErrorContext.corruption:
        return 'Backup file corrupted. Please try again';
      default:
        return 'Upload to Google Drive failed. Backup saved locally';
    }
  }

  // Find latest backup file in Drive app folder and return its metadata
// Replace the existing _getLatestDriveBackup method:
  Future<drive.File?> _getLatestDriveBackup() async {
    if (_driveApi == null || _appFolderId == null) return null;

    try {
      final query =
          "name='lekhapal_backup.db' and parents in '$_appFolderId' and trashed=false";
      final fileList = await _driveApi!.files.list(
        q: query,
        spaces: 'drive',
        $fields: 'files(id,name,createdTime,appProperties)',
      );

      if (fileList.files?.isNotEmpty == true) {
        return fileList.files!.first; // Return the single backup file
      }
      return null;
    } catch (e) {
      print('Error getting latest Drive backup: $e');
      return null;
    }
  }

  // Download from Drive if Drive backup exists and differs from local DB
  Future<bool> syncFromDriveIfNeeded() async {
    try {
      backupStatus.value = 'Checking Drive for backups...';
      if (!await _initializeDriveApi()) return false;
      await _createAppFolder();

      final latest = await _getLatestDriveBackup();
      if (latest == null) {
        backupStatus.value = 'No Drive backup found';
        return false;
      }

      final localChecksum = await _computeLocalDbChecksum();
      final driveChecksum = latest.appProperties != null
          ? latest.appProperties!['checksum']
          : null;

      if (driveChecksum != null && driveChecksum == localChecksum) {
        backupStatus.value = 'Local data already in sync with Drive';
        return true;
      }

      // Download and restore
      final appDir = await getApplicationDocumentsDirectory();
      final tempPath = '${appDir.path}/temp_restore.db';
      backupStatus.value = 'Downloading backup from Drive...';
      final file = await _downloadFromGoogleDrive(latest.id!, tempPath);

      backupStatus.value = 'Restoring database from Drive...';
      // Replace current DB safely
      final db = await DatabaseHelper.instance.database;
      await db.close();
      final dbPath = db.path;
      await File(tempPath).copy(dbPath);
      await DatabaseHelper.instance.reinitializeDatabase();

      // Update last uploaded checksum so next push is not redundant
      _lastUploadedChecksum = driveChecksum ?? await _computeLocalDbChecksum();
      await _saveLastUploadedChecksum();
      backupStatus.value = 'Restored from Drive';
      return true;
    } catch (e) {
      print('syncFromDriveIfNeeded error: $e');
      backupStatus.value = 'Sync from Drive failed: $e';
      return false;
    }
  }

  // Add this new method to BackupService:
  Future<String?> _uploadNewDriveFile(File localFile, String checksum) async {
    if (_driveApi == null || _appFolderId == null) return null;

    try {
      final driveFile = drive.File()
        ..name = 'lekhapal_backup.db' // Fixed name
        ..parents = [_appFolderId!]
        ..appProperties = {
          'checksum': checksum,
          'created_at': DateTime.now().toIso8601String(),
          'app_version': '1.0.0',
        };

      final media = drive.Media(localFile.openRead(), localFile.lengthSync());
      final result =
          await _driveApi!.files.create(driveFile, uploadMedia: media);

      return result.id;
    } catch (e) {
      print('Failed to upload new Drive file: $e');
      return null;
    }
  }

  // Replace existing Drive backup by deleting old and uploading new
  Future<String?> _replaceExistingDriveBackup(File localFile, String checksum) async {
    if (_driveApi == null || _appFolderId == null) return null;

    try {
      // Step 1: Find existing backup file
      final existingFile = await _getLatestDriveBackup();
      
      // Step 2: Delete old backup file if it exists
      if (existingFile != null && existingFile.id != null) {
        try {
          await _driveApi!.files.delete(existingFile.id!);
          print('Deleted old backup file from Google Drive: ${existingFile.id}');
        } catch (e) {
          print('Warning: Failed to delete old backup file: $e');
          // Continue with upload even if deletion fails
        }
      }

      // Step 3: Upload new backup file
      final driveFile = drive.File()
        ..name = 'lekhapal_backup.db' // Fixed name for consistency
        ..parents = [_appFolderId!]
        ..appProperties = {
          'checksum': checksum,
          'created_at': DateTime.now().toIso8601String(),
          'app_version': '1.0.0',
        };

      final media = drive.Media(localFile.openRead(), localFile.lengthSync());
      final result = await _driveApi!.files.create(driveFile, uploadMedia: media);

      if (result.id != null) {
        print('Successfully uploaded new backup file to Google Drive: ${result.id}');
        return result.id;
      } else {
        print('Failed to get file ID from upload result');
        return null;
      }
    } catch (e) {
      print('Failed to replace existing Drive backup: $e');
      return null;
    }
  }

  // Add this new method to BackupService:
  Future<String?> _updateExistingDriveFile(
      String fileId, File localFile, String checksum) async {
    if (_driveApi == null) return null;

    try {
      // Update the existing file with new content
      final driveFile = drive.File()
        ..name = 'lekhapal_backup.db' // Keep same name
        ..appProperties = {
          'checksum': checksum,
          'created_at': DateTime.now().toIso8601String(),
          'app_version': '1.0.0',
        };

      final media = drive.Media(localFile.openRead(), localFile.lengthSync());
      final result =
          await _driveApi!.files.update(driveFile, fileId, uploadMedia: media);

      return result.id;
    } catch (e) {
      print('Failed to update existing Drive file: $e');
      return null;
    }
  }

  // Replace the existing pushToDriveIfChanged method with:
  Future<bool> pushToDriveIfChanged() async {
    if (!await _initializeDriveApi()) return false;

    try {
      await _createAppFolder();

      final localChecksum = await _computeLocalDbChecksum();
      if (_lastUploadedChecksum != null &&
          _lastUploadedChecksum == localChecksum) {
        return false; // No changes, skip upload
      }

      // Check if there's an existing backup file
      final existingFile = await _getLatestDriveBackup();
      final driveChecksum = existingFile?.appProperties != null
          ? existingFile!.appProperties!['checksum']
          : null;

      if (driveChecksum != null && driveChecksum == localChecksum) {
        _lastUploadedChecksum = localChecksum;
        await _saveLastUploadedChecksum();
        return false; // Already up to date
      }

      // Data has changed - replace the existing backup
      final db = await DatabaseHelper.instance.database;
      final dbFile = File(db.path);

      // Use the replacement strategy to ensure clean file management
      final fileId = await _replaceExistingDriveBackup(dbFile, localChecksum);

      if (fileId != null) {
        _lastUploadedChecksum = localChecksum;
        await _saveLastUploadedChecksum();
        return true;
      }

      return false;
    } catch (e) {
      print('Error in pushToDriveIfChanged: $e');
      return false;
    }
  }

  // Periodic auto-sync (upload) while app is running
  // Conditional auto-sync based on user preference
  void startAutoSync({Duration interval = const Duration(minutes: 5)}) {
    _autoSyncTimer?.cancel();

    // Only start auto-sync if mode is 'auto'
    if (syncMode.value == _syncModeAuto) {
      _autoSyncTimer = Timer.periodic(interval, (_) => pushToDriveIfChanged());
      print('Auto-sync started (every ${interval.inMinutes} minutes)');
    } else {
      print('Auto-sync disabled (manual mode)');
    }
  }

// Stop auto-sync
  void stopAutoSync() {
    _autoSyncTimer?.cancel();
    print('Auto-sync stopped');
  }

  // Update previous backup metadata when Drive file is replaced
  Future<void> _updatePreviousBackupMetadata(String newDriveFileId) async {
    try {
      // Get all existing backups that have Drive file IDs but are not the current one
      final allBackups = await _backupRepository.getAll();
      
      for (final backup in allBackups) {
        // Update any previous backup that had a Drive file ID to reflect that it's now local-only
        // since we replaced the Drive file
        if (backup.driveFileId != null && backup.driveFileId != newDriveFileId) {
          final updatedBackup = backup.copyWith(
            driveFileId: null,
            status: 'local_only',
            updatedAt: DateTime.now().toIso8601String(),
          );
          await _backupRepository.update(updatedBackup);
          print('Updated backup metadata for replaced Drive file: ${backup.id}');
        }
      }
    } catch (e) {
      print('Error updating previous backup metadata: $e');
      // Don't throw - this is cleanup, not critical functionality
    }
  }

  // Prompt user for Google Drive authentication
  Future<bool> promptForAuthentication() async {
    try {
      requiresAuthentication.value = false;
      lastError.value = null;
      
      // Attempt to re-initialize Google Drive API
      final success = await _initializeDriveApi();
      
      if (success) {
        backupStatus.value = 'Google Drive connected successfully';
        return true;
      } else {
        backupStatus.value = 'Failed to connect to Google Drive';
        return false;
      }
    } catch (e) {
      final error = _categorizeError(e.toString(), context: 'Authentication');
      lastError.value = error;
      backupStatus.value = _getUserFriendlyErrorMessage(error);
      return false;
    }
  }

  // Retry backup with enhanced error handling
  Future<bool> retryBackup({String? customName, int maxRetries = 3}) async {
    if (isBackingUp.value) {
      return false; // Already backing up
    }

    // Clear previous errors
    lastError.value = null;
    requiresAuthentication.value = false;

    int retryCount = 0;
    while (retryCount < maxRetries) {
      final success = await createBackup(customName: customName);
      
      if (success) {
        return true;
      }

      // Check if error is retryable
      final error = lastError.value;
      if (error == null || !error.isRetryable) {
        break;
      }

      retryCount++;
      if (retryCount < maxRetries) {
        // Wait before retry with exponential backoff
        final waitTime = Duration(seconds: 2 * retryCount);
        backupStatus.value = 'Retrying in ${waitTime.inSeconds} seconds... (${retryCount}/$maxRetries)';
        await Future.delayed(waitTime);
      }
    }

    return false;
  }

  // Fallback to local-only backup when Drive operations fail
  Future<bool> createLocalBackup({String? customName}) async {
    try {
      isBackingUp.value = true;
      backupProgress.value = 0.0;
      backupStatus.value = 'Creating local backup...';

      // Get database file
      final db = await DatabaseHelper.instance.database;
      final dbPath = db.path;
      final dbFile = File(dbPath);

      if (!await dbFile.exists()) {
        throw Exception('Database file not found');
      }

      backupProgress.value = 0.3;

      // Create backup directory
      final appDir = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${appDir.path}/backups');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      // Generate backup filename
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final backupName = customName ?? 'lekhapal_backup_$timestamp';
      final backupFileName = '$backupName.db';
      final backupFilePath = '${backupDir.path}/$backupFileName';

      backupProgress.value = 0.6;
      backupStatus.value = 'Copying database file...';

      // Copy database file
      await dbFile.copy(backupFilePath);
      final backupFile = File(backupFilePath);
      final fileSize = await backupFile.length();

      backupProgress.value = 0.8;
      backupStatus.value = 'Calculating checksum...';

      // Calculate checksum
      final bytes = await backupFile.readAsBytes();
      final checksum = _calculateChecksum(bytes);

      backupProgress.value = 0.9;
      backupStatus.value = 'Saving backup metadata...';

      // Save backup metadata (local only)
      final backupMeta = BackupMeta(
        backupDate: DateTime.now().toIso8601String(),
        filePath: backupFilePath,
        fileSize: fileSize,
        checksum: checksum,
        status: 'local_only',
        driveFileId: null,
        createdAt: DateTime.now().toIso8601String(),
      );

      await _backupRepository.create(backupMeta);
      await loadBackupHistory();

      backupProgress.value = 1.0;
      backupStatus.value = 'Local backup completed successfully!';

      return true;
    } catch (e) {
      backupStatus.value = 'Local backup failed: $e';
      print('Local backup error: $e');
      return false;
    } finally {
      isBackingUp.value = false;
    }
  }

  // Get detailed error information for UI
  Map<String, dynamic> getErrorDetails() {
    final error = lastError.value;
    if (error == null) return {};

    return {
      'hasError': true,
      'context': error.context.toString(),
      'message': error.message,
      'userMessage': _getUserFriendlyErrorMessage(error),
      'isRetryable': error.isRetryable,
      'requiresAuth': error.context == BackupErrorContext.authentication,
      'technicalDetails': error.technicalDetails,
    };
  }

  // Update backup status after creation (for retry scenarios)
  Future<bool> updateBackupStatus(int backupId, String status, {String? driveFileId, String? errorDetails}) async {
    try {
      final backup = await _backupRepository.getById(backupId);
      if (backup == null) return false;

      final updatedBackup = backup.copyWith(
        status: status,
        driveFileId: driveFileId ?? backup.driveFileId,
        updatedAt: DateTime.now().toIso8601String(),
      );

      final success = await _backupRepository.update(updatedBackup);
      if (success) {
        await loadBackupHistory();
      }
      return success;
    } catch (e) {
      print('Error updating backup status: $e');
      return false;
    }
  }

  // Clean up orphaned backup metadata (backups with invalid Drive file IDs)
  Future<void> cleanupOrphanedMetadata() async {
    try {
      if (!await _initializeDriveApi(silentFail: true)) return;

      final allBackups = await _backupRepository.getAll();
      final backupsWithDriveIds = allBackups.where((b) => b.driveFileId != null).toList();

      for (final backup in backupsWithDriveIds) {
        try {
          // Check if the Drive file still exists
          await _driveApi!.files.get(backup.driveFileId!);
        } catch (e) {
          // File doesn't exist, update backup to local_only
          final updatedBackup = backup.copyWith(
            status: 'local_only',
            driveFileId: null,
            updatedAt: DateTime.now().toIso8601String(),
          );
          await _backupRepository.update(updatedBackup);
          print('Cleaned up orphaned backup metadata: ${backup.id}');
        }
      }

      await loadBackupHistory();
    } catch (e) {
      print('Error cleaning up orphaned metadata: $e');
    }
  }

  // Handle quota exceeded errors with user guidance
  Future<void> handleQuotaExceeded() async {
    final error = BackupError(
      context: BackupErrorContext.quota,
      message: 'Google Drive storage quota exceeded',
      technicalDetails: 'User needs to free up space or upgrade storage plan',
      isRetryable: false,
    );
    lastError.value = error;
    backupStatus.value = 'Google Drive storage full. Backup saved locally only.';
  }

  // Graceful fallback mechanism
  Future<bool> createBackupWithFallback({String? customName}) async {
    try {
      // First attempt: Full backup with Google Drive
      final success = await createBackup(customName: customName);
      if (success) return true;

      // Check if error allows fallback
      final error = lastError.value;
      if (error != null) {
        switch (error.context) {
          case BackupErrorContext.quota:
            // Quota exceeded - inform user and create local backup
            backupStatus.value = 'Google Drive storage full. Creating local backup...';
            return await createLocalBackup(customName: customName);
          
          case BackupErrorContext.network:
            // Network issues - retry once, then fallback
            await Future.delayed(const Duration(seconds: 2));
            final retrySuccess = await createBackup(customName: customName);
            if (retrySuccess) return true;
            
            backupStatus.value = 'Network issues. Creating local backup...';
            return await createLocalBackup(customName: customName);
          
          case BackupErrorContext.authentication:
            // Auth issues - create local backup and prompt for auth
            backupStatus.value = 'Authentication required. Creating local backup...';
            requiresAuthentication.value = true;
            return await createLocalBackup(customName: customName);
          
          default:
            // Other errors - fallback to local
            backupStatus.value = 'Google Drive unavailable. Creating local backup...';
            return await createLocalBackup(customName: customName);
        }
      }

      // If no specific error, try local backup as last resort
      return await createLocalBackup(customName: customName);
    } catch (e) {
      print('Backup with fallback failed: $e');
      backupStatus.value = 'All backup methods failed: $e';
      return false;
    }
  }
}

// Custom HTTP client for Google APIs
class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }

  @override
  void close() {
    _client.close();
  }
}
