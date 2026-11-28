import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/services/android_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class BackupEntry {
  final String path;
  final DateTime createdAt;
  final String slot;
  final int sizeBytes;

  const BackupEntry({
    required this.path,
    required this.createdAt,
    required this.slot,
    required this.sizeBytes,
  });

  String get slotTitle {
    switch (slot) {
      case 'morning':
        return 'پشتیبان صبح';
      case 'noon':
        return 'پشتیبان ساعت ۱۲';
      case 'evening':
        return 'پشتیبان ساعت ۲۰';
      default:
        return 'پشتیبان دستی';
    }
  }
}

class BackupService extends GetxService with WidgetsBindingObserver {
  static const _filePrefix = 'khesht_backup_';
  static const _restoreSyncMarker = 'restore_sync_pending.flag';
  static const _clearMessagesMarker = 'clear_messages_for_manual_sql_v1.done';
  static final _filePattern = RegExp(
    r'^khesht_backup_(?:(\d{8})_(morning|noon|evening|manual)(?:_\d{6})?|(\d{14}))\.sqlite$',
  );

  final AppDatabase database;
  final RxBool busy = false.obs;
  final RxList<BackupEntry> backups = <BackupEntry>[].obs;
  Timer? _scheduleTimer;
  bool _initialized = false;
  bool _backupInProgress = false;
  bool restoredDatabasePrepared = false;
  String? lastManualExportPath;

  BackupService(this.database);

