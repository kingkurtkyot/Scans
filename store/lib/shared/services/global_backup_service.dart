import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

class GlobalBackupService {
  Future<List<File>> _getDbFiles() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    return [
      File(p.join(dbFolder.path, 'my_store_db.sqlite')),
      File(p.join(dbFolder.path, 'wallet_db.sqlite')),
    ];
  }

  Future<String?> backupAllDatabases() async {
    try {
      final dbFiles = await _getDbFiles();
      final downloads = await getDownloadsDirectory();
      if (downloads == null) throw Exception('Downloads directory not accessible');

      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final backupFolder = Directory(p.join(downloads.path, 'SuperApp_Backup_$timestamp'));
      await backupFolder.create();

      for (final dbFile in dbFiles) {
        if (await dbFile.exists()) {
          final backupFile = File(p.join(backupFolder.path, p.basename(dbFile.path)));
          await dbFile.copy(backupFile.path);
        }
      }
      return backupFolder.path;
    } catch (e) {
      debugPrint('Backup Error: $e');
      return null;
    }
  }

  Future<String> restoreDatabase() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['sqlite', 'db'],
      );

      if (result == null || result.files.single.path == null) {
        return 'cancelled'; // User canceled
      }

      final selectedFile = File(result.files.single.path!);
      final fileName = p.basename(selectedFile.path).toLowerCase();
      
      final dbFolder = await getApplicationDocumentsDirectory();
      File? targetDb;
      String dbName = '';

      if (fileName.contains('my_store_db')) {
        targetDb = File(p.join(dbFolder.path, 'my_store_db.sqlite'));
        dbName = 'My Store';
      } else if (fileName.contains('wallet_db')) {
        targetDb = File(p.join(dbFolder.path, 'wallet_db.sqlite'));
        dbName = 'Wallet Tracker';
      } else {
        return 'invalid_file';
      }

      await selectedFile.copy(targetDb.path);
      return 'success_$dbName';
    } catch (e) {
      debugPrint('Restore Error: $e');
      return 'error';
    }
  }
}

final globalBackupServiceProvider = Provider<GlobalBackupService>((ref) {
  return GlobalBackupService();
});
