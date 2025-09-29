# Implementation Plan

- [x] 1. Fix Google Sign-In initialization in BackupService
  - Add proper initialization of GoogleSignIn instance in onInit() method
  - Create _ensureGoogleSignInInitialized() method to handle lazy initialization
  - Update _initializeDriveApi() to call initialization method first
  - _Requirements: 1.4, 3.1, 3.2_

- [x] 2. Implement checksum-based duplicate detection for manual backups
  - Create _shouldCreateBackup() method to compare current DB checksum with last uploaded
  - Modify createBackup() method to check for changes before proceeding
  - Add user feedback when no backup is needed due to no changes
  - _Requirements: 5.1, 5.2, 5.3_

- [x] 3. Enhance manual backup flow to properly upload to Google Drive
  - Modify createBackup() method to ensure Google Drive upload in manual mode
  - Fix the logic that currently only uploads in auto-sync mode
  - Add proper error handling for Google Drive upload failures in manual context
  - _Requirements: 1.1, 1.2, 1.3_

- [x] 4. Implement Google Drive file replacement strategy
  - Create _replaceExistingDriveBackup() method to delete old backup and upload new one
  - Modify upload logic to replace existing backup file instead of creating multiple files
  - Update backup metadata with new Drive file ID after successful replacement
  - _Requirements: 5.4, 6.5_

- [x] 5. Add comprehensive error handling and user feedback
  - Create BackupErrorContext enum for different error types
  - Implement context-specific error messages for manual backup failures
  - Add authentication prompts when Google Drive sign-in is required
  - Update progress indicators to show Google Drive upload status
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 4.1, 4.2, 4.3, 4.4_

- [x] 6. Update backup status and metadata handling
  - Ensure backup status is set to "completed" when Google Drive upload succeeds
  - Set status to "local_only" with specific error details when upload fails
  - Update backup metadata to include Drive file ID for successful uploads
  - Implement proper cleanup of old backup metadata when files are replaced
  - _Requirements: 1.2, 1.3, 6.1, 6.2_

- [x] 7. Enhance backup history UI to reflect Google Drive status
  - Update backup list UI to clearly show which backups are in Google Drive vs local only
  - Add visual indicators for different backup statuses (completed, local_only, failed)
  - Ensure restore functionality works with both local and Google Drive backups
  - _Requirements: 6.3, 6.4_

- [x] 8. Add comprehensive error recovery and fallback mechanisms
  - Implement fallback to local-only backup when Google Drive operations fail
  - Add retry mechanisms for transient network failures
  - Ensure graceful handling of authentication failures and quota exceeded errors
  - _Requirements: 3.3, 4.1, 4.2, 4.3, 4.4_

- [x] 9. Write unit tests for new backup logic
  - Test checksum comparison and duplicate detection logic
  - Test Google Sign-In initialization and authentication flows
  - Test error handling for various failure scenarios
  - Test Drive file replacement and metadata updates
  - _Requirements: All requirements validation_

- [x] 10. Write integration tests for end-to-end manual backup flow
  - Test complete manual backup flow from UI to Google Drive upload
  - Test backup creation with and without data changes
  - Test error scenarios and user feedback
  - Test backup history updates and UI reflection
  - _Requirements: All requirements validation_