  /// Applies a staged restore before the database is opened. Replacing the
  /// live file while Drift is still serving queries can crash the app because
  /// background listeners may use the closed executor during shutdown.
  static Future<void> applyPendingRestore() async {
    final documents = await getApplicationDocumentsDirectory();
    final databasePath = p.join(documents.path, 'db.sqlite');
    final temporary = File('$databasePath.restore');
    if (!await temporary.exists()) return;

    for (final suffix in const ['-wal', '-shm']) {
      final sidecar = File('$databasePath$suffix');
      if (await sidecar.exists()) await sidecar.delete();
    }
    final liveDatabase = File(databasePath);
    if (await liveDatabase.exists()) await liveDatabase.delete();
    await temporary.rename(databasePath);
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
    try {
      // The database uses LazyDatabase, so make sure its file and migrations
      // are ready before the first automatic snapshot is attempted.
      await database.customSelect('SELECT 1').get();
      await _clearMessagesForManualSqlOnce();
      restoredDatabasePrepared = await _prepareRestoredDatabaseForSync();
      await refreshBackups();
      await _runDueBackups(DateTime.now());
      await refreshBackups();
      _scheduleNextRun();
    } catch (error, stackTrace) {
      print('[BACKUP] scheduler initialization failed: $error');
      print(stackTrace);
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _scheduleTimer?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_runDueBackups(DateTime.now()));
    }
  }

  Future<Directory> _backupDirectory() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(documents.path, 'backups'));
    if (!await directory.exists()) await directory.create(recursive: true);
    return directory;
  }

  Future<void> refreshBackups({bool importDownloads = true}) async {
    final directory = await _backupDirectory();
    try {
      if (importDownloads) {
        await AndroidService.importBackupFilesFromDownloads(directory.path);
      }
    } catch (error) {
      print('[BACKUP] public Downloads import failed: $error');
    }
    final entries = <BackupEntry>[];
    await for (final entity in directory.list()) {
      if (entity is! File) continue;
      final match = _filePattern.firstMatch(p.basename(entity.path));
      if (match == null) continue;
      final stat = await entity.stat();
      entries.add(
        BackupEntry(
          path: entity.path,
          createdAt: stat.modified,
          slot: match.group(2) ?? 'manual',
          sizeBytes: stat.size,
        ),
      );
    }
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    backups.assignAll(entries);
  }

  Future<String?> importBackupFromStorage() async {
    final directory = await _backupDirectory();
    final imported = await AndroidService.pickBackupFile(directory.path);
    if (imported == null || imported.trim().isEmpty) return null;
    await refreshBackups(importDownloads: false);
    final importedPath = p.join(directory.path, imported);
    if (!backups.any((entry) => entry.path == importedPath)) {
      throw StateError('فایل انتخاب‌شده به فهرست پشتیبان اضافه نشد.');
    }
    return importedPath;
  }

  /// Clear the SMS rows that were collected before the manual server import.
  /// A marker keeps this one-time cleanup from affecting future messages.
  Future<void> _clearMessagesForManualSqlOnce() async {
    final documents = await getApplicationDocumentsDirectory();
    final marker = File(p.join(documents.path, _clearMessagesMarker));
    if (await marker.exists()) return;

    await database.customStatement('DELETE FROM message');
    await marker.writeAsString(DateTime.now().toIso8601String(), flush: true);
  }

  Future<void> shareBackup(BackupEntry entry) async {
    final source = File(entry.path);
    if (!await source.exists()) {
      throw StateError('فایل نسخهٔ پشتیبان پیدا نشد.');
    }

    final sqlSource = File(p.setExtension(entry.path, '.sql'));
    if (!await sqlSource.exists()) {
      await _writePendingSql(sqlSource);
    }

    final temporaryFolder = await getTemporaryDirectory();
    final shareId = DateTime.now().microsecondsSinceEpoch;
    final sharedFile = File(
      p.join(
        temporaryFolder.path,
        'share_${shareId}_${p.basename(entry.path)}',
      ),
    );
    final sharedSqlFile = File(
      p.join(
        temporaryFolder.path,
        'share_${shareId}_${p.basename(sqlSource.path)}',
      ),
    );
    await source.copy(sharedFile.path);
    await sqlSource.copy(sharedSqlFile.path);
    await AndroidService.shareFiles([
      sharedFile.path,
      sharedSqlFile.path,
    ], title: 'اشتراک‌گذاری نسخه پشتیبان و کوئری SQL');
  }

  Future<BackupEntry?> createBackupNow() async {
    return _createBackup(DateTime.now(), 'manual');
  }

  Future<BackupEntry?> _createBackup(DateTime now, String slot) async {
    if (_backupInProgress) return null;
    _backupInProgress = true;
    busy.value = true;
    try {
      final directory = await _backupDirectory();
      final date = DateFormat('yyyyMMdd').format(now);
      final suffix = slot == 'manual'
          ? '_${DateFormat('HHmmss').format(now)}'
          : '';
      final file = File(
        p.join(directory.path, '${_filePrefix}${date}_${slot}$suffix.sqlite'),
      );
      await _writeSnapshot(file);
      if (slot == 'manual') {
        lastManualExportPath = null;
        try {
          final exportedPath = await AndroidService.exportFileToDownloads(
            file.path,
            fileName: p.basename(file.path),
            mimeType: 'application/x-sqlite3',
          );
          lastManualExportPath = exportedPath;
        } catch (error) {
          print('[BACKUP] public Downloads export failed: $error');
          Get.snackbar(
            'پشتیبان اطلاعات',
            'ذخیره در پوشه Backup انجام نشد؛ نسخه داخلی ذخیره شد.',
          );
        }
      }
      await _removeOldBackups(now);
      await refreshBackups();
      return backups.firstWhereOrNull((entry) => entry.path == file.path);
    } catch (error) {
      print('[BACKUP] snapshot failed: $error');
      Get.snackbar('پشتیبان اطلاعات', 'ساخت نسخهٔ پشتیبان انجام نشد: $error');
      return null;
    } finally {
      busy.value = false;
      _backupInProgress = false;
    }
  }

  Future<void> _writeSnapshot(File destination) async {
    final documents = await getApplicationDocumentsDirectory();
    final source = File(p.join(documents.path, 'db.sqlite'));
    if (!await source.exists()) {
      throw StateError('فایل دیتابیس پیدا نشد.');
    }

    if (await destination.exists()) await destination.delete();
    try {
      await database.customStatement('PRAGMA wal_checkpoint(FULL)');
      final escapedPath = destination.path.replaceAll("'", "''");
      await database.customStatement("VACUUM INTO '$escapedPath'");
    } catch (_) {
      await source.copy(destination.path);
    }
    if (!await destination.exists()) {
      throw StateError('فایل نسخهٔ پشتیبان ساخته نشد.');
    }
  }

  /// Creates MySQL INSERT ... ON DUPLICATE KEY UPDATE statements for records
  /// waiting for synchronization.
  /// This is intentionally a temporary export path for manual recovery.
  Future<void> _writePendingSql(File destination) async {
    const tableNames = <String, String>{
      'person': 'people',
      'person_role': 'person_roles',
      'invoice': 'invoices',
      'invoice_detail': 'invoice_details',
      'submit': 'submits',
      'submit_detail': 'submit_details',
      'returned': 'returneds',
      'message': 'messages',
      'ware_house': 'ware_houses',
      'phone': 'phones',
      'address': 'addresses',
      'ware': 'wares',
      'category': 'categories',
      'category_color': 'category_colors',
      'color': 'colors',
      'factory': 'factories',
      'pay': 'pays',
      'cheque': 'cheques',
      'bank': 'banks',
    };

    final sql = StringBuffer()
      ..writeln('-- Khesht pending synchronization export')
      ..writeln('-- Generated at ${DateTime.now().toIso8601String()}')
      ..writeln('START TRANSACTION;')
      ..writeln();
    var statementCount = 0;

    for (final entry in tableNames.entries) {
      final table = entry.key;
      final mysqlTable = entry.value;
      final columns = await database
          .customSelect('PRAGMA table_info("$table")')
          .get();
      final primaryKeys = columns
          .where((column) => (column.data['pk'] as num?)?.toInt() != 0)
          .map((column) => column.data['name']?.toString())
          .whereType<String>()
          .toList();
      if (primaryKeys.isEmpty ||
          !columns.any((column) => column.data['name'] == 'sync_status')) {
        continue;
      }

      final rows = await database
          .customSelect(
            'SELECT * FROM "$table" WHERE sync_status = ?',
            variables: [Variable.withString('pending')],
          )
          .get();
      if (rows.isEmpty) continue;

      final columnNames = columns
          .map((column) => column.data['name']?.toString())
          .whereType<String>()
          .where((column) => column != 'sync_status')
          .toList();
      final columnTypes = <String, String>{
        for (final column in columns)
          column.data['name'].toString(): column.data['type']?.toString() ?? '',
      };

      sql.writeln('-- $mysqlTable: ${rows.length} record(s)');
      for (final row in rows) {
        final data = row.data;
        var hasPrimaryKey = true;
        for (final key in primaryKeys) {
          final value = data[key];
          if (value == null) {
            hasPrimaryKey = false;
            break;
          }
        }
        if (!hasPrimaryKey) continue;

        final updates = <String>[];
        for (final column in columnNames) {
          if (primaryKeys.contains(column)) continue;
          updates.add(
            '`${_mysqlIdentifier(column)}` = VALUES(`${_mysqlIdentifier(column)}`)',
          );
        }
        if (updates.isEmpty) continue;
        final insertColumns = columnNames
            .map((column) => '`${_mysqlIdentifier(column)}`')
            .join(', ');
        final insertValues = columnNames
            .map(
              (column) =>
                  _mysqlLiteral(data[column], columnTypes[column] ?? ''),
            )
            .join(', ');
        sql
          ..writeln(
            'INSERT INTO `${_mysqlIdentifier(mysqlTable)}` ($insertColumns)',
          )
          ..writeln('VALUES ($insertValues)')
          ..writeln('ON DUPLICATE KEY UPDATE ${updates.join(', ')};')
          ..writeln();
        statementCount++;
      }
    }

    sql
      ..writeln('-- $statementCount INSERT/UPDATE statement(s)')
      ..writeln('COMMIT;');
    await destination.writeAsString(sql.toString(), flush: true);
  }

  String _mysqlIdentifier(String value) => value.replaceAll('`', '``');

  String _mysqlLiteral(Object? value, String columnType) {
    if (value == null) return 'NULL';
    if (value is bool) return value ? '1' : '0';
    if (value is num) return value.toString();

    var text = value.toString();
    if (columnType.toUpperCase().contains('DATE') ||
        columnType.toUpperCase().contains('TIME')) {
      final date = DateTime.tryParse(text);
      if (date != null) {
        text = DateFormat('yyyy-MM-dd HH:mm:ss').format(date.toLocal());
      }
    }
    return "'${text.replaceAll('\\', '\\\\').replaceAll("'", "''")}'";
  }

  Future<bool> _prepareRestoredDatabaseForSync() async {
    final documents = await getApplicationDocumentsDirectory();
    final marker = File(p.join(documents.path, _restoreSyncMarker));
    if (!await marker.exists()) return false;

    const syncTables = [
      'person',
      'person_role',
      'invoice',
      'invoice_detail',
      'submit',
      'submit_detail',
      'returned',
      'message',
      'ware_house',
      'phone',
      'address',
      'ware',
      'category',
      'category_color',
      'color',
      'factory',
      'pay',
      'cheque',
    ];
    await database.transaction(() async {
      for (final table in syncTables) {
        await database.customStatement('''
          UPDATE $table
          SET sync_status = CASE
            WHEN sync_status IN ('deleted', 'deleted_synced') THEN 'deleted'
            ELSE 'pending'
          END
        ''');
      }
    });
    await marker.delete();
    print('[BACKUP] restored database marked for server synchronization');
    return true;
  }

  Future<void> _runDueBackups(DateTime now) async {
    await _removeOldBackups(now);
    final hasFetchedData = await database
        .customSelect('SELECT 1 FROM fetch LIMIT 1')
        .get();
    if (hasFetchedData.isEmpty) {
      await refreshBackups();
      _scheduleNextRun();
      return;
    }
    final day = DateTime(now.year, now.month, now.day);
    if (now.hour >= 6 && !_hasSlot(day, 'morning')) {
      await _createBackup(now, 'morning');
    }
    if (now.hour >= 12 && !_hasSlot(day, 'noon')) {
      await _createBackup(now, 'noon');
    }
    if (now.hour >= 20 && !_hasSlot(day, 'evening')) {
      await _createBackup(now, 'evening');
    }
    await refreshBackups();
    _scheduleNextRun();
  }

  bool _hasSlot(DateTime day, String slot) {
    final date = DateFormat('yyyyMMdd').format(day);
    return backups.any(
      (entry) =>
          entry.slot == slot &&
          p.basename(entry.path).startsWith('${_filePrefix}${date}_'),
    );
  }

  void _scheduleNextRun() {
    _scheduleTimer?.cancel();
    final now = DateTime.now();
    final candidates = <DateTime>[
      DateTime(now.year, now.month, now.day, 6),
      DateTime(now.year, now.month, now.day, 12),
      DateTime(now.year, now.month, now.day, 20),
      DateTime(now.year, now.month, now.day + 1, 6),
    ].where((time) => time.isAfter(now)).toList();
    if (candidates.isEmpty) return;
    final next = candidates.first;
    _scheduleTimer = Timer(next.difference(now), () {
      unawaited(_runDueBackups(DateTime.now()));
    });
  }

  Future<void> _removeOldBackups(DateTime now) async {
    final directory = await _backupDirectory();
    final cutoff = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 2));
    await for (final entity in directory.list()) {
      if (entity is! File || !p.basename(entity.path).startsWith(_filePrefix)) {
        continue;
      }
      final modified = (await entity.stat()).modified;
      final backupDay = DateTime(modified.year, modified.month, modified.day);
      if (backupDay.isBefore(cutoff)) await entity.delete();
    }
  }

  Future<void> restoreBackup(BackupEntry entry) async {
    if (_backupInProgress) return;
    _backupInProgress = true;
    busy.value = true;
    try {
      final backup = File(entry.path);
      if (!await backup.exists())
        throw StateError('نسخهٔ انتخاب‌شده پیدا نشد.');

      final documents = await getApplicationDocumentsDirectory();
      final databasePath = p.join(documents.path, 'db.sqlite');
      final temporaryPath = '$databasePath.restore';
      final temporary = File(temporaryPath);
      final marker = File(p.join(documents.path, _restoreSyncMarker));
      if (await temporary.exists()) await temporary.delete();

      await backup.copy(temporaryPath);
      await marker.writeAsString(DateTime.now().toIso8601String());

      // The staged file is applied on the next process start, before Drift
      // opens the database. This keeps all current database listeners alive
      // until the operating system closes the activity.
      await SystemNavigator.pop();
    } catch (error) {
      Get.snackbar('بازیابی اطلاعات', 'بازیابی انجام نشد: $error');
    } finally {
      busy.value = false;
      _backupInProgress = false;
    }
  }

  /// Stages the newest internal backup for the next process start. This is
  /// used only when the first server fetch after a cleared database does not
  /// begin in time. Unlike a user-requested restore, it intentionally does
  /// not mark every restored row as pending for upload.
  Future<bool> restoreLatestBackupAfterInitialFetchTimeout() async {
    if (_backupInProgress) return false;

    try {
      await refreshBackups();
      final entry = backups.isEmpty ? null : backups.first;
      if (entry == null) {
        print(
          '[BACKUP] no internal backup available for initial fetch fallback',
        );
        return false;
      }

      final backup = File(entry.path);
      if (!await backup.exists()) return false;

      final documents = await getApplicationDocumentsDirectory();
      final databasePath = p.join(documents.path, 'db.sqlite');
      final temporaryPath = '$databasePath.restore';
      final temporary = File(temporaryPath);
      if (await temporary.exists()) await temporary.delete();

      await backup.copy(temporaryPath);
      print(
        '[BACKUP] staged newest internal backup after initial fetch timeout: ${entry.path}',
      );
      await SystemNavigator.pop();
      return true;
    } catch (error, stackTrace) {
      print('[BACKUP] initial fetch fallback failed: $error');
      print(stackTrace);
      return false;
    }
  }
}
