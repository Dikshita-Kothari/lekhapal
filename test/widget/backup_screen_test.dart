import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lekhapal/app/services/backup_service.dart';
import 'package:lekhapal/app/repositories/backup_repository.dart';
import 'package:lekhapal/app/models/backup_meta.dart';
import 'package:lekhapal/app/screens/backup/backup_screen.dart';

void main() {
  group('BackupScreen Widget Tests', () {
    late BackupService backupService;
    late MockBackupRepository mockRepository;

    setUp(() async {
      // Initialize GetX
      Get.testMode = true;
      
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({
        'sync_mode': 'manual',
      });
      
      // Mock BackupRepository
      mockRepository = MockBackupRepository();
      Get.put<BackupRepository>(mockRepository);
      
      // Initialize BackupService
      backupService = BackupService();
      Get.put<BackupService>(backupService);
    });

    tearDown(() {
      Get.reset();
    });

    testWidgets('BackupScreen displays correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: const BackupScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify main elements are present
      expect(find.text('Backup & Restore'), findsOneWidget);
      expect(find.text('Backup Status'), findsOneWidget);
      expect(find.text('Sync Mode'), findsOneWidget);
      expect(find.text('Create Backup'), findsOneWidget);
      expect(find.text('Backup History'), findsOneWidget);
    });

    testWidgets('Manual sync mode displays correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: const BackupScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify manual sync mode is displayed
      expect(find.text('Manual Sync'), findsOneWidget);
      expect(find.text('Backup only when you tap the backup button'), findsOneWidget);
    });

    testWidgets('Error state displays correctly', (WidgetTester tester) async {
      // Set up error state
      backupService.lastError.value = BackupError(
        context: BackupErrorContext.authentication,
        message: 'Authentication required',
        isRetryable: true,
      );
      backupService.requiresAuthentication.value = true;

      await tester.pumpWidget(
        GetMaterialApp(
          home: const BackupScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify error display
      expect(find.text('Last Backup Issue'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
      expect(find.text('Sign in to Google Drive'), findsOneWidget);
    });

    testWidgets('Backup history displays when empty', (WidgetTester tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: const BackupScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify empty state
      expect(find.text('No backups found'), findsOneWidget);
      expect(find.text('Create your first backup to get started'), findsOneWidget);
      expect(find.byIcon(Icons.history), findsOneWidget);
    });

    testWidgets('Backup history displays with data', (WidgetTester tester) async {
      // Add mock backup data
      mockRepository.mockBackups.addAll([
        BackupMeta(
          id: 1,
          backupDate: DateTime.now().toIso8601String(),
          filePath: '/test/backup.db',
          fileSize: 1024,
          status: 'completed',
          driveFileId: 'drive_id',
          createdAt: DateTime.now().toIso8601String(),
        ),
        BackupMeta(
          id: 2,
          backupDate: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          filePath: '/test/backup2.db',
          fileSize: 2048,
          status: 'local_only',
          driveFileId: null,
          createdAt: DateTime.now().toIso8601String(),
        ),
      ]);

      await tester.pumpWidget(
        GetMaterialApp(
          home: const BackupScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify backup items are displayed
      expect(find.text('Backed up to Google Drive'), findsOneWidget);
      expect(find.text('Local backup only'), findsOneWidget);
      expect(find.text('Google Drive'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_done), findsAtLeastNWidgets(1));
      expect(find.byIcon(Icons.storage), findsAtLeastNWidgets(1));
    });

    testWidgets('Create backup dialog works', (WidgetTester tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: const BackupScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Tap create backup button
      await tester.tap(find.text('Create Backup'));
      await tester.pumpAndSettle();

      // Verify dialog appears
      expect(find.text('Create Backup'), findsWidgets);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Test cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Verify dialog is dismissed
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Sync mode toggle works', (WidgetTester tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: const BackupScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap the switch
      final switchWidget = find.byType(Switch);
      expect(switchWidget, findsOneWidget);

      // Verify initial state (manual)
      expect(find.text('Manual Sync'), findsOneWidget);

      // Toggle switch
      await tester.tap(switchWidget);
      await tester.pumpAndSettle();

      // Stop any timers to prevent test issues
      backupService.stopAutoSync();

      // Verify auto sync is enabled
      expect(find.text('Auto Sync'), findsOneWidget);
      expect(find.text('Automatically backup to Google Drive every 5 minutes'), findsOneWidget);
    });

    testWidgets('Progress indicator shows during backup', (WidgetTester tester) async {
      // Set backup in progress
      backupService.isBackingUp.value = true;
      backupService.backupProgress.value = 0.5;
      backupService.backupStatus.value = 'Creating backup...';

      await tester.pumpWidget(
        GetMaterialApp(
          home: const BackupScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify progress indicator
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Creating backup...'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
    });
  });
}

// Mock BackupRepository for widget testing
class MockBackupRepository extends BackupRepository {
  List<BackupMeta> mockBackups = [];

  @override
  Future<List<BackupMeta>> getAll() async {
    return mockBackups;
  }
  
  @override
  Future<int> create(BackupMeta entity) async {
    final newBackup = entity.copyWith(id: mockBackups.length + 1);
    mockBackups.add(newBackup);
    return newBackup.id!;
  }
  
  @override
  Future<bool> delete(int id) async {
    mockBackups.removeWhere((backup) => backup.id == id);
    return true;
  }
  
  @override
  Future<bool> update(BackupMeta entity) async {
    final index = mockBackups.indexWhere((backup) => backup.id == entity.id);
    if (index != -1) {
      mockBackups[index] = entity;
    }
    return true;
  }

  @override
  Future<BackupMeta?> getById(int id) async {
    try {
      return mockBackups.firstWhere((backup) => backup.id == id);
    } catch (e) {
      return null;
    }
  }
}