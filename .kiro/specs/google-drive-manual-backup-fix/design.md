# Design Document

## Overview

This design addresses the critical issue where manual backups in the Lekhapal app are not being uploaded to Google Drive. The current implementation has a logic flaw where Google Drive initialization and upload only occurs in auto-sync mode, leaving manual backups as local-only. This design ensures that manual backups properly authenticate with Google Drive and upload successfully, while also implementing intelligent duplicate detection to avoid unnecessary uploads.

## Architecture

### Current Problem Analysis

The current `BackupService.createBackup()` method has the following issues:

1. **Missing Google Sign-In Initialization**: The `_initializeGoogleSignIn()` method is defined but never called
2. **Incomplete Error Handling**: Google Drive upload failures don't provide specific error context
3. **No Duplicate Detection**: Manual backups are created even when data hasn't changed
4. **Inconsistent Drive File Management**: Old backup files in Google Drive are not cleaned up

### Proposed Solution Architecture

```
Manual Backup Flow:
1. User triggers manual backup
2. Initialize Google Sign-In (if not already done)
3. Calculate current database checksum
4. Compare with last uploaded checksum
5. If different:
   - Create local backup file
   - Authenticate with Google Drive
   - Delete old backup from Drive (if exists)
   - Upload new backup to Drive
   - Update local metadata
6. If same: Skip backup creation
```

## Components and Interfaces

### Modified BackupService Methods

#### 1. Enhanced `createBackup()` Method
```dart
Future<bool> createBackup({String? customName}) async {
  // Add checksum comparison logic
  // Ensure Google Sign-In initialization
  // Implement proper error handling with context
}
```

#### 2. New `_ensureGoogleSignInInitialized()` Method
```dart
Future<bool> _ensureGoogleSignInInitialized() async {
  // Initialize GoogleSignIn if null
  // Handle authentication flow
  // Return success/failure status
}
```

#### 3. Enhanced `_initializeDriveApi()` Method
```dart
Future<bool> _initializeDriveApi() async {
  // Call _ensureGoogleSignInInitialized() first
  // Improved error handling and user feedback
  // Better authentication state management
}
```

#### 4. New `_shouldCreateBackup()` Method
```dart
Future<bool> _shouldCreateBackup() async {
  // Compare current DB checksum with last uploaded
  // Return true if backup is needed
}
```

#### 5. Enhanced `_replaceExistingDriveBackup()` Method
```dart
Future<String?> _replaceExistingDriveBackup(File localFile, String checksum) async {
  // Delete old backup file from Drive
  // Upload new backup file
  // Return new Drive file ID
}
```

### Error Handling Strategy

#### Error Context Enum
```dart
enum BackupErrorContext {
  googleSignInFailed,
  driveApiInitFailed,
  networkError,
  quotaExceeded,
  fileUploadFailed,
  authenticationRequired
}
```

#### Enhanced Error Messages
- **Authentication Required**: "Please sign in to Google Drive to enable cloud backup"
- **Network Issues**: "Network connection failed. Backup saved locally only"
- **Quota Exceeded**: "Google Drive storage full. Please free up space or upgrade"
- **Upload Failed**: "Upload to Google Drive failed: [specific error]. Backup saved locally"

## Data Models

### Enhanced BackupMeta Model
The existing `BackupMeta` model already supports the required fields:
- `driveFileId`: For tracking Google Drive file association
- `status`: For indicating backup completion status
- `checksum`: For duplicate detection

### New Checksum Tracking
Utilize existing SharedPreferences keys:
- `_prefsLastChecksumKey`: Track last successfully uploaded checksum
- Store checksum after successful Drive upload

## Error Handling

### Authentication Flow
1. **First Time Users**: Prompt for Google Sign-In during manual backup
2. **Authentication Failures**: Clear error messaging with retry options
3. **Permission Issues**: Guide users through Google Drive permission setup

### Network and API Failures
1. **Network Connectivity**: Detect and handle offline scenarios
2. **Google Drive API Errors**: Parse and display meaningful error messages
3. **Quota Limitations**: Specific messaging for storage quota issues

### Fallback Behavior
1. **Drive Upload Fails**: Always save backup locally with "local_only" status
2. **Authentication Fails**: Provide option to retry or continue with local backup
3. **API Unavailable**: Graceful degradation to local-only mode

## Testing Strategy

### Unit Tests
1. **Checksum Comparison Logic**: Test duplicate detection accuracy
2. **Google Sign-In Initialization**: Mock authentication flows
3. **Error Handling**: Test all error scenarios with appropriate responses
4. **Drive File Management**: Test old file deletion and new file upload

### Integration Tests
1. **End-to-End Manual Backup**: Complete flow from UI to Google Drive
2. **Authentication State Management**: Test sign-in/sign-out scenarios
3. **Network Failure Recovery**: Test offline/online transitions
4. **Duplicate Backup Prevention**: Verify no unnecessary backups are created

### User Acceptance Tests
1. **First-Time User Experience**: New user creating first manual backup
2. **Existing User Workflow**: User with existing Google Drive backups
3. **Error Recovery**: User experience during various failure scenarios
4. **Status Feedback**: Verify clear progress and completion messaging

## Implementation Phases

### Phase 1: Core Functionality Fix
1. Fix Google Sign-In initialization in manual backup flow
2. Implement proper Google Drive upload for manual backups
3. Add basic duplicate detection using checksum comparison

### Phase 2: Enhanced Error Handling
1. Implement comprehensive error context and messaging
2. Add user-friendly authentication prompts
3. Improve progress feedback during backup process

### Phase 3: Drive File Management
1. Implement old backup file deletion from Google Drive
2. Add backup history synchronization with Drive state
3. Optimize storage usage by maintaining single backup file

### Phase 4: Testing and Validation
1. Comprehensive testing of all scenarios
2. User experience validation
3. Performance optimization for large database files

## Security Considerations

### Authentication Security
1. **OAuth 2.0 Flow**: Maintain secure Google OAuth implementation
2. **Token Management**: Proper handling of authentication tokens
3. **Permission Scope**: Minimal required Google Drive permissions

### Data Protection
1. **Checksum Verification**: Ensure backup integrity during upload/download
2. **Encryption**: Leverage Google Drive's built-in encryption
3. **Access Control**: Backups stored in app-specific folder only

## Performance Considerations

### Upload Optimization
1. **Incremental Uploads**: Only upload when data changes (checksum-based)
2. **Compression**: Consider database compression before upload
3. **Progress Tracking**: Accurate progress indicators for large files

### Storage Management
1. **Single File Strategy**: Maintain one backup file in Google Drive
2. **Local Cleanup**: Remove old local backup files periodically
3. **Quota Monitoring**: Track Google Drive usage and warn users

## Backward Compatibility

### Existing Backup History
1. **Migration Strategy**: Existing local backups remain functional
2. **Status Updates**: Update existing backup statuses appropriately
3. **Drive File Association**: Link existing backups to Drive files where possible

### User Settings
1. **Sync Mode Preservation**: Maintain user's current sync mode preference
2. **Authentication State**: Preserve existing Google Drive authentication
3. **Backup Preferences**: Keep existing backup naming and scheduling preferences