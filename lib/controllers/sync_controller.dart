import 'dart:async';
import 'dart:convert';

import 'package:khesht/utils/coalescing_work_queue.dart';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import 'package:khesht/utils/platform_io.dart';

import 'package:get/get.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/pendingCount.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/models/bank_model.dart';
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/repositories/ware_repository.dart';
import 'package:khesht/services/sync_service.dart';
import 'package:khesht/services/backup_service.dart';
import 'package:khesht/ui/dialogs/backup_dialog.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/invoice_purchase_cost.dart';
import 'package:khesht/utils/syncing_progress_status.dart';
import 'package:uuid/uuid.dart';
import 'package:path/path.dart' as p;
import 'package:khesht/utils/platform_io.dart';

import '../models/person_model.dart';
import '../repositories/person_repository.dart';

class SyncIssue {
  final String title;
  final String detail;

  const SyncIssue({required this.title, this.detail = ''});
}

class SyncController extends GetxController {
  static const _legacySubmitRepairMarker =
      'legacy_submit_delivery_repair_v2.done';
  static const _invoice3264RepairMarker =
      'invoice_3264_powder_delivery_repair_v1.done';
  static const _invoice3264DuplicateLineMarker =
      'invoice_3264_powder_duplicate_line_repair_v1.done';
  static const _legacySubmitRepairExcludedCustomers = <String>[
    'مسجد بقیه الله شوش',
    'آقای رادفر',
    'جناب ملکی',
    'آقای کردی بلوار ابوذر',
    'آقای بخشی',
  ];
  final AppRepository _appRepository;
  final PersonRepository _personRepository;
  final InvoiceRepository _invoiceRepository;
  final SubmitRepository _submitRepository;
  final PhoneRepository _phoneRepository;
  final WareRepository _wareRepository;
  final PayRepository _payRepository;
  RxString syncing = "".obs;
  RxString syncingDetail = "".obs;
  final RxInt loadedRecordCount = 0.obs;
  final RxInt loadedRecordTotal = 0.obs;
  RxString phoneSyncSummary = "".obs;
  RxList<Person> syncingPeople = <Person>[].obs;
  RxList<SyncIssue> syncingIssues = <SyncIssue>[].obs;
  RxBool firstFetch = false.obs;
  final RxInt customerDiscountVersion = 0.obs;
  double? updatePeopleSummaryPercent;
  Map<String, int>? _customerDiscounts;
  Future<void>? _syncInFlight;
  Future<void>? _pendingIssuesInFlight;
  Future<void>? _pendingCountsInFlight;
  final _changeSubscriptions = <StreamSubscription<dynamic>>[];
  late final _summaryQueue = CoalescingWorkQueue<List<Returned>>(
    (uuid, returns) => _calculateSummary(uuid, preloadedReturns: returns),
  );
  Timer? _backgroundRetryTimer;
  Timer? _syncWaitCountdownTimer;
  Timer? _pendingRefreshTimer;
  Timer? _initialFetchFallbackTimer;
  final RxInt syncWaitSeconds = 0.obs;
  int _backgroundRetryAttempt = 0;
  bool _summariesReconciledThisSession = false;
  bool _waitingForInitialFetch = false;
  bool _initialFetchFallbackInProgress = false;
  bool _initialFetchFallbackPromptShown = false;

