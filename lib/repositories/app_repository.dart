import 'package:drift/drift.dart';
import 'package:get/get.dart' as getx;
import 'package:khesht/local/dao/bank_dao.dart';
import 'package:khesht/local/dao/fetch_dao.dart';
import 'package:khesht/local/dao/log_dao.dart';
import 'package:khesht/local/dao/monthly_report_dao.dart';
import 'package:khesht/local/dao/summary_dao.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/bank_model.dart';
import 'package:khesht/models/dashboard_cache_entry.dart';
import 'package:khesht/models/log_model.dart';
import 'package:khesht/models/monthly_report_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/services/basic_api_service.dart';
import 'package:khesht/services/statement_bank_settings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/constants.dart';

import '../models/fetch_model.dart';

class AppRepository {
  static const _dashboardCacheTable = 'dashboard_analysis_cache';
  Future<void>? _dashboardCacheTableCreation;

  final FetchDao _fetchDao;
  final AppLogDao _logDao;
  final SummaryDao _summaryDao;
  final MonthlyReportDao _monthlyReportDao;
  final BankDao _bankDao;
  late final BasicApiService<Bank> _bankService;

  AppRepository(
    this._fetchDao,
    this._logDao,
    this._summaryDao,
    this._monthlyReportDao,
    this._bankDao,
  ) {
    _bankService = BasicApiService<Bank>('bank', Bank.fromJson);
  }

  Future<void> _ensureDashboardCacheTable() {
    return _dashboardCacheTableCreation ??= _fetchDao.db.customStatement('''
      CREATE TABLE IF NOT EXISTS $_dashboardCacheTable (
        cache_kind TEXT NOT NULL,
        cache_key TEXT NOT NULL,
        name TEXT NOT NULL,
        amount INTEGER NOT NULL DEFAULT 0,
        source_version INTEGER NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (cache_kind, cache_key)
      )
    ''');
  }

  Future<List<DashboardCacheEntry>?> readDashboardCache(
    String kind,
    int sourceVersion,
  ) async {
    await _ensureDashboardCacheTable();
    final rows = await _fetchDao.db
        .customSelect(
          '''
          SELECT cache_key, name, amount
          FROM $_dashboardCacheTable
          WHERE cache_kind = ? AND source_version = ?
          ORDER BY sort_order ASC
          ''',
          variables: [Variable<String>(kind), Variable<int>(sourceVersion)],
        )
        .get();
    if (rows.isEmpty) return null;
    return [
      for (final row in rows)
        if (row.read<String>('cache_key') != '__empty__')
          DashboardCacheEntry(
            key: row.read<String>('cache_key'),
            name: row.read<String>('name'),
            amount: row.read<int>('amount'),
          ),
    ];
  }

  Future<void> writeDashboardCache(
    String kind,
    int sourceVersion,
    List<DashboardCacheEntry> entries,
  ) async {
    await _ensureDashboardCacheTable();
    await _fetchDao.db.transaction(() async {
      await _fetchDao.db.customStatement(
        'DELETE FROM $_dashboardCacheTable WHERE cache_kind = ?',
        [kind],
      );
      final values = entries.isEmpty
          ? [const DashboardCacheEntry(key: '__empty__', name: '', amount: 0)]
          : entries;
      for (var index = 0; index < values.length; index++) {
        final entry = values[index];
        await _fetchDao.db.customStatement(
          '''
          INSERT INTO $_dashboardCacheTable
            (cache_kind, cache_key, name, amount, source_version, sort_order)
          VALUES (?, ?, ?, ?, ?, ?)
          ''',
          [kind, entry.key, entry.name, entry.amount, sourceVersion, index],
        );
      }
    });
  }

  // دریافت لیست fetchs
  Future<List<Fetch>> allFetchs() async {
    final allFetchs = await _fetchDao.getAllFetch();
    return allFetchs.toList().map((record) => Fetch.fromData(record)).toList();
  }

  // دریافت لیست Summaries
  Future<List<Summary>> allSummaries() async {
    final allSummaries = await _summaryDao.getAllSummary();
    return allSummaries
        .toList()
        .map((record) => Summary.fromData(record))
        .toList();
  }

  // دریافت لیست MonthlyReports
  Future<List<MonthlyReport>> allMonthlyReports() async {
    final allMonthlyReports = await _monthlyReportDao.getAllMonthlyReport();
    return allMonthlyReports
        .toList()
        .map((record) => MonthlyReport.fromData(record))
        .toList();
  }

  // دریافت لیست banks
  Future<List<Bank>> allBanks() async {
    final allBanks = await _bankDao.getAllBank();
    return allBanks.toList().map((record) => Bank.fromData(record)).toList();
  }

