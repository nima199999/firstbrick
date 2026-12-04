import 'dart:async';

import 'package:get/get.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/ware_repository.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';

class PayController extends GetxController {
  PayController(this._payRepository);
  Rx<Pay> selectedPay = Pay().obs;
  List<Cheque> cheques = [];
  List<Cheque> filteredCheques = [];
  List<String> chequeFilters = List<String>.from(Cheque.statuses);
  bool sendSms = true;
  bool wait = false;
  bool saving = false;

  int get receivedChequesCount => filteredCheques
      .where(
        (element) =>
            element.isValid &&
            (element.pays.isNotEmpty
                ? element.pays.first.type == Pay.receive
                : false),
      )
      .length;
  int get payedChequesCount => filteredCheques
      .where(
        (element) =>
            element.isValid &&
            (element.pays.isNotEmpty
                ? element.pays.first.type == Pay.pay
                : false),
      )
      .length;

  int receivedChequesAmount() {
    int result = 0;
    filteredCheques.forEach((element) {
      if (element.isValid &&
          (element.pays.isNotEmpty
              ? element.pays.first.type == Pay.receive
              : false)) {
        result += element.amount;
      }
    });
    return result;
  }

  int payedChequesAmount() {
    int result = 0;
    filteredCheques.forEach((element) {
      if (element.isValid &&
          (element.pays.isNotEmpty
              ? element.pays.first.type == Pay.pay
              : false)) {
        result += element.amount;
      }
    });
    return result;
  }

  final PayRepository _payRepository;

  Future<bool> savePay(Person person) async {
    if (saving) return false;
    if (person.uuid?.trim().isNotEmpty != true) return false;
    if (![Pay.receive, Pay.pay, Pay.discount].contains(selectedPay.value.type))
      return false;
    if (!selectedPay.value.isCheque && selectedPay.value.amount <= 0)
      return false;
    saving = true;
    update();
    try {
      selectedPay.value.personUuid = person.uuid;
      selectedPay.value.syncStatus = SyncStatus.pending;
      selectedPay.value.updatedAt = DateTime.now();
      selectedPay.value.createdAt ??= DateTime.now();
      if (selectedPay.value.payMethod == Pay.chequeMethod) {
        final cheque = selectedPay.value.cheque;
        if (cheque == null || cheque.amount <= 0) return false;
        // The cheque form is the source of truth for cheque amount. The pay
        // amount may have been initialized from the person's remaining balance.
        selectedPay.value.amount = cheque.amount;
        cheque.createdAt ??= selectedPay.value.createdAt;
        cheque.syncStatus = SyncStatus.pending;
      }

      var resultPay = await _payRepository.savePayment(selectedPay.value);
      if (resultPay.isNotEmpty) {
        // Summary recalculation runs in the background for a faster form close.
        // Keep the in-memory person accurate immediately so a confirmation
        // SMS generated right after saving does not contain the old balance.
        final savedPay = resultPay.first;
        if (!savedPay.isDiscount) {
          if (savedPay.isReceive) {
            person.summary.totalReceive += savedPay.amount;
            person.summary.remain -= savedPay.amount;
          } else {
            person.summary.totalPay += savedPay.amount;
            person.summary.remain += savedPay.amount;
          }
        }
      }
      if (resultPay.isNotEmpty && person.uuid != null) {
        if (Get.isRegistered<SupplierController>()) {
          unawaited(
            Get.find<SupplierController>().refreshPersonBalance(person.uuid!),
          );
        } else {
          unawaited(Get.find<SyncController>().calculateSummary(person.uuid!));
        }
      }
      return resultPay.isNotEmpty;
    } finally {
      saving = false;
      update();
    }
  }

  Future<bool> saveCustomerDiscount(
    Person person,
    int amount, {
    int? balanceForDiscount,
  }) async {
    if (person.uuid == null || amount <= 0) return false;
    // A discount is still a discount in the ledger, but its direction must
    // follow the current account balance. This lets the same discount button
    // settle both a debit and a credit balance.
    final discountType =
        (balanceForDiscount ?? person.summary.remain) < 0
        ? Pay.pay
        : Pay.discount;
    final discount = Pay(
      personUuid: person.uuid,
      payMethod: Pay.discountMethod,
      amount: amount,
      type: discountType,
    );
    final result = await _payRepository.insertPays([discount]);
    if (result.isNotEmpty) {
      // Apply the same direction to the in-memory summary immediately; the
      // complete summary is recalculated asynchronously elsewhere.
      if (discountType == Pay.pay) {
        person.summary.totalPay += amount;
        person.summary.remain += amount;
      } else {
        person.summary.totalDiscount += amount;
        person.summary.remain -= amount;
      }
    }
    return result.isNotEmpty;
  }

