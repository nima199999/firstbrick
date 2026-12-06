import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/fetch_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/log_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/models/bank_model.dart';
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/utils/constants.dart';

class SyncDownloadException implements Exception {
  final String message;
  final Object cause;

  const SyncDownloadException(this.message, this.cause);

  @override
  String toString() => message;
}

class _DownloadCheckpoint {
  final String? since;
  String? snapshot;
  int tableIndex;
  String? cursor;
  int processed;

  _DownloadCheckpoint({
    this.since,
    this.snapshot,
    this.tableIndex = 0,
    this.cursor,
    this.processed = 0,
  });

  factory _DownloadCheckpoint.decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    return _DownloadCheckpoint(
      since: json['since'] as String?,
      snapshot: json['snapshot'] as String?,
      tableIndex: json['tableIndex'] as int,
      cursor: json['cursor'] as String?,
      processed: json['processed'] as int,
    );
  }

  String encode() => jsonEncode({
    'since': since,
    'snapshot': snapshot,
    'tableIndex': tableIndex,
    'cursor': cursor,
    'processed': processed,
  });
}

class SyncTableException implements Exception {
  final String tableName;
  final List<dynamic> pendingRecords;
  final Object cause;

  const SyncTableException({
    required this.tableName,
    required this.pendingRecords,
    required this.cause,
  });

  @override
  String toString() => 'Failed to sync $tableName: $cause';
}

class SyncService {
  static const _maxBatchAttempts = 5;

  static Duration _retryDelay(int attempt) {
    const delays = [
      Duration(seconds: 3),
      Duration(seconds: 8),
      Duration(seconds: 20),
      Duration(seconds: 45),
    ];
    return delays[attempt.clamp(0, delays.length - 1)];
  }