  Future<List<Bank>> getPendingBankRecords() async {
    final records = await _bankDao.getPendingRecords();
    return records.map(Bank.fromData).toList();
  }

  Stream<int> watchPendingBankCount() => _bankDao.watchPendingCount();

  /// Counts only; do not materialize every pending record on the UI isolate.
  /// Matches getPendingRecords (pending only, without deleted records).
  Future<Map<String, int>> pendingRecordCounts() async {
    final db = _fetchDao.db;
    final tables = <String, String>{
      TableNames.personName: db.person.actualTableName,
      TableNames.personRoleName: db.personRole.actualTableName,
      TableNames.invoiceName: db.invoice.actualTableName,
      TableNames.invoiceDetailName: db.invoiceDetail.actualTableName,
      TableNames.submitName: db.submit.actualTableName,
      TableNames.submitDetailName: db.submitDetail.actualTableName,
      TableNames.returnedName: db.returned.actualTableName,
      TableNames.messageName: db.message.actualTableName,
      TableNames.wareHouseName: db.wareHouse.actualTableName,
      TableNames.phoneName: db.phone.actualTableName,
      TableNames.addressName: db.address.actualTableName,
      TableNames.wareName: db.ware.actualTableName,
      TableNames.categoryName: db.category.actualTableName,
      TableNames.categoryColorName: db.categoryColor.actualTableName,
      TableNames.colorName: db.color.actualTableName,
      TableNames.factoryName: db.factory.actualTableName,
      TableNames.payName: db.pay.actualTableName,
      TableNames.chequeName: db.cheque.actualTableName,
      TableNames.bankName: db.bank.actualTableName,
    };
    final rows = await db.customSelect(
      tables.entries.map((entry) =>
        'SELECT ? AS name, COUNT(*) AS total FROM "${entry.value}" WHERE sync_status = ?'
      ).join(' UNION ALL '),
      variables: [
        for (final name in tables.keys) ...[
          Variable.withString(name),
          Variable.withString(SyncStatus.pending),
        ],
      ],
    ).get();
    return {for (final row in rows) row.read<String>('name'): row.read<int>('total')};
  }

  Future<List<String>> getDeletedBankRecords() async {
    final records = await _bankDao.getDeletedRecords();
    return records.map((record) => record.uuid).toList();
  }

