// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:integration_test/integration_test.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:lekhapal/app/services/backup_service.dart';
// import 'package:lekhapal/app/repositories/backup_repository.dart';
// import 'package:lekhapal/app/models/backup_meta.dart';
// import 'package:lekhapal/app/screens/backup/backup_screen.dart';
//
// void main() {
//   IntegrationTestWidgetsFlutterBinding.ensureInitialized();
//
//   group('Manual Backup Integration Tests', () {
//     late BackupService backupService;
//     late MockBackupRepository mockRepository;
//
//     setUp(() async {
//       // Initialize GetX
//       Get.testMode = true;
//
//       // Mock SharedPreferences
//       SharedPreferences.setMockInitialValues({
//         'sync_mode': 'manual',
//       });
//
//       // Mock BackupRepository
//       mockRepository = MockBackupRepository();
//       Get.put<BackupRepository>(mockRepository);
//
//       // Initialize BackupService
//       backupService = BackupService();
//       Get.put<BackupService>(backupService);
//     });
//
//     tearDown(() {
//       Get.reset();
//     });
//
//     testWidgets('Complete manual backup flow from UI', (WidgetTester tester) async {
//       // Build the backup screen
//       await tester.pumpWidget(
//         GetMaterialApp(
//           home: const BackupScreen(),
//         ),
//       );
//
//       // Wait for the screen to load
//       await tester.pumpAndSettle();
//
//       // Verify initial state
//       expect(find.text('Backup & Restore'), findsOneWidget);
//       expect(find.text('Manual Sync'), findsOneWidget);
//
//       // Find and tap the create backup button
//       final createBackupButton = find.text('Create Backup');
//       expect(createBackupButton, findsOneWidget);
//       await tester.tap(createBackupButton);
//       await tester.pumpAndSettle();
//
//       // Verify backup dialog appears
//       expect(find.text('Create Backup'), findsWidgets);
//       expect(find.text('Create a backup of your database'), findsOneWidget);
//
//       // Tap the create backup button in the dialog
//       final dialogCreateButton = find.text('Create Backup').last;
//       await tester.tap(dialogCreateButton);
//       await tester.pumpAndSettle();
//
//       // Wait for backup process to complete (mock will complete immediately)
//       await tester.pump(const Duration(seconds: 1));
//
//       // Verify backup was created (check for success message or updated UI)
//       // Note: In a real integration test, we would verify the actual backup file
//       expect(mockRepository.mockBackups.length, greaterThan(0));
//     });
//
//     testWidgets('Manual backup with authentication error', (WidgetTester tester) async {
//       // Set up authentication error
//       backupService.lastError.value = BackupError(
//         context: BackupErrorContext.authentication,
//         message: 'Authentication required',
//         isRetryable: true,
//       );
//       backupService.requiresAuthentication.value = true;
//
//       await tester.pumpWidget(
//         GetMaterialApp(
//           home: const BackupScreen(),
//         ),
//       );
//
//       await tester.pumpAndSettle();
//
//       // Verify error is displayed
//       expect(find.text('Last Backup Issue'), findsOneWidget);
//       expect(find.text('Sign in to Google Drive'), findsOneWidget);
//
//       // Tap the sign-in button
//       final signInButton = find.text('Sign in to Google Drive');
//       await tester.tap(signInButton);
//       await tester.pumpAndSettle();
//
//       // Verify authentication prompt was triggered
//       expect(backupService.requiresAuthentication.value, false);
//     });
//
//     testWidgets('Backup history displays correctly', (WidgetTester tester) async {
//       // Add mock backup history
//       mockRepository.mockBackups.addAll([
//         BackupMeta(
//           id: 1,
//           backupDate: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
//           filePath: '/test/backup1.db',
//           fileSize: 1024,
//           status: 'completed',
//           driveFileId: 'drive_id_1',
//           createdAt: DateTime.now().toIso8601String(),
//         ),
//         BackupMeta(
//           id: 2,
//           backupDate: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
//           filePath: '/test/backup2.db',
//           fileSize: 2048,
//           status: 'local_only',
//           driveFileId: null,
//           createdAt: DateTime.now().toIso8601String(),
//         ),
//       ]);
//
//       await tester.pumpWidget(
//         GetMaterialApp(
//           home: const BackupScreen(),
//         ),
//       );
//
//       await tester.pumpAndSettle();
//
//       // Verify backup history is displayed
//       expect(find.text('Backup History'), findsOneWidget);
//       expect(find.text('Backed up to Google Drive'), findsOneWidget);
//       expect(find.text('Local backup only'), findsOneWidget);
//       expect(find.text('Google Drive'), findsOneWidget);
//
//       // Verify backup cards are displayed
//       expect(find.byType(Card), findsWidgets);
//     });
//
//     testWidgets('Sync mode toggle works correctly', (WidgetTester tester) async {
//       await tester.pumpWidget(
//         GetMaterialApp(
//           home: const BackupScreen(),
//         ),
//       );
//
//       await tester.pumpAndSettle();
//
//       // Find the sync mode switch
//       final syncSwitch = find.byType(Switch);
//       expect(syncSwitch, findsOneWidget);
//
//       // Verify initial state (manual mode)
//       expect(find.text('Manual Sync'), findsOneWidget);
//
//       // Toggle to auto sync
//       await tester.tap(syncSwitch);
//       await tester.pumpAndSettle();
//
//       // Verify auto sync is enabled
//       expect(find.text('Auto Sync'), findsOneWidget);
//       expect(backupService.isAutoSyncEnabled, true);
//     });
//
//     testWidgets('Error recovery flow works', (WidgetTester tester) async {
//       // Set up network error
//       backupService.lastError.value = BackupError(
//         context: BackupErrorContext.network,
//         message: 'Network connection failed',
//         isRetryable: true,
//       );
//
//       await tester.pumpWidget(
//         GetMaterialApp(
//           home: const BackupScreen(),
//         ),
//       );
//
//       await tester.pumpAndSettle();
//
//       // Verify error is displayed
//       expect(find.text('Last Backup Issue'), findsOneWidget);
//
//       // Create a new backup (should trigger retry logic)
//       final createBackupButton = find.text('Create Backup');
//       await tester.tap(createBackupButton);
//       await tester.pumpAndSettle();
//
//       // Tap create in dialog
//       final dialogCreateButton = find.text('Create Backup').last;
//       await tester.tap(dialogCreateButton);
//       await tester.pumpAndSettle();
//
//       // Verify error was cleared after successful backup
//       await tester.pump(const Duration(seconds: 1));
//       expect(backupService.lastError.value, null);
//     });
//   });
// }
//
// // Mock BackupRepository for integration testing
// class MockBackupRepository extends BackupRepository {
//   List<BackupMeta> mockBackups = [];
//   BackupMeta? lastUpdatedBackup;
//
//   @override
//   Future<List<BackupMeta>> getAll() async {
//     return mockBackups;
//   }
//
//   @override
//   Future<int> create(BackupMeta entity) async {
//     final newBackup = entity.copyWith(id: mockBackups.length + 1);
//     mockBackups.add(newBackup);
//     return newBackup.id!;
//   }
//
//   @override
//   Future<bool> delete(int id) async {
//     mockBackups.removeWhere((backup) => backup.id == id);
//     return true;
//   }
//
//   @override
//   Future<bool> update(BackupMeta entity) async {
//     lastUpdatedBackup = entity;
//     final index = mockBackups.indexWhere((backup) => backup.id == entity.id);
//     if (index != -1) {
//       mockBackups[index] = entity;
//     }
//     return true;
//   }
//
//   @override
//   Future<BackupMeta?> getById(int id) async {
//     try {
//       return mockBackups.firstWhere((backup) => backup.id == id);
//     } catch (e) {
//       return null;
//     }
//   }
// }