  Future<bool> saveSupplierDiscount(
    Person person,
    int amount, {
    int? balanceForDiscount,
  }) async {
    if (person.uuid == null || amount <= 0) return false;
    final discountType =
        (balanceForDiscount ?? person.summary.remain) < 0
        ? Pay.pay
        : Pay.discount;
    final discount = Pay(
      personUuid: person.uuid,
      payMethod: Pay.discountMethod,
      amount: amount,
      // Keep it labeled as discount while using the direction that moves the
      // supplier's positive or negative balance toward zero.
      type: discountType,
    );
    final result = await _payRepository.insertPays([discount]);
    if (result.isNotEmpty) {
      if (Get.isRegistered<SupplierController>()) {
        await Get.find<SupplierController>().refreshPersonBalance(person.uuid!);
      } else {
        await Get.find<SyncController>().calculateSummary(person.uuid!);
      }
      return true;
    }
    return false;
  }

  Future<bool> settleCustomer(
    Person person,
    int discount,
    int settlementAmount,
  ) async {
    final personUuid = person.uuid;
    final balance = person.summary.remain;
    if (personUuid == null || personUuid.isEmpty || balance == 0) return false;
    if (discount < 0 || settlementAmount < 0) {
      return false;
    }
    if (balance > 0 &&
        (discount + settlementAmount > balance ||
            (discount == 0 && settlementAmount == 0))) {
      return false;
    }
    if (balance < 0 &&
        (discount != 0 ||
            settlementAmount > balance.abs() ||
            settlementAmount == 0)) {
      return false;
    }

    final transactions = <Pay>[];
    if (discount > 0) {
      transactions.add(
        Pay(
          personUuid: personUuid,
          payMethod: Pay.discountMethod,
          amount: discount,
          type: Pay.discount,
        ),
      );
    }
    if (balance > 0 && settlementAmount > 0) {
      transactions.add(
        Pay(
          personUuid: personUuid,
          payMethod: Pay.pos,
          amount: settlementAmount,
          type: Pay.receive,
        ),
      );
    }
    if (balance < 0 && settlementAmount > 0) {
      transactions.add(
        Pay(
          personUuid: personUuid,
          payMethod: Pay.pos,
          amount: settlementAmount,
          type: Pay.pay,
        ),
      );
    }
    if (transactions.isEmpty) return false;

    if (saving) return false;
    saving = true;
    update();
    try {
      final saved = await _payRepository.insertPays(transactions);
      if (saved.length != transactions.length) return false;

      if (Get.isRegistered<SupplierController>()) {
        unawaited(
          Get.find<SupplierController>().refreshPersonBalance(personUuid),
        );
      } else {
        unawaited(Get.find<SyncController>().calculateSummary(personUuid));
      }
      return true;
    } finally {
      saving = false;
      update();
    }
  }

  changePayDate(DateTime selected) {
    selectedPay.value.date = selected;
    update();
  }

  setType(bool isReceive) {
    selectedPay.value.type = isReceive ? Pay.receive : Pay.pay;
    update();
  }

  setAmount(String amountText) {
    int amount = amountText.toIntFromFormatted();
    selectedPay.value.amount = amount;
  }

  setDesc(String text) {
    selectedPay.value.desc = text;
  }

  setPayMethod(String method) {
    selectedPay.value.payMethod = method;
    if (method != Pay.chequeMethod) {
      selectedPay.value.cheque = null;
      selectedPay.value.chequeUuid = null;
    }
    update();
  }

  setSendSms(bool value) {
    sendSms = value;
    update();
  }

  setCheque(Cheque? cheque) {
    selectedPay.value.cheque = cheque;
    update();
  }

  Future<void> deletePay(Pay pay) async {
    pay.syncStatus = SyncStatus.deleted;
    var result = await _payRepository.insertPays([pay]);
    if (result.isNotEmpty &&
        pay.chequeUuid != null &&
        pay.payMethod == Pay.chequeMethod) {
      await _payRepository.updateSyncStatus(
        pay.chequeUuid ?? "",
        SyncStatus.deleted,
        DateTime.now(),
      );
    }
    if (pay.personUuid != null) {
      if (Get.isRegistered<SupplierController>()) {
        await Get.find<SupplierController>().refreshPersonBalance(
          pay.personUuid!,
        );
      } else {
        await Get.find<SyncController>().calculateSummary(pay.personUuid!);
      }
    }
    Get.find<PersonController>().reloadPerson();
  }