  Future<Map<String, int>> _loadCustomerDiscounts() async {
    if (_customerDiscounts != null) return _customerDiscounts!;
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'customer_discounts.json'));
    if (await file.exists()) {
      try {
        final decoded = jsonDecode(await file.readAsString()) as Map;
        _customerDiscounts = decoded.map(
          (key, value) => MapEntry(key.toString(), (value as num).toInt()),
        );
      } catch (_) {
        _customerDiscounts = {};
      }
    } else {
      _customerDiscounts = {};
    }
    return _customerDiscounts!;
  }

  Future<int> customerDiscountFor(String personUuid) async =>
      (await _loadCustomerDiscounts())[personUuid] ?? 0;

  Future<void> setCustomerDiscount(String personUuid, int amount) async {
    final discounts = await _loadCustomerDiscounts();
    if (amount <= 0) {
      discounts.remove(personUuid);
    } else {
      discounts[personUuid] = amount;
    }
    final directory = await getApplicationDocumentsDirectory();
    await File(p.join(directory.path, 'customer_discounts.json'))
        .writeAsString(jsonEncode(discounts));
    await calculateSummary(personUuid);
    customerDiscountVersion.value++;
  }

  Future<bool> _legacySubmitRepairWasApplied() async {
    final directory = await getApplicationDocumentsDirectory();
    return File(p.join(directory.path, _legacySubmitRepairMarker)).exists();
  }

  Future<void> _markLegacySubmitRepairApplied() async {
    final directory = await getApplicationDocumentsDirectory();
    await File(p.join(directory.path, _legacySubmitRepairMarker))
        .writeAsString('done');
  }

  Future<void> _repairInvoice3264PowderDelivery() async {
    final directory = await getApplicationDocumentsDirectory();
    final marker = File(p.join(directory.path, _invoice3264RepairMarker));
    if (await marker.exists()) return;

    final invoices = await _invoiceRepository.allCompleteInvoices();
    final invoice = invoices.firstWhereOrNull((item) => item.id == 3264);
    if (invoice?.uuid == null) return;
    final powderWareUuid = '12a16856-cd25-11f1-9200-000c29914d50';
    final powderLines = invoice!.details
        .where((detail) => detail.wareUuid == powderWareUuid)
        .toList();
    if (powderLines.isEmpty) return;

    final submits = await _submitRepository.invoiceSubmits(invoice.uuid!);
    final submit = submits.firstWhereOrNull(
      (item) => item.syncStatus != SyncStatus.deleted,
    );
    if (submit?.uuid == null) return;
    final activeDetails = submit!.details
        .where(
          (detail) =>
              detail.wareUuid == powderWareUuid &&
              detail.syncStatus != SyncStatus.deleted &&
              detail.syncStatus != SyncStatus.deletedSynced,
        )
        .toList();
    final currentQty = activeDetails.fold<double>(
      0,
      (total, detail) => total + detail.qty,
    );
    if (currentQty >= 20) {
      await marker.writeAsString('done');
      return;
    }

    // The old rows are ambiguous (some use invoice_detail_uuid=0 and some
    // are null). Replace all active rows in this load with explicit line
    // links, then add the missing quantity so the server receives one
    // unambiguous 20-bag delivery.
    final allActive = submit.details
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.syncStatus != SyncStatus.deletedSynced,
        )
        .toList();
    final lineByWareAndColor = <String, List<InvoiceDetail>>{};
    for (final line in invoice.details) {
      final key = '${line.wareUuid}|${line.colorUuid ?? ''}';
      lineByWareAndColor.putIfAbsent(key, () => []).add(line);
    }
    final now = DateTime.now();
    final deleted = allActive
        .map(
          (detail) => detail.copyWith(
            syncStatus: SyncStatus.deleted,
            updatedAt: now,
          ),
        )
        .toList();
    await _submitRepository.insertSubmitDetails(deleted);

    final replacements = <SubmitDetail>[];
    final powderSmallLine = powderLines.firstWhereOrNull(
      (line) => line.qty == 8,
    );
    for (final detail in allActive) {
      final key = '${detail.wareUuid}|${detail.colorUuid ?? ''}';
      final candidates = lineByWareAndColor[key] ?? const <InvoiceDetail>[];
      final line = detail.wareUuid == powderWareUuid &&
              powderSmallLine != null &&
              detail.qty == 8
          ? powderSmallLine
          : candidates.length == 1
          ? candidates.first
          : candidates.firstOrNull;
      if (line == null) continue;
      replacements.add(
        detail.copyWith(
          uuid: const Uuid().v4(),
          invoiceDetailUuid: line.uuid,
          submitUuid: submit.uuid,
          syncStatus: SyncStatus.pending,
          updatedAt: now,
          createdAt: detail.createdAt ?? now,
        ),
      );
    }
    final missing = 20 - currentQty;
    if (missing > 0) {
      final source = activeDetails.first;
      final largeLine = powderLines.firstWhereOrNull(
            (line) => line.uuid != powderSmallLine?.uuid,
          ) ??
          powderLines.first;
      replacements.add(
        source.copyWith(
          uuid: const Uuid().v4(),
          invoiceDetailUuid: largeLine.uuid,
          submitUuid: submit.uuid,
          qty: missing,
          weight: missing * (source.ware?.unitWeight ?? 20),
          syncStatus: SyncStatus.pending,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await _submitRepository.insertSubmitDetails(replacements);
    await marker.writeAsString('done');
  }

  /// Removes the duplicate invoice line that was making invoice 3264 display
  /// 28 bags (20 + an old duplicate 8-bag line). The delivery rows are kept
  /// at 4 + 8 + 8; only the duplicate sale line is marked for server sync.
  Future<void> _repairInvoice3264DuplicatePowderLine() async {
    final directory = await getApplicationDocumentsDirectory();
    final marker = File(p.join(directory.path, _invoice3264DuplicateLineMarker));
    if (await marker.exists()) return;

    final invoices = await _invoiceRepository.allCompleteInvoices();
    final invoice = invoices.firstWhereOrNull((item) => item.id == 3264);
    if (invoice?.uuid == null) return;

    const powderWareUuid = '12a16856-cd25-11f1-9200-000c29914d50';
    const powderColorUuid = 'c7d959ef-cd24-11f1-9200-000c29914d50';
    final rawDetails = await _invoiceRepository.allInvoiceDetails();
    final details = rawDetails
        .where(
          (detail) =>
              detail.invoiceUuid == invoice!.uuid &&
              detail.wareUuid == powderWareUuid &&
              detail.colorUuid == powderColorUuid &&
              detail.syncStatus != SyncStatus.deleted &&
              detail.syncStatus != SyncStatus.deletedSynced,
        )
        .toList();
    if (details.isEmpty) return;

    var remaining = 20.0;
    final changed = <InvoiceDetail>[];
    for (final detail in [...details]..sort((a, b) => b.qty.compareTo(a.qty))) {
      final copy = detail.copyWith(null);
      if (remaining <= 0) {
        copy.syncStatus = SyncStatus.deleted;
      } else if (copy.qty <= remaining) {
        remaining -= copy.qty;
        continue;
      } else {
        copy.qty = remaining;
        copy.syncStatus = SyncStatus.pending;
        remaining = 0;
      }
      copy.updatedAt = DateTime.now();
      changed.add(copy);
    }

    if (changed.isNotEmpty) {
      await _invoiceRepository.insertInvoiceDetails(changed);
    }
    await marker.writeAsString('done');
  }

  /// The normal incremental cursor cannot bring back an old invoice that was
  /// removed from this device before the cursor was saved. The two invoices
  /// below are explicitly part of the supplier-source repair, so recover the
  /// historical rows once when either invoice is missing locally.
  Future<void> _recoverHajiSupplierRepairInvoices() async {
    print('[SUPPLIER_SOURCE_REPAIR] recovering missing invoices 3746/3711');
    await SyncService.fetchAll(null, {
      TableNames.personTable: _personRepository.insertPersons,
      TableNames.factoryTable: _wareRepository.insertFactories,
      TableNames.categoryTable: _wareRepository.insertCategories,
      TableNames.colorTable: _wareRepository.insertColors,
      TableNames.wareTable: _wareRepository.insertWares,
      TableNames.wareHouseTable: _submitRepository.insertWareHouses,
      TableNames.invoiceTable: _invoiceRepository.insertInvoices,
      TableNames.invoiceDetailTable:
          _invoiceRepository.insertFetchedInvoiceDetails,
      TableNames.submitTable: _submitRepository.insertFetchedSubmits,
      TableNames.submitDetailTable:
          _submitRepository.insertFetchedSubmitDetails,
    });
  }

  /// Manual fallback for the two Haji Hosseini invoices. This is exposed for
  /// the supplier profile so the user can retry the source assignment after a
  /// historical invoice was absent from the incremental local cache.
  Future<int> manualRepairHajiMohammadiNovinSource() async {
    final localInvoices = await _invoiceRepository.allInvoices();
    const numbers = {3746, 3711};
    if (numbers.any(
      (number) => !localInvoices.any((invoice) => invoice.id == number),
    )) {
      await _recoverHajiSupplierRepairInvoices();
    }

    final suppliers = await _personRepository.getAllPeopleByRole(
      PersonRole.supplier,
      includeLatestAddresses: false,
    );
    final supplier = suppliers.firstWhereOrNull(
      (person) =>
          person.name.contains('محمدی') &&
          (person.name.contains('نوین') || person.name.contains('نوين')),
    );
    if (supplier?.uuid == null) return 0;

    final clearedWarehouseLinks = await _submitRepository
        .clearWarehouseSupplierLinks();
    final reassigned = await _submitRepository
        .assignInvoiceBrickDetailsToSupplier(numbers.toList(), supplier!.uuid!);
    final inferred = await _submitRepository
        .linkUnassignedSupplierDetailsFromSameLoad();
    await updateAllPeopleSummary();
    print(
      '[SUPPLIER_SOURCE_REPAIR_MANUAL] warehouseLinksCleared='
      '$clearedWarehouseLinks hajiBrickDetailsReassigned=$reassigned '
      'inferredSupplierDetails=$inferred supplier=${supplier.name}',
    );
    return clearedWarehouseLinks + reassigned + inferred;
  }

  int customerInvoiceCostForInvoices(List<Invoice> invoices) {
    var totalCost = 0;

    for (final invoice in invoices.where((item) => item.voidInvoice)) {
      for (final detail in invoice.details) {
        totalCost += InvoicePurchaseCost.forDetail(
          detail,
          invoice.submits,
          invoiceDetails: invoice.details,
        );
      }
    }
    return totalCost;
  }

  SyncController(
    this._appRepository,
    this._personRepository,
    this._invoiceRepository,
    this._submitRepository,
    this._phoneRepository,
    this._wareRepository,
    this._payRepository,
  );

  RxList<PendingCount> pendingCounts = RxList();

  bool get hasPending => pendingCounts.isNotEmpty;

  int allPendingCount() {
    int r = 0;
    for (var element in pendingCounts) {
      r += element.currentCount > 0 ? element.currentCount : element.total;
    }
    return r;
  }

  @override
  void onInit() {
    super.onInit();
    _startWatchingForChanges(); // شروع گوش دادن به تغییرات
    unawaited(
      _repairInvoice3264PowderDelivery()
          .then((_) => _repairInvoice3264DuplicatePowderLine())
          .then(
            (_) => startSyncing(force: true, showError: false, manual: false),
          )
          .catchError((Object error, StackTrace stack) {
            debugPrint('Invoice 3264 repair failed: $error');
          }),
    );
    unawaited(refreshPendingCounts());
    _pendingRefreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (pendingCounts.isNotEmpty || syncing.value.isNotEmpty) {
        unawaited(refreshPendingCounts());
      }
    });
  }

  @override
  void onClose() {
    for (final subscription in _changeSubscriptions) {
      unawaited(subscription.cancel());
    }
    _changeSubscriptions.clear();
    _summaryQueue.close();
    _backgroundRetryTimer?.cancel();
    _backgroundRetryTimer = null;
    _syncWaitCountdownTimer?.cancel();
    _syncWaitCountdownTimer = null;
    _pendingRefreshTimer?.cancel();
    _pendingRefreshTimer = null;
    _initialFetchFallbackTimer?.cancel();
    _initialFetchFallbackTimer = null;
    _waitingForInitialFetch = false;
    syncWaitSeconds.value = 0;
    super.onClose();
  }

  void _scheduleInitialFetchFallback() {
    if (_initialFetchFallbackTimer != null ||
        _initialFetchFallbackInProgress ||
        _initialFetchFallbackPromptShown) {
      return;
    }

    _waitingForInitialFetch = true;
    _initialFetchFallbackTimer = Timer(const Duration(minutes: 1), () {
      _initialFetchFallbackTimer = null;
      if (!_waitingForInitialFetch || _initialFetchFallbackInProgress) return;
      _initialFetchFallbackPromptShown = true;
      _initialFetchFallbackInProgress = true;
      unawaited(
        _askToRestoreLatestBackup().whenComplete(() {
          _initialFetchFallbackInProgress = false;
        }),
      );
    });
  }

  void _cancelInitialFetchFallback() {
    _waitingForInitialFetch = false;
    _initialFetchFallbackTimer?.cancel();
    _initialFetchFallbackTimer = null;
  }

  Future<void> _askToRestoreLatestBackup() async {
    if (!Get.isRegistered<BackupService>()) return;

    final useBackup = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('بازیابی اطلاعات'),
        content: const Text(
          'دریافت اطلاعات از سرور هنوز شروع نشده است. آیا می‌خواهید از بک‌آپ داخلی استفاده شود؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('خیر'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('بله'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    final fetchStillHasNotStarted = _waitingForInitialFetch;
    _cancelInitialFetchFallback();
    if (useBackup != true || !fetchStillHasNotStarted) return;

    final restored = await Get.find<BackupService>()
        .restoreLatestBackupAfterInitialFetchTimeout();
    if (!restored) {
      await Get.dialog<void>(const BackupDialog(selectFromStorage: true));
    }
  }

  void _setSyncWaitCountdown(Duration remaining) {
    _syncWaitCountdownTimer?.cancel();
    _syncWaitCountdownTimer = null;
    final seconds = (remaining.inMilliseconds / 1000).ceil();
    syncWaitSeconds.value = seconds > 0 ? seconds : 0;
    if (seconds <= 0) return;

    _syncWaitCountdownTimer = Timer.periodic(const Duration(seconds: 1), (
      timer,
    ) {
      if (syncWaitSeconds.value <= 1) {
        syncWaitSeconds.value = 0;
        timer.cancel();
        _syncWaitCountdownTimer = null;
      } else {
        syncWaitSeconds.value--;
      }
    });
  }

  void _cancelBackgroundRetry({bool reset = false}) {
    _backgroundRetryTimer?.cancel();
    _backgroundRetryTimer = null;
    _setSyncWaitCountdown(Duration.zero);
    if (reset) _backgroundRetryAttempt = 0;
  }

  void _scheduleBackgroundRetry() {
    if (_backgroundRetryTimer != null) return;

    const delays = [
      Duration(minutes: 1),
      Duration(minutes: 1),
      Duration(minutes: 2),
      Duration(minutes: 5),
      Duration(minutes: 10),
    ];
    final delay = delays[_backgroundRetryAttempt.clamp(0, delays.length - 1)];
    _backgroundRetryAttempt++;
    _setSyncWaitCountdown(delay);
    _backgroundRetryTimer = Timer(delay, () {
      _backgroundRetryTimer = null;
      _setSyncWaitCountdown(Duration.zero);
      unawaited(
        startSyncing(force: true, showError: false).catchError((error) {
          debugPrint('Background sync retry failed: $error');
        }),
      );
    });
  }

  void _watch<T>(Stream<T> stream, void Function(T) onData) {
    _changeSubscriptions.add(
      stream.listen(
        onData,
        onError: (Object error, StackTrace stack) {
          debugPrint('Pending changes listener failed: $error');
        },
      ),
    );
  }

  void _startWatchingForChanges() {
    _watch(_personRepository.watchPersonPendingCount(), (count) {
      _updatePendingCount(TableNames.personName, count);
    });
    _watch(_personRepository.watchPersonRolePendingCount(), (count) {
      _updatePendingCount(TableNames.personRoleName, count);
    });
    _watch(_invoiceRepository.watchInvoicePendingCount(), (uuidList) {
      _schedulePeopleSummary(uuidList);
      _updatePendingCount(TableNames.invoiceName, uuidList.length);
    });
    _watch(_invoiceRepository.watchInvoiceDetailPendingCount(), (count) {
      _updatePendingCount(TableNames.invoiceDetailName, count);
    });
    _watch(_submitRepository.watchSubmitPendingCount(), (count) {
      _updatePendingCount(TableNames.submitName, count);
    });
    _watch(_submitRepository.watchSubmitDetailPendingCount(), (uuidList) {
      _schedulePeopleSummary(uuidList);
      _updatePendingCount(TableNames.submitDetailName, uuidList.length);
    });
    _watch(_submitRepository.watchReturnedPendingCount(), (uuidList) {
      _schedulePeopleSummary(uuidList);
      _updatePendingCount(TableNames.returnedName, uuidList.length);
    });
    _watch(_submitRepository.watchMessagePendingCount(), (count) {
      _updatePendingCount(TableNames.messageName, count);
    });
    _watch(_submitRepository.watchWareHousePendingCount(), (count) {
      _updatePendingCount(TableNames.wareHouseName, count);
    });
    _watch(_phoneRepository.watchPendingCount(), (count) {
      _updatePendingCount(TableNames.phoneName, count);
    });
    _watch(_personRepository.watchPendingAddressCount(), (count) {
      _updatePendingCount(TableNames.addressName, count);
    });
    _watch(_wareRepository.watchFactoryPendingCount(), (count) {
      _updatePendingCount(TableNames.factoryName, count);
    });
    _watch(_wareRepository.watchCategoryPendingCount(), (count) {
      _updatePendingCount(TableNames.categoryName, count);
    });
    _watch(_wareRepository.watchCategoryColorPendingCount(), (count) {
      _updatePendingCount(TableNames.categoryColorName, count);
    });
    _watch(_wareRepository.watchColorPendingCount(), (count) {
      _updatePendingCount(TableNames.colorName, count);
    });
    _watch(_wareRepository.watchWarePendingCount(), (count) {
      _updatePendingCount(TableNames.wareName, count);
    });
    _watch(_payRepository.watchPayPendingCount(), (uuidList) {
      _schedulePeopleSummary(uuidList);
      _updatePendingCount(TableNames.payName, uuidList.length);
    });
    _watch(_payRepository.watchChequePendingCount(), (count) {
      _updatePendingCount(TableNames.chequeName, count);
    });
    _watch(_appRepository.watchPendingBankCount(), (count) {
      _updatePendingCount(TableNames.bankName, count);
    });
  }

  Future<void> refreshPendingCounts() {
    return _pendingCountsInFlight ??= _refreshPendingCounts().whenComplete(() {
      _pendingCountsInFlight = null;
    });
  }

  Future<void> _refreshPendingCounts() async {
    final counts = await _appRepository.pendingRecordCounts();
    if (isClosed) return;
    // Rebuild the snapshot from SQLite instead of merging into the previous
    // watcher state. Some table streams also report deleted rows, and a late
    // stream emission could otherwise leave already-synced records visible in
    // the global pending count.
    pendingCounts.assignAll(
      counts.entries
          .where((entry) => entry.value > 0)
          .map((entry) => PendingCount(name: entry.key, total: entry.value)),
    );
    pendingCounts.refresh();
    update([AppGetxId.syncPendingCount]);
  }

  _updatePendingCount(String table, int count, {bool triggerSync = true}) {
    int i = pendingCounts.value.lastIndexWhere(
      (element) => element.name == table,
    );
    try {
      if (i >= 0) {
        if (count == 0) {
          pendingCounts.value.removeAt(i);
        } else {
          final pending = pendingCounts.value[i];
          if (count < pending.total) {
            pending.currentCount = count;
          }
          if (pending.currentCount > pending.total || count > pending.total) {
            pending.total = count;
            pending.currentCount = 0;
          }
        }
      } else if (count > 0) {
        pendingCounts.value.add(PendingCount(name: table, total: count));
      }
    } catch (e) {}

    pendingCounts.refresh();
    update([AppGetxId.syncPendingCount]);
    if (count > 0 && triggerSync) {
      unawaited(
        startSyncing(force: true, showError: false).catchError((
          Object error,
          StackTrace stackTrace,
        ) {
          debugPrint('Automatic sync failed: $error');
        }),
      );
    }
  }

  //وضعیت همگام سازی
  RxString syncingStatus = SyncProgressStatus.finished.obs;

  //درصد پیشرفت ارسال اطلاعات به سرور
  RxMap progressMap = <String, double>{}.obs;

  //ارسال تغییرات تمام تیبل ها
  Future<void> syncAllTables() async {
    syncingStatus.value = SyncProgressStatus.sending;
    syncingDetail.value = '';
    syncingPeople.clear();
    syncingIssues.clear();

    syncing.value = "${AppStrings.syncing} : ${TableNames.personName}";
    final pendingPeople = await _personRepository.getPersonPendingRecords();
    syncingPeople.assignAll(pendingPeople);
    syncingDetail.value = '';
    await SyncService.syncTable<Person>(
      tableName: TableNames.personName,
      getPendingRecords: _personRepository.getPersonPendingRecords,
      sendToServer: _personRepository.syncPersonChanges,
      updateProgress: updateProgress,
      saveLog: _appRepository.insertLogs,
    );
    final remainingPeople = await _personRepository.getPersonPendingRecords();
    if (remainingPeople.isNotEmpty) {
      syncingPeople.assignAll(remainingPeople);
      syncingIssues.assignAll(
        _issuesForPendingRecords(TableNames.personName, remainingPeople),
      );
      syncingDetail.value = _describePendingPeople(remainingPeople);
      throw StateError('ارسال بعضی افراد کامل نشد.');
    }
    syncingPeople.clear();
    syncingIssues.clear();
    syncingDetail.value = '';

    syncing.value = "${AppStrings.syncing} : ${TableNames.personRoleName}";
    _setSyncIssue(TableNames.personRoleName, ScreenNames.customers);
    await SyncService.syncTable<PersonRole>(
      tableName: TableNames.personRoleName,
      getPendingRecords: _personRepository.getPersonRolePendingRecords,
      sendToServer: _personRepository.syncPersonRoleChanges,
      updateProgress: updateProgress,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.invoiceName}";
    _setSyncIssue(TableNames.invoiceName, ScreenNames.invoice);
    await SyncService.syncTable<Invoice>(
      tableName: TableNames.invoiceName,
      getPendingRecords: _invoiceRepository.getInvoicePendingRecords,
      sendToServer: _invoiceRepository.syncInvoiceChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _invoiceRepository.getInvoiceDeletedRecords,
      deleteFromServer: _invoiceRepository.syncInvoiceDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.invoiceDetailName}";
    _setSyncIssue(TableNames.invoiceDetailName, ScreenNames.invoice);
    await SyncService.syncTable<InvoiceDetail>(
      tableName: TableNames.invoiceDetailName,
      getPendingRecords: _invoiceRepository.getInvoiceDetailPendingRecords,
      sendToServer: _invoiceRepository.syncInvoiceDetailChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _invoiceRepository.getInvoiceDetailDeletedRecords,
      deleteFromServer: _invoiceRepository.syncInvoiceDetailDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.submitName}";
    _setSyncIssue(TableNames.submitName, ScreenNames.invoice);
    await SyncService.syncTable<Submit>(
      tableName: TableNames.submitName,
      getPendingRecords: _submitRepository.getSubmitPendingRecords,
      sendToServer: _submitRepository.syncSubmitChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _submitRepository.getSubmitDeletedRecords,
      deleteFromServer: _submitRepository.syncSubmitDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.submitDetailName}";
    _setSyncIssue(TableNames.submitDetailName, ScreenNames.invoice);
    await SyncService.syncTable<SubmitDetail>(
      tableName: TableNames.submitDetailName,
      getPendingRecords: _submitRepository.getSubmitDetailPendingRecords,
      sendToServer: _submitRepository.syncSubmitDetailChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _submitRepository.getSubmitDetailDeletedRecords,
      deleteFromServer: _submitRepository.syncSubmitDetailDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.returnedName}";
    _setSyncIssue(TableNames.returnedName, ScreenNames.invoice);
    await SyncService.syncTable<Returned>(
      tableName: TableNames.returnedName,
      getPendingRecords: _submitRepository.getReturnedPendingRecords,
      sendToServer: _submitRepository.syncReturnedChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _submitRepository.getReturnedDeletedRecords,
      deleteFromServer: _submitRepository.syncReturnedDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.messageName}";
    _setSyncIssue(TableNames.messageName, ScreenNames.customers);
    await SyncService.syncTable<Message>(
      tableName: TableNames.messageName,
      getPendingRecords: _submitRepository.getMessagePendingRecords,
      sendToServer: _submitRepository.syncMessageChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _submitRepository.getMessageDeletedRecords,
      deleteFromServer: _submitRepository.syncMessageDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.wareHouseName}";
    _setSyncIssue(TableNames.wareHouseName, ScreenNames.wareHouses);
    await SyncService.syncTable<WareHouse>(
      tableName: TableNames.wareHouseName,
      getPendingRecords: _submitRepository.getWareHousePendingRecords,
      sendToServer: _submitRepository.syncWareHouseChanges,
      updateProgress: updateProgress,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.phoneName}";
    _setSyncIssue(TableNames.phoneName, ScreenNames.customers);
    await SyncService.syncTable<Phone>(
      tableName: TableNames.phoneName,
      getPendingRecords: _phoneRepository.getPendingRecords,
      sendToServer: _phoneRepository.syncChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _phoneRepository.getDeletedRecords,
      deleteFromServer: _phoneRepository.syncDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.addressName}";
    _setSyncIssue(TableNames.addressName, ScreenNames.customers);
    await SyncService.syncTable<Address>(
      tableName: TableNames.addressName,
      getPendingRecords: _personRepository.getPendingAddressRecords,
      sendToServer: _personRepository.syncAddressChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _personRepository.getDeletedAddressRecords,
      deleteFromServer: _personRepository.syncAddressDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.wareName}";
    _setSyncIssue(TableNames.wareName, ScreenNames.wares);
    await SyncService.syncTable<Ware>(
      tableName: TableNames.wareName,
      getPendingRecords: _wareRepository.getWarePendingRecords,
      sendToServer: _wareRepository.syncWareChanges,
      updateProgress: updateProgress,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.categoryName}";
    _setSyncIssue(TableNames.categoryName, ScreenNames.categories);
    await SyncService.syncTable<Category>(
      tableName: TableNames.categoryName,
      getPendingRecords: _wareRepository.getCategoryPendingRecords,
      sendToServer: _wareRepository.syncCategoryChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _wareRepository.getCategoryDeletedRecords,
      deleteFromServer: _wareRepository.syncCategoryDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.categoryColorName}";
    _setSyncIssue(TableNames.categoryColorName, ScreenNames.categories);
    await SyncService.syncTable<CategoryColor>(
      tableName: TableNames.categoryColorName,
      getPendingRecords: _wareRepository.getCategoryColorPendingRecords,
      sendToServer: _wareRepository.syncCategoryColorChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _wareRepository.getCategoryColorDeletedRecords,
      deleteFromServer: _wareRepository.syncCategoryColorDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.colorName}";
    _setSyncIssue(TableNames.colorName, ScreenNames.wares);
    await SyncService.syncTable<Color>(
      tableName: TableNames.colorName,
      getPendingRecords: _wareRepository.getColorPendingRecords,
      sendToServer: _wareRepository.syncColorChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _wareRepository.getColorDeletedRecords,
      deleteFromServer: _wareRepository.syncColorDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.factoryName}";
    _setSyncIssue(TableNames.factoryName, ScreenNames.factories);
    await SyncService.syncTable<Factory>(
      tableName: TableNames.factoryName,
      getPendingRecords: _wareRepository.getFactoryPendingRecords,
      sendToServer: _wareRepository.syncFactoryChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _wareRepository.getFactoryDeletedRecords,
      deleteFromServer: _wareRepository.syncFactoryDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.payName}";
    _setSyncIssue(TableNames.payName, ScreenNames.cheques);
    await SyncService.syncTable<Pay>(
      tableName: TableNames.payName,
      getPendingRecords: _payRepository.getPayPendingRecords,
      sendToServer: _payRepository.syncPayChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _payRepository.getPayDeletedRecords,
      deleteFromServer: _payRepository.syncPayDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.chequeName}";
    _setSyncIssue(TableNames.chequeName, ScreenNames.cheques);
    await SyncService.syncTable<Cheque>(
      tableName: TableNames.chequeName,
      getPendingRecords: _payRepository.getChequePendingRecords,
      sendToServer: _payRepository.syncChequeChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _payRepository.getChequeDeletedRecords,
      deleteFromServer: _payRepository.syncChequeDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "${AppStrings.syncing} : ${TableNames.bankName}";
    await SyncService.syncTable<Bank>(
      tableName: TableNames.bankName,
      getPendingRecords: _appRepository.getPendingBankRecords,
      sendToServer: _appRepository.syncBankChanges,
      updateProgress: updateProgress,
      getDeletedRecords: _appRepository.getDeletedBankRecords,
      deleteFromServer: _appRepository.syncBankDeleted,
      saveLog: _appRepository.insertLogs,
    );

    syncing.value = "";
  }

  String _describePendingPeople(List<Person> people) {
    if (people.isEmpty) return '';
    final details = people
        .take(5)
        .map((person) {
          final name = person.name.trim().isEmpty ? 'بدون نام' : person.name;
          final phone = person.phone?.trim();
          return phone == null || phone.isEmpty ? name : '$name ($phone)';
        })
        .join('، ');
    final remaining = people.length - people.take(5).length;
    return remaining > 0
        ? 'افراد در حال ارسال: $details و $remaining مورد دیگر'
        : 'فرد در حال ارسال: $details';
  }

  List<SyncIssue> _issuesForPendingRecords(
    String tableName,
    List<dynamic> records,
  ) {
    final issues = records
        .take(20)
        .map(
          (record) => SyncIssue(
            title: _syncRecordTitle(record, tableName),
            detail: _syncRecordDetail(record),
          ),
        )
        .toList();

    if (issues.isEmpty) {
      return [SyncIssue(title: tableName, detail: 'ارسال این بخش کامل نشد.')];
    }

    if (records.length > issues.length) {
      issues.add(
        SyncIssue(
          title: 'موارد دیگر',
          detail:
              '${records.length - issues.length} مورد دیگر نیز گیر کرده است.',
        ),
      );
    }
    return issues;
  }

  String _syncRecordTitle(Object record, String tableName) {
    if (record is Person) {
      return record.name.trim().isEmpty ? 'فرد بدون نام' : record.name.trim();
    }
    if (record is PersonRole)
      return 'نقش فرد: ${record.personUuid ?? 'نامشخص'}';
    if (record is Invoice) {
      return 'فاکتور ${record.id?.toString() ?? record.uuid ?? 'بدون شماره'}';
    }
    if (record is InvoiceDetail) {
      return 'جزئیات فاکتور ${record.invoiceUuid}، ردیف ${record.row}';
    }
    if (record is Submit) {
      return 'بار ارسالی ${record.uuid ?? record.invoiceUuid ?? 'بدون شناسه'}';
    }
    if (record is SubmitDetail) {
      return 'جزئیات بار ${record.submitUuid ?? record.uuid ?? 'بدون شناسه'}';
    }
    if (record is Returned) {
      return 'مرجوعی ${record.uuid ?? record.invoiceUuid ?? 'بدون شناسه'}';
    }
    if (record is Message) {
      return 'پیام ${record.phone ?? record.personUuid}';
    }
    if (record is WareHouse) {
      return record.name.trim().isEmpty ? 'انبار بدون نام' : record.name.trim();
    }
    if (record is Phone)
      return 'شماره ${record.phone ?? record.uuid ?? 'نامشخص'}';
    if (record is Address) {
      return record.address?.trim().isEmpty ?? true
          ? 'آدرس ${record.uuid ?? 'نامشخص'}'
          : record.address!.trim();
    }
    if (record is Ware) {
      return record.name.trim().isEmpty ? 'کالای بدون نام' : record.name.trim();
    }
    if (record is Category) {
      return record.name.trim().isEmpty
          ? 'دسته‌بندی بدون نام'
          : record.name.trim();
    }
    if (record is CategoryColor) {
      return 'رنگ دسته‌بندی ${record.categoryUuid} / ${record.colorUuid}';
    }
    if (record is Color) {
      return record.name.trim().isEmpty ? 'رنگ بدون نام' : record.name.trim();
    }
    if (record is Factory) {
      return record.name.trim().isEmpty
          ? 'کارخانه بدون نام'
          : record.name.trim();
    }
    if (record is Pay) {
      return 'دریافت/پرداخت ${record.uuid ?? record.personUuid ?? 'بدون شناسه'}';
    }
    if (record is Cheque) {
      return 'چک ${record.code ?? record.sayad ?? record.uuid ?? 'بدون شماره'}';
    }
    return tableName;
  }

  String _syncRecordDetail(Object record) {
    if (record is Person) {
      return record.phone?.trim().isEmpty ?? true
          ? (record.uuid ?? '')
          : record.phone!.trim();
    }
    if (record is Invoice) return 'مشتری: ${record.customerUuid}';
    if (record is InvoiceDetail) return 'کالا: ${record.wareUuid}';
    if (record is Submit) return 'فاکتور: ${record.invoiceUuid ?? 'نامشخص'}';
    if (record is SubmitDetail) return 'کالا: ${record.wareUuid}';
    if (record is Returned) return 'فاکتور: ${record.invoiceUuid ?? 'نامشخص'}';
    if (record is Message) return record.message.trim();
    if (record is WareHouse) return record.description.trim();
    if (record is Phone) return 'شخص: ${record.personUuid ?? 'نامشخص'}';
    if (record is Address) return 'شخص: ${record.personUuid ?? 'نامشخص'}';
    if (record is Ware) return 'شناسه: ${record.uuid ?? 'نامشخص'}';
    if (record is Category) return 'شناسه: ${record.uuid ?? 'نامشخص'}';
    if (record is Color) return 'شناسه: ${record.uuid ?? 'نامشخص'}';
    if (record is Factory) return 'شناسه: ${record.uuid ?? 'نامشخص'}';
    if (record is Pay) return 'مبلغ: ${record.amount}';
    if (record is Cheque) return 'مبلغ: ${record.amount}';
    return '';
  }

  void _setSyncIssue(String title, String screen) {
    // Only failed records are shown. The current table is intentionally not
    // presented as a stuck item while the sync is still running.
    syncingIssues.clear();
    syncingDetail.value = '';
  }

  Future<List<dynamic>> _asPendingRecords<T>(Future<List<T>> future) async {
    return future;
  }

  Future<void> populatePendingSyncIssues() async {
    if (syncingIssues.isNotEmpty) return;
    final inFlight = _pendingIssuesInFlight;
    if (inFlight != null) return inFlight;

    final run = _populatePendingSyncIssues();
    _pendingIssuesInFlight = run;
    try {
      await run;
    } finally {
      if (identical(_pendingIssuesInFlight, run)) {
        _pendingIssuesInFlight = null;
      }
    }
  }

  Future<void> _populatePendingSyncIssues() async {
    final pending = await Future.wait<List<dynamic>>([
      _asPendingRecords(_personRepository.getPersonPendingRecords()),
      _asPendingRecords(_personRepository.getPersonRolePendingRecords()),
      _asPendingRecords(_invoiceRepository.getInvoicePendingRecords()),
      _asPendingRecords(_invoiceRepository.getInvoiceDetailPendingRecords()),
      _asPendingRecords(_submitRepository.getSubmitPendingRecords()),
      _asPendingRecords(_submitRepository.getSubmitDetailPendingRecords()),
      _asPendingRecords(_submitRepository.getReturnedPendingRecords()),
      _asPendingRecords(_submitRepository.getMessagePendingRecords()),
      _asPendingRecords(_submitRepository.getWareHousePendingRecords()),
      _asPendingRecords(_phoneRepository.getPendingRecords()),
      _asPendingRecords(_personRepository.getPendingAddressRecords()),
      _asPendingRecords(_wareRepository.getWarePendingRecords()),
      _asPendingRecords(_wareRepository.getCategoryPendingRecords()),
      _asPendingRecords(_wareRepository.getCategoryColorPendingRecords()),
      _asPendingRecords(_wareRepository.getColorPendingRecords()),
      _asPendingRecords(_wareRepository.getFactoryPendingRecords()),
      _asPendingRecords(_payRepository.getPayPendingRecords()),
      _asPendingRecords(_payRepository.getChequePendingRecords()),
    ]);

    const tableNames = [
      TableNames.personName,
      TableNames.personRoleName,
      TableNames.invoiceName,
      TableNames.invoiceDetailName,
      TableNames.submitName,
      TableNames.submitDetailName,
      TableNames.returnedName,
      TableNames.messageName,
      TableNames.wareHouseName,
      TableNames.phoneName,
      TableNames.addressName,
      TableNames.wareName,
      TableNames.categoryName,
      TableNames.categoryColorName,
      TableNames.colorName,
      TableNames.factoryName,
      TableNames.payName,
      TableNames.chequeName,
    ];

    final issues = <SyncIssue>[];
    for (var index = 0; index < pending.length; index++) {
      if (pending[index].isEmpty) continue;
      issues.addAll(
        _issuesForPendingRecords(tableNames[index], pending[index]),
      );
    }

    if (issues.isNotEmpty) {
      syncingIssues.assignAll(issues);
    } else if (allPendingCount() > 0) {
      syncingIssues.assignAll([
        SyncIssue(
          title: 'مورد در انتظار ارسال',
          detail: '${allPendingCount()} مورد هنوز به سرور ارسال نشده است.',
        ),
      ]);
    }
  }

  //شروع همگام سازی
  Future<void> startSyncing({
    Function()? afterSynced,
    bool force = false,
    bool showError = true,
    bool manual = false,
    bool fullPhoneSync = false,
    bool uploadRestoredDataOnly = false,
  }) async {
    if (manual) {
      _cancelBackgroundRetry(reset: true);
    }

    final inFlight = _syncInFlight;
    if (inFlight != null) return inFlight;

    final run = _runSyncing(
      afterSynced: afterSynced,
      force: force,
      showError: showError,
      manual: manual,
      fullPhoneSync: fullPhoneSync,
      uploadRestoredDataOnly: uploadRestoredDataOnly,
    );
    _syncInFlight = run;
    try {
      await run;
    } finally {
      if (identical(_syncInFlight, run)) _syncInFlight = null;
    }
  }

  Future<void> _runSyncing({
    Function()? afterSynced,
    required bool force,
    required bool showError,
    required bool manual,
    required bool fullPhoneSync,
    required bool uploadRestoredDataOnly,
  }) async {
    try {
      syncingDetail.value = '';
      loadedRecordCount.value = 0;
      loadedRecordTotal.value = 0;
      phoneSyncSummary.value = '';
      syncingPeople.clear();
      syncingIssues.clear();
      var lastFetched = await _appRepository.getLatestFetchedAt();
      final repairedLegacyDates = await _appRepository.repairLegacyEpochDates();
      if (repairedLegacyDates) {
        // The cursor was reset above so the corrected server timestamps are
        // downloaded again without clearing any local application data.
        lastFetched = null;
      }
      if (lastFetched != null) {
        final localInvoices = await _invoiceRepository.allInvoices();
        final localSubmits = await _submitRepository.allSubmits();
        if (localInvoices.isEmpty && localSubmits.isEmpty) {
          // The data tables were cleared while the fetch cursor survived.
          // Force a complete restore so confirmed loads are not lost from the
          // local snapshot and then reconstructed as an incomplete list.
          await _appRepository.resetDownloadState();
          lastFetched = null;
        }
      }
      firstFetch.value = lastFetched == null;
      if (firstFetch.value && !uploadRestoredDataOnly && !fullPhoneSync) {
        _scheduleInitialFetchFallback();
      } else if (!firstFetch.value) {
        _cancelInitialFetchFallback();
      }
      final localPhoneCount = await _phoneRepository.countPhones();
      final phoneTableWasEmpty = lastFetched != null && localPhoneCount == 0;
      print(
        '[PHONE_SYNC] sync start lastFetched=$lastFetched '
        'localCount=$localPhoneCount phoneTableWasEmpty=$phoneTableWasEmpty',
      );
      phoneSyncSummary.value = 'شماره‌های موجود در لوکال';

      Future<void> restorePhones() async {
        syncing.value = "${AppStrings.fetching} : ${TableNames.phoneName}";
        phoneSyncSummary.value = 'در حال دریافت کامل شماره تماس‌ها از سرور...';
        var restoredCount = 0;
        await SyncService.fetchAll(
          null,
          {TableNames.phoneTable: _phoneRepository.insertPhones},
          onProgress: (processed, completedTables, totalTables) {
            restoredCount = processed;
            loadedRecordCount.value = processed;
          },
        );
        final restoredLocalCount = await _phoneRepository.countPhones();
        phoneSyncSummary.value = 'دریافت شماره تماس‌ها انجام شد.';
        print(
          '[PHONE_SYNC] full phone backfill completed: '
          '$restoredCount records; localCount='
          '$restoredLocalCount',
        );
      }

      if (fullPhoneSync) {
        syncingStatus.value = SyncProgressStatus.fetching;
        await restorePhones();
        syncingStatus.value = SyncProgressStatus.finished;
        firstFetch.value = false;
        return;
      }

      // Delivery confirmation is a user action. Never convert pending loads
      // to confirmed loads automatically during sync or app updates.
      const repairLegacySubmitState = false;

      // Summary reconciliation is intentionally deferred until after the
      // upload pass. Rebuilding every customer and supplier before sending
      // makes a normal sync appear stuck and does not help the upload.

      // A broken download endpoint must not block uploading new local rows.
      // Keep the failure visible after the upload pass so the next retry can
      // still fetch the missing remote changes.
      String? downloadFailure;

      // Even when there are no local pending records, the server may have
      // newer phone/person records. Always run the incremental fetch when a
      // previous fetch exists; otherwise automatic sync silently leaves new
      // server-side phone numbers out of the local database.

      if (uploadRestoredDataOnly) {
        syncingStatus.value = SyncProgressStatus.sending;
        syncing.value = AppStrings.syncing;
      } else {
        syncingStatus.value = SyncProgressStatus.fetching;
        syncing.value = AppStrings.fetching;
        phoneSyncSummary.value = 'در حال دریافت اطلاعات از سرور...';
        try {
          await SyncService.fetchAll(
            lastFetched,
            {
              TableNames.addressTable: _personRepository.insertAddresss,
              TableNames.categoryTable: _wareRepository.insertCategories,
              TableNames.categoryColorTable:
                  _wareRepository.insertCategoryColors,
              TableNames.colorTable: _wareRepository.insertColors,
              TableNames.factoryTable: _wareRepository.insertFactories,
              TableNames.invoiceTable: _invoiceRepository.insertInvoices,
              TableNames.invoiceDetailTable:
                  _invoiceRepository.insertFetchedInvoiceDetails,
              TableNames.submitTable: _submitRepository.insertFetchedSubmits,
              TableNames.submitDetailTable:
                  _submitRepository.insertFetchedSubmitDetails,
              TableNames.returnedTable: _submitRepository.insertReturneds,
              TableNames.messageTable: _submitRepository.insertMessages,
              TableNames.wareHouseTable: _submitRepository.insertWareHouses,
              TableNames.personTable: _personRepository.insertPersons,
              TableNames.personRoleTable: _personRepository.insertPersonRoles,
              TableNames.phoneTable: _phoneRepository.insertPhones,
              TableNames.wareTable: _wareRepository.insertWares,
              TableNames.payTable: _payRepository.insertPays,
              TableNames.chequeTable: _payRepository.insertCheques,
              TableNames.bankTable: (list) =>
                  _appRepository.insertBank(list.cast<Bank>()),
            },
            checkpointStore: _appRepository,
            onProgress: (processed, completedTables, totalTables) {
              if (processed > 0 || completedTables > 0) {
                _cancelInitialFetchFallback();
              }
              loadedRecordCount.value = processed;
              phoneSyncSummary.value = processed > 0
                  ? '$processed رکورد جدید از سرور دریافت شد.'
                  : 'در حال بررسی اطلاعات جدید از سرور...';
            },
            onRateLimit: (seconds) {
              phoneSyncSummary.value =
                  'سرور دریافت را محدود کرده است. ادامه تا $seconds ثانیهٔ دیگر.';
            },
          );
          _cancelInitialFetchFallback();
          final pendingLoadSnapshot = await _submitRepository
              .pendingLoadWeightsByCustomer();
          print(
            '[SUBMIT_REPAIR] pending customer count=${pendingLoadSnapshot.length} '
            'weights=$pendingLoadSnapshot '
            'repairScheduled=$repairLegacySubmitState',
          );
          final localPhoneCountAfterFetch = await _phoneRepository
              .countPhones();
          phoneSyncSummary.value = 'دریافت اطلاعات از سرور انجام شد.';
          print(
            '[PHONE_SYNC] fetchAll completed; localCount='
            '$localPhoneCountAfterFetch',
          );
          if (phoneTableWasEmpty) {
            // A global incremental fetch cannot recover old phone rows when the
            // local phone table was cleared after the last successful fetch.
            // Backfill this table independently so existing server rows return.
            await restorePhones();
          }
        } catch (error) {
          downloadFailure = error is SyncDownloadException
              ? '${error.message} علت: ${error.cause}'
              : error.toString();
          syncingStatus.value = SyncProgressStatus.sending;
          syncing.value = AppStrings.syncing;
          phoneSyncSummary.value =
              'دریافت سرور ناموفق بود؛ ارسال اطلاعات ادامه دارد.';
          debugPrint('[SYNC_FETCH] $downloadFailure; continuing with upload');
        }
      }
      if (repairLegacySubmitState) {
        // One-time repair approved for the current data set. Keep the
        // explicitly listed customer loads open; confirm the rest and send
        // their supplier details through the normal submit sync.
        final repairedCount = await _submitRepository
            .reconcilePendingLoadsExceptCustomers(
              _legacySubmitRepairExcludedCustomers,
            );
        print('[SUBMIT_REPAIR] confirmed $repairedCount pending loads');
      }

      final localInvoices = await _invoiceRepository.allInvoices();
      final hajiRepairInvoiceNumbers = const {3746, 3711};
      final missingHajiRepairInvoice = hajiRepairInvoiceNumbers.any(
        (number) => !localInvoices.any((invoice) => invoice.id == number),
      );
      if (missingHajiRepairInvoice &&
          (lastFetched != null || uploadRestoredDataOnly)) {
        await _recoverHajiSupplierRepairInvoices();
      }

      // Warehouse movements must never enter a supplier account. The two
      // Haji Hosseini invoices also have a known source rule: their brick
      // quantity (11302 + 3020 = 14322 kg in total) belongs to Mr. Mohammadi Novin, while
      // Moradi and warehouse-sourced items stay attached to their own source.
      // Both repairs are idempotent and also cover invoice 3746 when it is
      // received in a later incremental fetch.
      final clearedWarehouseLinks = await _submitRepository
          .clearWarehouseSupplierLinks();
      final suppliers = await _personRepository.getAllPeopleByRole(
        PersonRole.supplier,
        includeLatestAddresses: false,
      );
      final mohammadiNovin = suppliers.firstWhereOrNull(
        (supplier) =>
            supplier.name.contains('محمدی') &&
            (supplier.name.contains('نوین') || supplier.name.contains('نوين')),
      );
      final reassignedHajiBrickDetails = mohammadiNovin?.uuid == null
          ? 0
          : await _submitRepository.assignInvoiceBrickDetailsToSupplier(const [
              3746,
              3711,
            ], mohammadiNovin!.uuid!);
      final inferredSupplierDetails = await _submitRepository
          .linkUnassignedSupplierDetailsFromSameLoad();
      if (clearedWarehouseLinks > 0 ||
          reassignedHajiBrickDetails > 0 ||
          inferredSupplierDetails > 0) {
        print(
          '[SUPPLIER_SOURCE_REPAIR] warehouseLinksCleared='
          '$clearedWarehouseLinks hajiBrickDetailsReassigned='
          '$reassignedHajiBrickDetails inferredSupplierDetails='
          '$inferredSupplierDetails supplier=${mohammadiNovin?.name}',
        );
      }
      await _repairInvoice3264PowderDelivery();
      await _repairInvoice3264DuplicatePowderLine();
      await syncAllTables();
      await refreshPendingCounts();
      if (repairLegacySubmitState) {
        await _markLegacySubmitRepairApplied();
      }
      if (firstFetch.value || !_summariesReconciledThisSession) {
        _summariesReconciledThisSession = true;
        // Do not keep the upload dialog open while recalculating every
        // person's summary. The local rows are already committed; refresh
        // summaries in the background and keep failures retryable.
        unawaited(
          updateAllPeopleSummary().catchError((Object error, StackTrace stack) {
            debugPrint('Background summary refresh failed: $error');
          }),
        );
      }
      // The customer screen may have cached an invoice before its detail rows
      // arrived. Refresh that snapshot after all tables have been synced so
      // the UI cannot keep showing a non-empty invoice without its items.
      if (Get.isRegistered<PersonController>()) {
        await Get.find<PersonController>().refreshSelectedCustomerInvoices();
      }
      syncingStatus.value = SyncProgressStatus.finished;
      firstFetch.value = false;
      _cancelBackgroundRetry(reset: true);
      syncingPeople.clear();
      syncingIssues.clear();
      if (downloadFailure != null) {
        syncingIssues.assignAll([
          SyncIssue(
            title: 'ارسال به سرور',
            detail:
                'دریافت اطلاعات ناموفق بود؛ ارسال اطلاعات انجام شد. '
                'تلاش بعدی دوباره دریافت را امتحان می‌کند.',
          ),
        ]);
      }
      syncingDetail.value = '';
      afterSynced?.call();
    } catch (error) {
      syncingStatus.value = SyncProgressStatus.finished;
      if (error is SyncDownloadException) {
        phoneSyncSummary.value = error.message;
        syncingIssues.assignAll([
          SyncIssue(title: 'دریافت از سرور', detail: error.message),
        ]);
        debugPrint(
          '[SYNC_FETCH] ${error.message} (${error.cause.runtimeType})',
        );
      } else if (error is SyncTableException) {
        var pendingRecords = error.pendingRecords;
        if (pendingRecords.isEmpty &&
            error.tableName == TableNames.personName &&
            syncingPeople.isNotEmpty) {
          pendingRecords = syncingPeople.toList();
        }
        syncingIssues.assignAll(
          _issuesForPendingRecords(error.tableName, pendingRecords),
        );
      } else {
        await populatePendingSyncIssues();
      }
      // Sync is deliberately best-effort. Local actions such as confirming a
      // delivery have already been committed to SQLite and their pending rows
      // must remain queued when the server is unavailable. Do not present a
      // network/server failure as if the local confirmation failed.
      if (showError && manual && error is SyncDownloadException) {
        Get.snackbar('دریافت از سرور', error.message);
      } else if (showError && manual) {
        Get.snackbar(
          'ذخیرهٔ محلی انجام شد',
          'اتصال به سرور برقرار نیست؛ اطلاعات در صف ارسال می‌ماند و بعداً دوباره تلاش می‌شود.',
        );
      }
      // Keep the unsent rows in the local queue and retry later. This is
      // intentionally delayed so a server-side rate limit can recover.
      _scheduleBackgroundRetry();
    } finally {
      syncing.value = '';
    }
  }

  //بروزرسانی درصد پیشرفت ارسال اطلاعات به سرور
  void updateProgress(String table, double progress) {
    progressMap[table] = progress;
  }

  Future<void> updateAllPeopleSummary() async {
    var allCustomer = await _personRepository.getAllPeopleByRole(
      PersonRole.customer,
    );
    var allSupplier = await _personRepository.getAllPeopleByRole(
      PersonRole.supplier,
    );

    List<Person> allPeople = [];
    allPeople.addAll(allCustomer);
    allPeople.addAll(allSupplier);

    // مرجوعی‌ها برای هر شخص یکسان‌اند؛ قبلاً برای هر نفر دوباره از دیتابیس
    // خوانده می‌شد و در گزارش‌های بزرگ زمان زیادی مصرف می‌کرد.
    final allReturns = await _submitRepository.allReturneds();

    for (int i = 0; i < allPeople.length; i++) {
      updatePeopleSummaryPercent = i / allPeople.length;
      if (allPeople[i].uuid != null) {
        await calculateSummary(
          allPeople[i].uuid ?? "",
          preloadedReturns: allReturns,
        );
      }

      // بازسازی هر ردیف نباید یک بازسازی کامل UI ایجاد کند.
      if (i % 10 == 0 || i == allPeople.length - 1) {
        update([AppGetxId.firstFetch]);
        await Future<void>.delayed(Duration.zero);
      }
    }

    // The customer list keeps Person instances in memory. Re-read them after
    // summary recalculation so an old not-delivered weight cannot remain
    // visible until the next full navigation/restart.
    if (Get.isRegistered<PersonController>()) {
      await Get.find<PersonController>().loadCustomers(
        force: true,
        includeActivityPriorities: false,
      );
    }
    if (Get.isRegistered<SupplierController>()) {
      await Get.find<SupplierController>().loadSuppliers(force: true);
    }
  }

  Future<void> updatePeopleSummary(List<String?> uuidList) async {
    if (firstFetch.value || isClosed) return;
    final uuids = uuidList
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet();
    await Future.wait([for (final uuid in uuids) _summaryQueue.request(uuid)]);
  }

  void _schedulePeopleSummary(List<String?> uuids) {
    unawaited(
      updatePeopleSummary(uuids).catchError((Object error, StackTrace stack) {
        debugPrint('Background summary calculation failed: $error');
      }),
    );
  }

  // بروزرسانی خلاصه وضعیت اشخاص
  Future<void> calculateSummary(
    String personUuid, {
    List<Returned>? preloadedReturns,
  }) => _summaryQueue.request(
    personUuid,
    value: preloadedReturns,
    immediate: true,
  );

  Future<void> _calculateSummary(
    String personUuid, {
    List<Returned>? preloadedReturns,
  }) async {
    final customerDiscount = await customerDiscountFor(personUuid);
    Summary summary = Summary(personUuid: personUuid);
    var allInvoices = await _invoiceRepository.allCustomerInvoices(
      summary.personUuid,
    );
    final allReturns =
        preloadedReturns ?? await _submitRepository.allReturneds();
    var allSupplierSubmitDetails = await _submitRepository
        .allSupplierSubmitDetails(summary.personUuid);
    var allPays = await _payRepository.allPersonPays(summary.personUuid);

    for (var invoice in allInvoices) {
      if (invoice.voidInvoice) {
        summary.sellCount++;
        summary.totalDiscount += invoice.discount.toInt();

        if (summary.lastSell == null) {
          summary.lastSell = invoice.date;
        } else if (summary.lastSell!.difference(invoice.date).inMilliseconds <
            0) {
          summary.lastSell = invoice.date;
        }

        invoice.submits = await _submitRepository.invoiceSubmits(
          invoice.uuid ?? '',
        );
        // فقط فاکتورهایی که خودشان مانده‌ی بار مثبت دارند، در بخش بارهای
        // ارسال‌نشده محاسبه می‌شوند؛ خلاصه‌ی فروش فاکتور همیشه محاسبه می‌شود.
        // Recompute the remaining load from the invoice details and active
        // submissions. The stored remain_weight can be stale (for example,
        // when an older submission was saved without its color link).
        final includeUndelivered = invoice.pendingSupplierWeight > 0.0001;
        final handledReturnUuids = <String>{};

        for (var d in invoice.details) {
          if (d.syncStatus == SyncStatus.deleted) continue;
          summary.totalSell += (d.qty * d.price).toInt();
          final returnedForDetail = allReturns.where(
            (returned) =>
                returned.syncStatus != SyncStatus.deleted &&
                returned.customerUuid == personUuid &&
                returned.invoiceUuid == invoice.uuid &&
                returned.wareUuid == d.wareUuid &&
                returned.colorUuid == d.colorUuid,
          );
          final returnedQty = returnedForDetail.fold<double>(
            0,
            (total, returned) => total + returned.qty,
          );
          final returnedWeight = returnedForDetail.fold<double>(
            0,
            (total, returned) =>
                total +
                (returned.weight > 0
                    ? returned.weight
                    : returned.qty * (d.ware?.unitWeight ?? 0)),
          );
          // Match delivery rows by their explicit invoice-detail UUID first.
          // Falling back to only ware/color can assign a delivery to the
          // wrong line when an invoice contains the same item more than once,
          // which makes the undelivered-load report incomplete.
          final sds = InvoicePurchaseCost.submittedDetailsFor(
            d,
            invoice.submits,
            invoiceDetails: invoice.details,
          );
          double sentWeight = 0;
          double sentAmount = 0;
          for (var sent in sds) {
            if (sent.submit?.isTemp != true) {
              sentWeight += sent.weight > 0
                  ? sent.weight
                  : sent.qty * (d.ware?.unitWeight ?? 0);
              sentAmount += sent.qty;
              for (final r in sent.returneds) {
                if (r.syncStatus == SyncStatus.deleted) continue;
                summary.totalSell -= (r.qty * d.price).toInt();
                if (r.uuid != null) handledReturnUuids.add(r.uuid!);
              }
            }
          }
          final remainingQty = (d.qty - sentAmount - returnedQty).clamp(
            0.0,
            d.qty,
          );
          if (includeUndelivered && remainingQty > 0.0001) {
            final remainingWeight =
                (d.totalWeight - sentWeight - returnedWeight).clamp(
                  0.0,
                  d.totalWeight,
                );
            summary.notDeliveredWeight += remainingWeight.toInt();
            summary.notDeliveredAmount +=
                (remainingQty *
                        InvoicePurchaseCost.currentPriceForUndelivered(d))
                    .toInt();
          }
        }

        // مرجوعی ثبت‌شده از خود فاکتور ممکن است به ارسال خاصی متصل نباشد؛
        // در این حالت هم باید با قیمت فروش از مبلغ فروش کسر شود.
        for (final returned in allReturns) {
          if (returned.syncStatus == SyncStatus.deleted ||
              returned.customerUuid != personUuid ||
              returned.invoiceUuid != invoice.uuid ||
              (returned.uuid != null &&
                  handledReturnUuids.contains(returned.uuid))) {
            continue;
          }
          final detail = invoice.details.firstWhereOrNull(
            (item) =>
                item.wareUuid == returned.wareUuid &&
                item.colorUuid == returned.colorUuid,
          );
          if (detail != null) {
            summary.totalSell -= (returned.qty * detail.price).toInt();
          }
        }
      }
    }

    for (var sd in allSupplierSubmitDetails) {
      if (sd.submit?.isTemp == false &&
          sd.syncStatus != SyncStatus.deleted &&
          sd.wareHouseType >= 0) {
        summary.totalBuy += (sd.qty * sd.price).toInt();
        for (final r in sd.returneds) {
          if (r.syncStatus == SyncStatus.deleted) continue;
          summary.totalBuy -= (r.qty * r.price).toInt();
        }

        //تاریخ آخرین خرید
        if (sd.submit?.date != null) {
          if (summary.lastBuy == null) {
            summary.lastBuy = sd.submit!.date;
          } else if (summary.lastBuy!
                  .difference(sd.submit!.date)
                  .inMilliseconds <
              0) {
            summary.lastBuy = sd.submit!.date;
          }
        }
      }
    }

    for (var pay in allPays) {
      final returnedCheque =
          pay.cheque?.status == Cheque.returned ||
          pay.cheque?.status == Cheque.emptyAccount;
      if (pay.voidPay || returnedCheque) {
        if (pay.isDiscount) {
          if (pay.type == Pay.pay) {
            summary.totalPay += pay.amount;
          } else {
            summary.totalDiscount += pay.amount;
          }
          continue;
        }
        if (pay.isReceive) {
          summary.totalReceive += pay.amount;

          //تاریخ آخرین دریافت
          if (summary.lastReceiveDate == null) {
            summary.lastReceiveDate = pay.date;
          } else if (summary.lastReceiveDate!
                  .difference(pay.date)
                  .inMilliseconds <
              0) {
            summary.lastReceiveDate = pay.date;
          }

          if (pay.payMethod == Pay.chequeMethod &&
              pay.cheque?.status == Cheque.wait) {
            summary.receiveChequeCount++;
            summary.totalReceiveCheque += pay.amount;
          }
        } else {
          summary.totalPay += pay.amount;

          //تاریخ آخرین پرداخت
          if (summary.lastPayDate == null) {
            summary.lastPayDate = pay.date;
          } else if (summary.lastPayDate!.difference(pay.date).inMilliseconds <
              0) {
            summary.lastPayDate = pay.date;
          }

          if (pay.payMethod == Pay.chequeMethod &&
              pay.cheque?.status == Cheque.wait) {
            summary.payChequeCount++;
            summary.totalPayCheque += pay.amount;
          }
        }
        if (returnedCheque) {
          // ردیف عودت جداگانه است؛ دریافت/پرداخت اصلی حذف نمی‌شود.
          if (pay.isReceive) {
            summary.totalPay += pay.amount;
          } else {
            summary.totalReceive += pay.amount;
          }
        }
      }
    }

    summary.remain =
        summary.totalSell -
        summary.totalDiscount -
        customerDiscount -
        summary.totalReceive -
        summary.totalBuy +
        summary.totalPay;
    await _appRepository.insertSummary([summary]);
    // Every calculation path must publish to the supplier cache, including
    // background transaction watchers, not only explicit payment refreshes.
    if (!isClosed && Get.isRegistered<SupplierController>()) {
      Get.find<SupplierController>().applyCalculatedSummary(summary);
    }
    if (!isClosed &&
        Get.isRegistered<PersonController>() &&
        Get.find<PersonController>().selectedPerson.uuid == personUuid) {
      await Get.find<PersonController>().reloadPerson();
    }
  }
}
