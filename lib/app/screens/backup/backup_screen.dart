import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../components/app_button.dart';
import '../../components/app_header.dart';
import '../../services/backup_service.dart';
import '../../models/backup_meta.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({Key? key}) : super(key: key);

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final BackupService _backupService = Get.find<BackupService>();
  final TextEditingController _backupNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _backupService.loadBackupHistory();
  }

  @override
  void dispose() {
    _backupNameController.dispose();
    super.dispose();
  }

  void _showCreateBackupDialog() {
    _backupNameController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Backup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Create a backup of your database. This will be saved locally and uploaded to Google Drive.'),
            const SizedBox(height: 16),
            TextField(
              controller: _backupNameController,
              decoration: const InputDecoration(
                labelText: 'Backup Name (Optional)',
                hintText: 'Leave empty for auto-generated name',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _createBackup();
            },
            child: const Text('Create Backup'),
          ),
        ],
      ),
    );
  }

  Future<void> _createBackup() async {
    final customName = _backupNameController.text.trim().isEmpty
        ? null
        : _backupNameController.text.trim();

    final success = await _backupService.createBackup(customName: customName);

    if (!mounted) return;
    final msg = success
        ? 'Backup created successfully!'
        : (_backupService.backupStatus.value.isNotEmpty
            ? _backupService.backupStatus.value
            : 'Failed to create backup');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  void _confirmRestore(BackupMeta backup) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore Backup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to restore this backup?'),
            const SizedBox(height: 8),
            const Text(
              'This will replace all current data with the backup data. This action cannot be undone.',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            Text('Backup Date: ${_formatDate(backup.backupDate)}'),
            Text(
                'File Size: ${_backupService.getFormattedFileSize(backup.fileSize)}'),
            Text('Status: ${backup.status}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.of(context).pop();
              final ok = await _backupService.restoreBackup(backup);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(ok
                      ? 'Backup restored successfully!'
                      : 'Failed to restore backup'),
                  backgroundColor: ok ? Colors.green : Colors.red,
                ),
              );
              if (ok) Get.offAllNamed('/dashboard');
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteBackup(BackupMeta backup) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Backup'),
        content: const Text(
            'Are you sure you want to delete this backup? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final ok = await _backupService.deleteBackup(backup);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              ok ? 'Backup deleted successfully!' : 'Failed to delete backup'),
          backgroundColor: ok ? Colors.green : Colors.red,
        ),
      );
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM dd, yyyy HH:mm').format(date);
    } catch (_) {
      return dateString;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'local_only':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.cloud_done;
      case 'local_only':
        return Icons.storage;
      case 'failed':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  String _getStatusDescription(BackupMeta backup) {
    switch (backup.status.toLowerCase()) {
      case 'completed':
        return 'Backed up to Google Drive';
      case 'local_only':
        return 'Local backup only';
      case 'failed':
        return 'Backup failed';
      default:
        return backup.status;
    }
  }

  Widget _buildStatusChip(BackupMeta backup) {
    final color = _statusColor(backup.status);
    final icon = _statusIcon(backup.status);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            _getStatusDescription(backup),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(
              title: 'Backup & Restore',
              showBackButton: true,
              showThemeToggle: false,
              showProfile: false,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Card
                    Obx(() => Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.backup,
                                        color: Colors.blue, size: 24),
                                    SizedBox(width: 8),
                                    Text('Backup Status',
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (_backupService.isBackingUp.value ||
                                    _backupService.isRestoring.value) ...[
                                  Text(
                                    _backupService.backupStatus.value,
                                    style: TextStyle(
                                        fontSize: 16, color: Colors.grey[600]),
                                  ),
                                  const SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: _backupService.backupProgress.value,
                                    backgroundColor: Colors.grey[300],
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                            Colors.blue),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${(_backupService.backupProgress.value * 100).toInt()}%',
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.grey[600]),
                                  ),
                                ] else ...[
                                  // Show error information if available
                                  if (_backupService.lastError.value != null) ...[
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.error, color: Colors.red, size: 20),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Last Backup Issue',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _backupService.getErrorDetails()['userMessage'] ?? 'Unknown error',
                                            style: TextStyle(color: Colors.red[700]),
                                          ),
                                          if (_backupService.requiresAuthentication.value) ...[
                                            const SizedBox(height: 8),
                                            ElevatedButton.icon(
                                              onPressed: () async {
                                                await _backupService.promptForAuthentication();
                                              },
                                              icon: const Icon(Icons.login),
                                              label: const Text('Sign in to Google Drive'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                                foregroundColor: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ] else ...[
                                    Text('Ready to create or restore backups',
                                        style:
                                            TextStyle(color: Colors.grey[600])),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        )),

                    const SizedBox(height: 16),

// Sync Mode Toggle
                    Obx(() => Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.sync,
                                        color: Colors.blue, size: 24),
                                    SizedBox(width: 8),
                                    Text('Sync Mode',
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    _backupService.isAutoSyncEnabled
                                        ? 'Auto Sync'
                                        : 'Manual Sync',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500),
                                  ),
                                  subtitle: Text(
                                    _backupService.isAutoSyncEnabled
                                        ? 'Automatically backup to Google Drive every 5 minutes'
                                        : 'Backup only when you tap the backup button',
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.grey[600]),
                                  ),
                                  value: _backupService.isAutoSyncEnabled,
                                  onChanged: (value) {
                                    _backupService
                                        .setSyncMode(value ? 'auto' : 'manual');
                                  },
                                ),
                              ],
                            ),
                          ),
                        )),

                    const SizedBox(height: 16),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: Obx(() => AppButton(
                                text: 'Create Backup',
                                onPressed: _backupService.isBackingUp.value ||
                                        _backupService.isRestoring.value
                                    ? null
                                    : _showCreateBackupDialog,
                                icon: const Icon(Icons.backup),
                              )),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Obx(() {
                            final isAuto = _backupService.isAutoSyncEnabled;
                            return AppSecondaryButton(
                              text: isAuto
                                  ? 'Manual Backup'
                                  : 'Google Drive Backup',
                              onPressed: _backupService.isBackingUp.value ||
                                      _backupService.isRestoring.value
                                  ? null
                                  : () async {
                                      await _createBackup();
                                    },
                              icon: Icon(
                                  isAuto ? Icons.backup : Icons.cloud_upload),
                            );
                          }),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Backup History
                    const Text('Backup History',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),
                    Obx(() {
                      if (_backupService.backupHistory.isEmpty) {
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(Icons.history,
                                    size: 48, color: Colors.grey[400]),
                                const SizedBox(height: 16),
                                Text('No backups found',
                                    style: TextStyle(
                                        fontSize: 16, color: Colors.grey[600])),
                                const SizedBox(height: 8),
                                Text('Create your first backup to get started',
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.grey[600])),
                              ],
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _backupService.backupHistory.length,
                        itemBuilder: (context, index) {
                          final backup = _backupService.backupHistory[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: _statusColor(backup.status)
                                            .withOpacity(0.1),
                                        child: Icon(_statusIcon(backup.status),
                                            color: _statusColor(backup.status)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _formatDate(backup.backupDate),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Size: ${_backupService.getFormattedFileSize(backup.fileSize)}',
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (value) {
                                          switch (value) {
                                            case 'restore':
                                              _confirmRestore(backup);
                                              break;
                                            case 'delete':
                                              _deleteBackup(backup);
                                              break;
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'restore',
                                            child: Row(children: [
                                              Icon(Icons.restore),
                                              SizedBox(width: 8),
                                              Text('Restore')
                                            ]),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(children: [
                                              Icon(Icons.delete, color: Colors.red),
                                              SizedBox(width: 8),
                                              Text('Delete',
                                                  style: TextStyle(color: Colors.red))
                                            ]),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      _buildStatusChip(backup),
                                      if (backup.driveFileId != null) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: Colors.blue.withOpacity(0.3)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.cloud, size: 14, color: Colors.blue),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Google Drive',
                                                style: TextStyle(
                                                  color: Colors.blue,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
