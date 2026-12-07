import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/driver_controller.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/pay_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/controllers/setting_controller.dart';
import 'package:khesht/controllers/submit_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/marketer_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/repositories/ware_repository.dart';
import 'package:khesht/screens/main_screen.dart';
import 'package:khesht/screens/marketer/marketer_app_screen.dart';
import 'package:khesht/utils/build_mode.dart';
import 'package:khesht/services/marketer_catalog_seed.dart';
import 'package:khesht/services/backup_service.dart';
import 'package:khesht/services/background_sync_service.dart';
import 'package:khesht/services/statement_bank_settings.dart';
import 'package:khesht/services/supplier_payment_info_service.dart';
import 'package:khesht/utils/http_overrides.dart';
import 'package:khesht/utils/theme.dart';

@pragma('vm:entry-point')
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackupService.applyPendingRestore();
  await BackgroundSyncService.initialize();
  final database = AppDatabase();
  StatementBankSettings.bindDatabase(database);
  SupplierPaymentInfoService.bindDatabase(database);
  await SupplierPaymentInfoService.queueUnsyncedInfo();
  await seedMarketerCatalog(database);
  final appRepository = AppRepository(
    database.fetchDao,
    database.appLogDao,
    database.summaryDao,
    database.monthlyReportDao,
    database.bankDao,
  );
  final personRepository = PersonRepository(
    database.personDao,
    database.personRoleDao,
    database.addressDao,
  );
  final marketerRepository = Get.put(
    MarketerRepository(database, personRepository),
  );
  await marketerRepository.initializeSettings();
  if (isMarketerBuild) await marketerRepository.initializeLocalIdentity();
  final invoiceRepository = InvoiceRepository(
    database.invoiceDao,
    database.invoiceDetailDao,
    database.personDao,
  );
  final submitRepository = SubmitRepository(
    database.submitDao,
    database.submitDetailDao,
    database.returnedDao,
    database.messageDao,
    database.wareHouseDao,
  );
  final phoneRepository = PhoneRepository(database.phoneDao);
  final wareRepository = WareRepository(
    database.wareDao,
    database.factoryDao,
    database.categoryDao,
    database.categoryColorDao,
    database.colorDao,
  );
  final payRepository = PayRepository(database.payDao, database.chequeDao);

  // ثبت کنترلر در GetX
  Get.put(
    SyncController(
      appRepository,
      personRepository,
      invoiceRepository,
      submitRepository,
      phoneRepository,
      wareRepository,
      payRepository,
    ),
  );
  Get.put(
    PersonController(
      personRepository,
      phoneRepository,
      payRepository,
      invoiceRepository,
      submitRepository,
    ),
  );
  Get.put(
    SupplierController(
      personRepository,
      payRepository,
      submitRepository,
      invoiceRepository,
    ),
  );
  Get.put(DriverController(personRepository));
  Get.put(SubmitController(submitRepository));
  Get.put(InvoiceController(invoiceRepository, submitRepository));
  Get.put(WareController(wareRepository));
  Get.put(WareHouseController(submitRepository));
  Get.put(PayController(payRepository));
  Get.put(
    ReportController(
      personRepository,
      payRepository,
      invoiceRepository,
      submitRepository,
      appRepository,
    ),
  );
  Get.put(SettingController(appRepository));

  final backupService = Get.put(BackupService(database));
  await backupService.initialize();

  configureHttpOverrides();
  runApp(MyApp());
  if (backupService.restoredDatabasePrepared) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        Get.find<SyncController>().startSyncing(
          force: true,
          manual: true,
          showError: true,
          uploadRestoredDataOnly: true,
        ),
      );
    });
  }
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // final Brightness brightness = MediaQuery.of(context).platformBrightness;

    return ScreenUtilInit(
      designSize: const Size(375, 812), // ابعاد طراحی شما
      ensureScreenSize: true,
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (screenContext, child) => GetMaterialApp(
        title: 'Person App',
        theme: AppTheme.lightTheme(screenContext),
        darkTheme: AppTheme.darkTheme(screenContext),
        debugShowCheckedModeBanner: false,

        //themeMode: brightness==Brightness.light ? ThemeMode.light : ThemeMode.dark,
        home: isMarketerBuild ? const MarketerAppScreen() : MainScreen(),
      ),
    );
  }
}