  Future<bool> updateCheque(Cheque chequeTemp) async {
    chequeTemp.syncStatus = SyncStatus.pending;
    chequeTemp.updatedAt = DateTime.now();
    var result = await _payRepository.insertCheques([chequeTemp]);
    if (result.isNotEmpty && Get.isRegistered<SyncController>()) {
      final syncController = Get.find<SyncController>();
      final linkedPays = chequeTemp.pays.isNotEmpty
          ? chequeTemp.pays
          : (await _payRepository.allPays())
                .where((pay) => pay.chequeUuid == chequeTemp.uuid)
                .toList();
      for (final pay in linkedPays) {
        if (pay.personUuid != null && pay.personUuid!.isNotEmpty) {
          await syncController.calculateSummary(pay.personUuid!);
        }
      }
      unawaited(
        syncController.startSyncing(
          force: true,
          showError: false,
          manual: true,
        ),
      );
    }
    return result.isNotEmpty;
  }

  Future<List<Cheque>> chequesDueAround(
    DateTime centerDate, {
    int beforeCount = 10,
    int afterCount = 10,
    String? exceptUuid,
  }) async {
    final all = await _payRepository.allCheques();
    final center = DateTime(centerDate.year, centerDate.month, centerDate.day);
    DateTime dayOnly(DateTime value) =>
        DateTime(value.year, value.month, value.day);

    final pending = all.where((cheque) {
      if (cheque.status != Cheque.wait || cheque.pays.isEmpty) return false;
      if (exceptUuid != null && cheque.uuid == exceptUuid) return false;
      return true;
    }).toList();

    final before =
        pending
            .where((cheque) => dayOnly(cheque.dueDate).isBefore(center))
            .toList()
          ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
    final after =
        pending
            .where((cheque) => dayOnly(cheque.dueDate).isAfter(center))
            .toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final result = [
      ...before.take(beforeCount).toList().reversed,
      ...after.take(afterCount),
    ];
    return result;
  }

  loadCheques() async {
    wait = true;
    update([AppGetxId.chequeList]);
    cheques = (await _payRepository.allCheques())
        .where((cheque) => cheque.syncStatus != SyncStatus.deleted)
        .toList();
    wait = false;
    filterChequeList();
  }

  Future<bool> deleteCheque(Cheque cheque) async {
    final linkedPays = cheque.pays.isNotEmpty
        ? List<Pay>.from(cheque.pays)
        : (await _payRepository.allPays())
              .where((pay) => pay.chequeUuid == cheque.uuid)
              .toList();

    for (final pay in linkedPays) {
      await deletePay(pay);
    }

    cheque.syncStatus = SyncStatus.deleted;
    cheque.updatedAt = DateTime.now();
    final result = await _payRepository.insertCheques([cheque]);
    if (result.isEmpty) return false;

    if (Get.isRegistered<SyncController>()) {
      unawaited(
        Get.find<SyncController>().startSyncing(
          force: true,
          showError: false,
          manual: true,
        ),
      );
    }
    return true;
  }

  filterChequeList() {
    // چک‌های پاس‌نشده همیشه باید در صفحه چک‌ها قابل مشاهده باشند؛
    // فیلتر فقط برای چک‌های پاس‌شده اعمال می‌شود.
    for (final status in Cheque.statuses) {
      if (status != Cheque.passed && !chequeFilters.contains(status)) {
        chequeFilters.add(status);
      }
    }
    filteredCheques = cheques
        .where((element) => chequeFilters.contains(element.status))
        .toList();
    filteredCheques.sort((a, b) {
      final aIsWait = a.status == Cheque.wait;
      final bIsWait = b.status == Cheque.wait;

      if (aIsWait && !bIsWait) return -1; // a بیاد جلوتر
      if (!aIsWait && bIsWait) return 1; // b بیاد جلوتر

      //  مقایسه تاریخ نزولی
      return aIsWait
          ? a.dueDate.compareTo(b.dueDate)
          : b.dueDate.compareTo(a.dueDate);
    });

    update([AppGetxId.chequeList]);
  }

  checkStatus(String status) {
    if (chequeFilters.contains(status)) {
      chequeFilters.remove(status);
    } else {
      chequeFilters.add(status);
    }

    filterChequeList();
  }

  newpay() {
    selectedPay.value = Pay();
    update();
  }
}
