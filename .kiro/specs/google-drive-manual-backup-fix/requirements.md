# Requirements Document

## Introduction

The Lekhapal backup system currently has a critical issue where manual backups are not being uploaded to Google Drive as intended. When users are in manual mode and create a backup, the system only saves the backup locally with status "local_only" instead of uploading it to Google Drive. This defeats the purpose of having cloud backup functionality and leaves users without proper data protection.

## Requirements

### Requirement 1

**User Story:** As a user in manual backup mode, I want my backups to be uploaded to Google Drive when I manually create them, so that my data is safely stored in the cloud.

#### Acceptance Criteria

1. WHEN a user is in manual sync mode AND creates a backup THEN the system SHALL attempt to upload the backup to Google Drive
2. WHEN the Google Drive upload is successful THEN the backup status SHALL be set to "completed"
3. WHEN the Google Drive upload fails THEN the backup status SHALL be set to "local_only" with appropriate error messaging
4. WHEN Google Drive API is not initialized THEN the system SHALL prompt the user to sign in to Google Drive before proceeding

### Requirement 2

**User Story:** As a user, I want clear feedback about the Google Drive upload process during manual backup creation, so that I know whether my backup was successfully stored in the cloud.

#### Acceptance Criteria

1. WHEN a manual backup is being created THEN the system SHALL display progress indicators for each step including "Uploading to Google Drive"
2. WHEN Google Drive upload succeeds THEN the system SHALL show "Backup completed successfully!" message
3. WHEN Google Drive upload fails THEN the system SHALL show "Backup saved locally (Drive upload failed)" with specific error details
4. WHEN Google Drive is not authenticated THEN the system SHALL show "Please sign in to Google Drive to enable cloud backup"

### Requirement 3

**User Story:** As a user, I want the manual backup process to properly initialize Google Drive authentication, so that I can successfully upload backups even if I haven't used auto-sync before.

#### Acceptance Criteria

1. WHEN a user creates a manual backup AND Google Drive is not authenticated THEN the system SHALL initialize Google Sign-In
2. WHEN Google Sign-In is successful THEN the system SHALL proceed with the backup upload
3. WHEN Google Sign-In fails THEN the system SHALL save the backup locally and inform the user about the authentication failure
4. WHEN Google Drive API initialization fails THEN the system SHALL provide clear error messaging and fallback to local-only backup

### Requirement 4

**User Story:** As a user, I want the backup system to distinguish between auto-sync failures and manual backup failures, so that I understand why my backup didn't upload to Google Drive.

#### Acceptance Criteria

1. WHEN in manual mode AND Google Drive upload fails THEN the error message SHALL be specific to manual backup context
2. WHEN in auto mode AND Google Drive sync fails THEN the error message SHALL be specific to auto-sync context
3. WHEN Google Drive quota is exceeded THEN the system SHALL provide specific quota error messaging
4. WHEN network connectivity issues occur THEN the system SHALL provide network-specific error messaging

### Requirement 5

**User Story:** As a user, I want the backup system to only create new backups when my data has actually changed, so that I don't waste storage space and processing time on duplicate backups.

#### Acceptance Criteria

1. WHEN a user creates a manual backup THEN the system SHALL compare the current database checksum with the last uploaded backup checksum
2. WHEN the database has not changed since the last backup THEN the system SHALL display "No changes detected - backup not needed" and not create a new backup
3. WHEN the database has changed THEN the system SHALL proceed with creating a new backup
4. WHEN creating a new backup AND a previous backup exists in Google Drive THEN the system SHALL delete the old backup file from Google Drive before uploading the new one

### Requirement 6

**User Story:** As a user, I want the backup history to accurately reflect whether my manual backups were successfully uploaded to Google Drive, so that I can verify my data protection status.

#### Acceptance Criteria

1. WHEN a manual backup is successfully uploaded to Google Drive THEN the backup metadata SHALL include the Drive file ID
2. WHEN a manual backup fails to upload THEN the backup metadata SHALL have null Drive file ID and "local_only" status
3. WHEN viewing backup history THEN the UI SHALL clearly indicate which backups are stored in Google Drive vs locally only
4. WHEN a backup has Drive file ID THEN the restore process SHALL be able to download from Google Drive if local file is missing
5. WHEN an old backup is replaced in Google Drive THEN the local backup history SHALL reflect the updated Drive file ID