  Future<List<Bank>> fetchBankObjects(DateTime? latestUpdatedAt) async {
    final remoteBanks = await _bankService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );
    return insertBank(remoteBanks);
  }

  Future<void> syncBankChanges(List<Bank> pendingRecords) async {
    final synced = await _bankService.syncWithServer(
      pendingRecords,
      (bank) => bank.toJson(),
    );
    for (final record in synced) {
      await _bankDao.updateSyncStatus(
        record.uuid ?? '',
        SyncStatus.synced,
        record.updatedAt ?? DateTime.now(),
      );
    }
  }

  Future<void> syncBankDeleted(List<String> deletedRecords) async {
    final deleted = await _bankService.syncDeletedWithServer(deletedRecords);
    for (final uuid in deleted) {
      await _bankDao.deleteBank(uuid);
    }
  }

  // دریافت بزرگترین مقدار fetched_at از دیتابیس محلی
  Future<DateTime?> getLatestFetchedAt() async {
    return await _fetchDao.getLatestFetch();
  }

  Future<String?> readDownloadCheckpoint() async {
    final db = _fetchDao.db;
    await db.customStatement('''
      CREATE TABLE IF NOT EXISTS server_download_checkpoint (
        id INTEGER PRIMARY KEY,
        state TEXT NOT NULL
      )
    ''');
    final row = await db.customSelect(
      'SELECT state FROM server_download_checkpoint WHERE id = 1',
    ).getSingleOrNull();
    return row?.read<String>('state');
  }

  /// A local data reset must also reset the incremental-download cursor.
  /// Otherwise the next sync asks only for changes after the old snapshot and
  /// cannot restore rows that were deleted locally.
  Future<void> resetDownloadState() async {
    final db = _fetchDao.db;
    await db.transaction(() async {
      await db.delete(db.fetch).go();
      await db.customStatement(
        'DROP TABLE IF EXISTS server_download_checkpoint',
      );
    });
  }

  /// Re-fetches server rows once when an older app stored the server's
  /// legacy zero dates as Unix epoch (which displays as 1348 in Jalali).
  /// This only resets the download cursor; it never deletes application data.
  Future<bool> repairLegacyEpochDates() async {
    final db = _fetchDao.db;
    await db.customStatement('''
      CREATE TABLE IF NOT EXISTS server_date_repair (
        id INTEGER PRIMARY KEY,
        completed INTEGER NOT NULL DEFAULT 0
      )
    ''');
    final marker = await db.customSelect(
      'SELECT completed FROM server_date_repair WHERE id = 1',
    ).getSingleOrNull();
    if (marker?.read<int>('completed') == 1) return false;

    final invalid = await db.customSelect('''
      SELECT CASE WHEN
        EXISTS (SELECT 1 FROM invoice WHERE date <= 0) OR
        EXISTS (SELECT 1 FROM invoice_detail WHERE created_at <= 0 OR updated_at <= 0) OR
        EXISTS (SELECT 1 FROM submit WHERE date <= 0) OR
        EXISTS (SELECT 1 FROM submit_detail WHERE created_at <= 0 OR updated_at <= 0) OR
        EXISTS (SELECT 1 FROM returned WHERE date <= 0) OR
        EXISTS (SELECT 1 FROM cheque WHERE date <= 0) OR
        EXISTS (SELECT 1 FROM pay WHERE date <= 0)
      THEN 1 ELSE 0 END AS has_invalid
    ''').getSingle();
    final hasInvalid = invalid.read<int>('has_invalid') == 1;

    if (hasInvalid) await resetDownloadState();
    await db.customStatement(
      'INSERT OR REPLACE INTO server_date_repair (id, completed) VALUES (1, 1)',
    );
    return hasInvalid;
  }

  Future<void> saveDownloadCheckpoint(
    String state,
    Future<void> Function() savePage,
  ) async {
    final db = _fetchDao.db;
    await db.transaction(() async {
      await savePage();
      await db.customStatement(
        'INSERT OR REPLACE INTO server_download_checkpoint (id, state) VALUES (1, ?)',
        [state],
      );
    });
  }

  // ثبت گزارش fetch در دیتابیس
  Future<List<Fetch>> insertFetchs(List<dynamic> fetchList) async {
    List<FetchCompanion> insertFetch = [];

    for (var fetch in fetchList) {
      insertFetch.add(Fetch.toCompanion(fetch));
    }
    if (insertFetch.isNotEmpty) {
      await _fetchDao.insertFetchs(insertFetch);
    }

    return insertFetch.map((p) => Fetch.fromCompanion(p)).toList();
  }

  // ثبت summary در دیتابیس
  Future<List<Summary>> insertSummary(List<Summary> summaryList) async {
    List<SummaryCompanion> insertSummaries = [];

    for (var summary in summaryList) {
      await _summaryDao.deleteSummary(summary.personUuid);
      insertSummaries.add(Summary.toCompanion(summary));
    }
    if (insertSummaries.isNotEmpty) {
      await _summaryDao.insertSummaries(insertSummaries);
    }

    return insertSummaries.map((p) => Summary.fromCompanion(p)).toList();
  }

  // ثبت MonthlyReport در دیتابیس
  Future<List<MonthlyReport>> insertMonthlyReport(
    List<MonthlyReport> monthlyReportsList,
  ) async {
    List<MonthlyReportCompanion> insertMonthlyReports = [];

    for (var monthlyReport in monthlyReportsList) {
      insertMonthlyReports.add(MonthlyReport.toCompanion(monthlyReport));
    }
    if (insertMonthlyReports.isNotEmpty) {
      await _monthlyReportDao.insertMonthlyReports(insertMonthlyReports);
    }

    return insertMonthlyReports
        .map((p) => MonthlyReport.fromCompanion(p))
        .toList();
  }

  // ثبت Bank در دیتابیس
  Future<List<Bank>> insertBank(List<Bank> banksList) async {
    final pending = await _bankDao.getPendingRecords();
    final pendingStatementBank = pending.any(
      (bank) => bank.uuid == AppConstants.statementBankUuid,
    );
    final banksToInsert = pendingStatementBank
        ? banksList
              .where((bank) => bank.uuid != AppConstants.statementBankUuid)
              .toList()
        : banksList;
    List<BankCompanion> insertBanks = [];

    for (var bank in banksToInsert) {
      insertBanks.add(Bank.toCompanion(bank));
    }
    if (insertBanks.isNotEmpty) {
      await _bankDao.insertBanks(insertBanks);
    }

    for (final bank in banksToInsert) {
      await StatementBankSettings.applyServerBank(bank);
    }

    return insertBanks.map((p) => Bank.fromCompanion(p)).toList();
  }

  //حذف Bank
  deleteBank(Bank element) async {
    await _bankDao.markBankDeleted(element.uuid ?? '', DateTime.now());
  }

  // ثبت log در دیتابیس
  Future<void> insertLogs(List<dynamic> logList) async {
    List<AppLogCompanion> insertLog = [];

    for (var log in logList) {
      insertLog.add(AppLog.toCompanion(log));
    }
    if (insertLog.isNotEmpty) {
      await _logDao.insertAppLogs(insertLog);
    }
  }
}
