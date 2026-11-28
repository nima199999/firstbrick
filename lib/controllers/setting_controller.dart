import 'package:khesht/utils/platform_io.dart';

import 'package:get/get.dart';
import 'package:khesht/utils/platform_io.dart';
import 'package:khesht/models/bank_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/monthly_report_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/services/statement_bank_settings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../models/person_model.dart';
import '../repositories/person_repository.dart';

class SettingController extends GetxController {
  final AppRepository _appRepository;
  List<Bank> banks = [];
  bool waitBanks = false;
  RxBool wait = false.obs;
  static const String monthlyDisplayUnitUpdateId = 'monthlyDisplayUnit';
  static const String statementBankInfoUpdateId = 'statementBankInfo';
  int monthlyDisplayUnit = 10000000;
  StatementBankInfo statementBankInfo = const StatementBankInfo();

  SettingController(this._appRepository);

  @override
  void onInit() {
    super.onInit();
    loadMonthlyDisplayUnit();
    loadStatementBankInfo();
  }

  Future<void> loadStatementBankInfo() async {
    await StatementBankSettings.ensureLoaded();
    statementBankInfo = StatementBankSettings.value;
    update([statementBankInfoUpdateId]);
  }

  Future<bool> setStatementBankInfo(StatementBankInfo value) async {
    try {
      await StatementBankSettings.save(value);
      statementBankInfo = value;
      update([statementBankInfoUpdateId]);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadMonthlyDisplayUnit() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/monthly_display_unit.txt');
      if (await file.exists()) {
        final value = int.tryParse((await file.readAsString()).trim());
        if (value != null && value > 0) monthlyDisplayUnit = value;
      }
    } catch (_) {}
    update([monthlyDisplayUnitUpdateId]);
  }

  Future<bool> setMonthlyDisplayUnit(int value) async {
    if (value <= 0) return false;
    try {
      final directory = await getApplicationDocumentsDirectory();
      await File('${directory.path}/monthly_display_unit.txt')
          .writeAsString(value.toString());
      monthlyDisplayUnit = value;
      update([monthlyDisplayUnitUpdateId]);
      return true;
    } catch (_) {
      return false;
    }
  }

  loadBanks() async {
    banks.clear();
    waitBanks = true;
    update([AppGetxId.bankList]);
    banks = await _appRepository.allBanks();
    for (var element in banks) {
      var balanceMessage = await SmsHelper.readBankBalance(
        sender: element.sender,
        balanceKey: element.balanceKey,
        accountNumber: element.accountNumber,
      );
      if (balanceMessage != null) {
        element.balance = balanceMessage.values.first;
        element.balanceDate = balanceMessage.keys.first;
      }
    }
    await _appRepository.insertBank(banks);
    waitBanks = false;
    update([AppGetxId.bankList]);
  }

  addBank(Bank bank) async {
    bank.createdAt ??= DateTime.now();
    bank.updatedAt = DateTime.now();
    bank.syncStatus = SyncStatus.pending;
    await _appRepository.insertBank([bank]);
    loadBanks();
  }

  deleteBank(Bank bank) async {
    await _appRepository.deleteBank(bank);
    loadBanks();
  }
}
