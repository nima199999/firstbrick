import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/repositories/ware_repository.dart';
import 'package:khesht/services/sync_service.dart';
import 'package:khesht/services/supplier_payment_info_service.dart';
import 'package:khesht/utils/constants.dart';
import 'package:workmanager/workmanager.dart';

class BackgroundSyncService {
  static const taskUniqueName = 'khesht-background-sync';
  static const taskName = 'khesht-background-sync-task';
  static const _nextRunDelay = Duration(minutes: 1);

  static Future<void> initialize() async {
    await Workmanager().initialize(backgroundSyncCallback);
    await _scheduleNext(existingWorkPolicy: ExistingWorkPolicy.keep);
  }

  static Future<void> _scheduleNext({
    required ExistingWorkPolicy existingWorkPolicy,
  }) {
    return Workmanager().registerOneOffTask(
      taskUniqueName,
      taskName,
      initialDelay: _nextRunDelay,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: existingWorkPolicy,
    );
  }

  @pragma('vm:entry-point')
  static void backgroundSyncCallback() {
    Workmanager().executeTask((task, inputData) async {
      WidgetsFlutterBinding.ensureInitialized();
      DartPluginRegistrant.ensureInitialized();

      AppDatabase? database;
      try {
        database = AppDatabase();
        SupplierPaymentInfoService.bindDatabase(database);
        await SupplierPaymentInfoService.queueUnsyncedInfo();
        final repositories = _repositories(database);
        await _syncOnePendingBatch(repositories);
      } catch (_) {
        // Pending rows remain in the local database and are retried by the
        // next scheduled run.
      } finally {
        await _scheduleNext(existingWorkPolicy: ExistingWorkPolicy.replace);
        await database?.close();
      }
      return true;
    });
  }

  static _BackgroundRepositories _repositories(AppDatabase database) {
    return _BackgroundRepositories(
      app: AppRepository(
        database.fetchDao,
        database.appLogDao,
        database.summaryDao,
        database.monthlyReportDao,
        database.bankDao,
      ),
      person: PersonRepository(
        database.personDao,
        database.personRoleDao,
        database.addressDao,
      ),
      invoice: InvoiceRepository(
        database.invoiceDao,
        database.invoiceDetailDao,
        database.personDao,
      ),
      submit: SubmitRepository(
        database.submitDao,
        database.submitDetailDao,
        database.returnedDao,
        database.messageDao,
        database.wareHouseDao,
      ),
      phone: PhoneRepository(database.phoneDao),
      ware: WareRepository(
        database.wareDao,
        database.factoryDao,
        database.categoryDao,
        database.categoryColorDao,
        database.colorDao,
      ),
      pay: PayRepository(database.payDao, database.chequeDao),
    );
  }

  static Future<void> _syncOnePendingBatch(
    _BackgroundRepositories repositories,
  ) async {
    final tasks = <_BackgroundSyncTask>[
      _BackgroundSyncTask(
        TableNames.personName,
        () async => repositories.person.getPersonPendingRecords(),
        (records) async =>
            repositories.person.syncPersonChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.personRoleName,
        () async => repositories.person.getPersonRolePendingRecords(),
        (records) async =>
            repositories.person.syncPersonRoleChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.invoiceName,
        () async => repositories.invoice.getInvoicePendingRecords(),
        (records) async =>
            repositories.invoice.syncInvoiceChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.invoiceDetailName,
        () async => repositories.invoice.getInvoiceDetailPendingRecords(),
        (records) async =>
            repositories.invoice.syncInvoiceDetailChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.submitName,
        () async => repositories.submit.getSubmitPendingRecords(),
        (records) async =>
            repositories.submit.syncSubmitChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.submitDetailName,
        () async => repositories.submit.getSubmitDetailPendingRecords(),
        (records) async =>
            repositories.submit.syncSubmitDetailChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.returnedName,
        () async => repositories.submit.getReturnedPendingRecords(),
        (records) async =>
            repositories.submit.syncReturnedChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.messageName,
        () async => repositories.submit.getMessagePendingRecords(),
        (records) async =>
            repositories.submit.syncMessageChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.wareHouseName,
        () async => repositories.submit.getWareHousePendingRecords(),
        (records) async =>
            repositories.submit.syncWareHouseChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.phoneName,
        () async => repositories.phone.getPendingRecords(),
        (records) async => repositories.phone.syncChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.addressName,
        () async => repositories.person.getPendingAddressRecords(),
        (records) async =>
            repositories.person.syncAddressChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.wareName,
        () async => repositories.ware.getWarePendingRecords(),
        (records) async => repositories.ware.syncWareChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.categoryName,
        () async => repositories.ware.getCategoryPendingRecords(),
        (records) async =>
            repositories.ware.syncCategoryChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.categoryColorName,
        () async => repositories.ware.getCategoryColorPendingRecords(),
        (records) async =>
            repositories.ware.syncCategoryColorChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.colorName,
        () async => repositories.ware.getColorPendingRecords(),
        (records) async => repositories.ware.syncColorChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.factoryName,
        () async => repositories.ware.getFactoryPendingRecords(),
        (records) async => repositories.ware.syncFactoryChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.payName,
        () async => repositories.pay.getPayPendingRecords(),
        (records) async => repositories.pay.syncPayChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.chequeName,
        () async => repositories.pay.getChequePendingRecords(),
        (records) async => repositories.pay.syncChequeChanges(records.cast()),
      ),
      _BackgroundSyncTask(
        TableNames.bankName,
        () async => repositories.app.getPendingBankRecords(),
        (records) async => repositories.app.syncBankChanges(records.cast()),
      ),
    ];

    for (final task in tasks) {
      if ((await task.getPending()).isEmpty) continue;
      await SyncService.syncTable<dynamic>(
        tableName: task.tableName,
        getPendingRecords: task.getPending,
        sendToServer: task.send,
        updateProgress: (_, __) {},
        maxBatches: 1,
      );
      return;
    }
  }
}

class _BackgroundSyncTask {
  final String tableName;
  final Future<List<dynamic>> Function() getPending;
  final Future<void> Function(List<dynamic>) send;

  const _BackgroundSyncTask(this.tableName, this.getPending, this.send);
}

class _BackgroundRepositories {
  final AppRepository app;
  final PersonRepository person;
  final InvoiceRepository invoice;
  final SubmitRepository submit;
  final PhoneRepository phone;
  final WareRepository ware;
  final PayRepository pay;

  const _BackgroundRepositories({
    required this.app,
    required this.person,
    required this.invoice,
    required this.submit,
    required this.phone,
    required this.ware,
    required this.pay,
  });
}