  static Future<void> fetchAll(
    DateTime? lastFetched,
    Map<String, Future<List<dynamic>> Function(List<dynamic>)>
    insertFunctions, {
    AppRepository? checkpointStore,
    void Function(int records, int completedTables, int totalTables)?
    onProgress,
    void Function(int seconds)? onRateLimit,
    Dio? client,
  }) async {
    final dio =
        client ??
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 20),
            // A large table can legitimately take longer than one minute to
            // arrive on a slow connection. The cursor keeps the download
            // resumable, so allow the current page enough time to finish.
            receiveTimeout: const Duration(minutes: 5),
            headers: const {'Accept': 'application/json'},
          ),
        );
    final tables = _receiveOrder.where(insertFunctions.containsKey).toList();
    if (tables.isEmpty) return;

    try {
      final saved = await checkpointStore?.readDownloadCheckpoint();
      final previous = saved == null ? null : _DownloadCheckpoint.decode(saved);
      final state = previous != null && previous.tableIndex < tables.length
          ? previous
          : _DownloadCheckpoint(
              since: previous?.snapshot ?? _formatBoundary(lastFetched),
            );

      onProgress?.call(state.processed, state.tableIndex, tables.length);
      while (state.tableIndex < tables.length) {
        final table = tables[state.tableIndex];
        final page = await _requestPage(dio, table, state, onRateLimit);
        final records = (page['records'] as List).cast<Map<String, dynamic>>();
        final next = page['next_cursor'] as String?;

        state.snapshot = page['snapshot'] as String;
        state.processed += records.length;
        state.cursor = next;
        if (next == null) state.tableIndex++;

        Future<void> savePage() async {
          if (records.isNotEmpty) {
            try {
              final models = records.map(_receiveModels[table]!).toList();
              final inserted = await insertFunctions[table]!(models);
              if (inserted.isEmpty) throw StateError('No records were saved');
            } catch (error) {
              throw SyncDownloadException(
                'ثبت داده‌های بخش $table انجام نشد.',
                error,
              );
            }
          }
          if (state.tableIndex == tables.length && checkpointStore != null) {
            await checkpointStore.insertFetchs([
              Fetch(
                table: TableNames.fetchTable,
                count: state.processed,
                fetchedAt: DateTime.parse(state.snapshot!),
              ),
            ]);
          }
        }

        if (checkpointStore == null) {
          await savePage();
        } else {
          // Cursor and rows must commit together so a failed page can be retried.
          await checkpointStore.saveDownloadCheckpoint(
            state.encode(),
            savePage,
          );
        }
        onProgress?.call(state.processed, state.tableIndex, tables.length);
      }
    } finally {
      if (client == null) dio.close(force: true);
    }
  }

  static String? _formatBoundary(DateTime? date) {
    if (date == null) return null;
    return '${date.toUtc().toIso8601String().split('.').first}+00:00';
  }

  static Future<Map<dynamic, dynamic>> _requestPage(
    Dio dio,
    String table,
    _DownloadCheckpoint state,
    void Function(int seconds)? onRateLimit,
  ) async {
    for (var attempt = 1; ; attempt++) {
      try {
        final response = await dio.get<dynamic>(
          '${AppConstants.baseUrl}/sync/person-page',
          queryParameters: {
            'table': table,
            if (state.since != null) 'since': state.since,
            if (state.snapshot != null) 'snapshot': state.snapshot,
            if (state.cursor != null) 'cursor': state.cursor,
          },
        );
        final body = response.data;
        final page = body is Map ? body['data'] : null;
        if (page is! Map ||
            page['table'] != table ||
            page['snapshot'] is! String ||
            DateTime.tryParse(page['snapshot'] as String) == null ||
            (state.snapshot != null && page['snapshot'] != state.snapshot) ||
            page['records'] is! List ||
            !page.containsKey('next_cursor')) {
          throw const FormatException('Invalid sync page');
        }
        final next = page['next_cursor'];
        if (next != null &&
            (next is! String ||
                next.isEmpty ||
                next == state.cursor ||
                (page['records'] as List).isEmpty)) {
          throw const FormatException('Invalid sync cursor');
        }
        if (!(page['records'] as List).every(
          (record) => record is Map<String, dynamic>,
        )) {
          throw const FormatException('Invalid sync records');
        }
        return page;
      } catch (error) {
        final response = error is DioException ? error.response : null;
        final status = response?.statusCode;
        if (state.since != null && state.cursor == null) {
          try {
            // Some deployed API builds accept a full page but reject the
            // optional incremental `since` parameter. Retry once without it
            // so download can still complete from the same server.
            final fullResponse = await dio.get<dynamic>(
              '${AppConstants.baseUrl}/sync/person-page',
              queryParameters: {
                'table': table,
              },
            );
            final body = fullResponse.data;
            final page = body is Map ? body['data'] : null;
            if (page is Map &&
                page['table'] == table &&
                page['snapshot'] is String &&
                DateTime.tryParse(page['snapshot'] as String) != null &&
                page['records'] is List &&
                page.containsKey('next_cursor') &&
                (page['records'] as List).every(
                  (record) => record is Map<String, dynamic>,
                )) {
              return page;
            }
          } catch (_) {
            // Keep the original error handling and retry policy below.
          }
        }
        if (status == 404 || status == 405) {
          try {
            // Some deployed servers expose the first paged response but fail
            // on the cursor request. Fall back to the existing table endpoint
            // so one broken page does not leave every local change pending.
            return await _requestLegacyPage(dio, table, state);
          } catch (fallbackError) {
            throw SyncDownloadException(
              'دریافت بخش $table از سرور انجام نشد.',
              fallbackError,
            );
          }
        }
        // A rate-limited page must not be abandoned after the generic retry
        // limit. Wait for the server's requested interval and retry the same
        // cursor until that page is received successfully.
        if (status == 429) {
          final retryAfter = int.tryParse(
            response?.headers.value('retry-after') ?? '',
          );
          final seconds = (retryAfter ?? 60).clamp(1, 3600);
          onRateLimit?.call(seconds);
          await Future<void>.delayed(Duration(seconds: seconds));
          continue;
        }
        if (attempt >= 3 ||
            (status != null && status >= 400 && status < 500)) {
          throw SyncDownloadException(
            'دریافت بخش $table از سرور انجام نشد.',
            error,
          );
        }
        await Future<void>.delayed(Duration(seconds: attempt));
      }
    }
  }

  static Future<Map<dynamic, dynamic>> _requestLegacyPage(
    Dio dio,
    String table,
    _DownloadCheckpoint state,
  ) async {
    final endpoint = _legacyEndpoint(table);
    final response = await dio.get<dynamic>(
      '${AppConstants.baseUrl}/$endpoint',
    );
    final body = response.data;
    dynamic payload = body is Map && body.containsKey('data')
        ? body['data']
        : body;
    if (payload is Map) {
      for (final key in const ['items', 'records', 'list', 'results']) {
        final nested = payload[key];
        if (nested is List) {
          payload = nested;
          break;
        }
      }
    }
    if (payload is! List ||
        !payload.every((record) => record is Map<String, dynamic>)) {
      throw FormatException('Invalid legacy response for $endpoint');
    }

    return <String, dynamic>{
      'table': table,
      'snapshot': state.snapshot ?? DateTime.now().toUtc().toIso8601String(),
      'records': payload,
      'next_cursor': null,
    };
  }

  static String _legacyEndpoint(String table) {
    return table
        .replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (match) => '${match.group(1)}_${match.group(2)}',
        )
        .toLowerCase();
  }

  // Save referenced tables before their dependent records.
  static const _receiveOrder = [
    TableNames.personTable,
    TableNames.personRoleTable,
    TableNames.addressTable,
    TableNames.phoneTable,
    TableNames.factoryTable,
    TableNames.colorTable,
    TableNames.categoryTable,
    TableNames.categoryColorTable,
    TableNames.wareTable,
    TableNames.wareHouseTable,
    TableNames.bankTable,
    TableNames.invoiceTable,
    TableNames.invoiceDetailTable,
    TableNames.submitTable,
    TableNames.submitDetailTable,
    TableNames.returnedTable,
    TableNames.chequeTable,
    TableNames.payTable,
    TableNames.messageTable,
  ];

  static final _receiveModels = <String, Object Function(Map<String, dynamic>)>{
    TableNames.personTable: Person.fromJson,
    TableNames.personRoleTable: PersonRole.fromJson,
    TableNames.addressTable: Address.fromJson,
    TableNames.phoneTable: Phone.fromJson,
    TableNames.factoryTable: Factory.fromJson,
    TableNames.colorTable: Color.fromJson,
    TableNames.categoryTable: Category.fromJson,
    TableNames.categoryColorTable: CategoryColor.fromJson,
    TableNames.wareTable: Ware.fromJson,
    TableNames.wareHouseTable: WareHouse.fromJson,
    TableNames.bankTable: Bank.fromJson,
    TableNames.invoiceTable: Invoice.fromJson,
    TableNames.invoiceDetailTable: InvoiceDetail.fromJson,
    TableNames.submitTable: Submit.fromJson,
    TableNames.submitDetailTable: SubmitDetail.fromJson,
    TableNames.returnedTable: Returned.fromJson,
    TableNames.chequeTable: Cheque.fromJson,
    TableNames.payTable: Pay.fromJson,
    TableNames.messageTable: Message.fromJson,
  };

  static Future<void> syncTable<T>({
    required String tableName,
    required Future<List<T>> Function() getPendingRecords,
    required Future<void> Function(List<T>) sendToServer,
    required void Function(String, double) updateProgress,
    int? maxBatches,
    Future<List<String>> Function()? getDeletedRecords,
    Future<void> Function(List<String>)? deleteFromServer,
    Future<void> Function(List<AppLog>)? saveLog,
  }) async {
    try {
      final pendingRecords = await getPendingRecords();
      final total = pendingRecords.length;
      final batchSize = total == 0 ? 1 : total;
      var batchesSent = 0;

      for (int i = 0; i < total; i += batchSize) {
        final batch = pendingRecords.sublist(
          i,
          i + batchSize > total ? total : i + batchSize,
        );
        final expectedRemaining = total - i - batch.length;
        Object? lastError;
        var sent = false;

        // Some repositories intentionally convert network failures to an
        // empty response. Checking the pending rows after every attempt keeps
        // those failures retryable instead of losing the queue state.
        for (var attempt = 0; attempt < _maxBatchAttempts; attempt++) {
          try {
            await sendToServer(batch);
            final remaining = await getPendingRecords();
            if (remaining.length <= expectedRemaining) {
              sent = true;
              break;
            }
            lastError = StateError(
              'رکوردهای این بسته هنوز در حالت انتظار هستند.',
            );
          } catch (error) {
            lastError = error;
          }

          if (attempt + 1 < _maxBatchAttempts) {
            await Future<void>.delayed(_retryDelay(attempt));
          }
        }

        if (!sent) {
          List<dynamic> remaining = const [];
          try {
            remaining = await getPendingRecords();
          } catch (_) {}
          throw SyncTableException(
            tableName: tableName,
            pendingRecords: remaining.isEmpty ? batch : remaining,
            cause: lastError ?? StateError('ارسال بسته ناموفق بود.'),
          );
        }

        updateProgress(tableName, ((i + batch.length) / total));
        batchesSent++;
        if (maxBatches != null && batchesSent >= maxBatches) return;
      }

      if (getDeletedRecords != null && deleteFromServer != null) {
        final deletedRecords = await getDeletedRecords();
        if (deletedRecords.isNotEmpty) {
          await deleteFromServer(deletedRecords);
        }
      }
    } catch (error) {
      if (error is SyncTableException) rethrow;

      List<dynamic> pendingRecords = const [];
      try {
        pendingRecords = await getPendingRecords();
      } catch (_) {}
      throw SyncTableException(
        tableName: tableName,
        pendingRecords: pendingRecords,
        cause: error,
      );
    }
  }
}
