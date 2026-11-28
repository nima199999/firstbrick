
import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

class Bank {
  String? uuid;
  String name;
  String sender;
  String balanceKey;
  String accountNumber;
  int balance;
  DateTime? balanceDate;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;
  

  Bank({
    this.uuid,
    this.name='',
    this.sender='',
    this.balanceKey='',
    this.accountNumber='',
    this.balance=0,
    this.balanceDate,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  

  //<editor-fold desc="توابع کمکی">

  // تبدیل تیبل به مدل
  static Bank fromData(BankData bankData) {
    return Bank(
      uuid: bankData.uuid,
      name: bankData.name,
      sender: bankData.sender,
      balanceKey: bankData.balanceKey,
      accountNumber: bankData.accountNumber,
      balance: bankData.balance,
      balanceDate: bankData.balanceDate,
      createdAt: bankData.createdAt,
      updatedAt: bankData.updatedAt,
      syncStatus: bankData.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Bank fromCompanion(BankCompanion bankData) {
    return Bank(
      uuid: bankData.uuid.value,
      name: bankData.name.value,
      sender: bankData.sender.value,
      balanceKey: bankData.balanceKey.value,
      accountNumber: bankData.accountNumber.value,
      balance: bankData.balance.value,
      balanceDate: bankData.balanceDate.value,
      createdAt: bankData.createdAt.value,
      updatedAt: bankData.updatedAt.value,
      syncStatus: bankData.syncStatus.value,
    );
  }

  // تبدیل مدل به تیبل
  static BankCompanion toCompanion(Bank bank) {
    return BankCompanion.insert(
      uuid: bank.uuid ?? const Uuid().v4(),
        name: bank.name,
        sender: bank.sender,
        balanceKey: bank.balanceKey,
        accountNumber: Value(bank.accountNumber),
        balance: Value(bank.balance),
        balanceDate: Value(bank.balanceDate),
        createdAt: Value(bank.createdAt),
        updatedAt: Value(bank.updatedAt),
        syncStatus: Value(bank.syncStatus),
    );
  }

  factory Bank.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) => value == null
        ? null
        : DateTime.tryParse(value.toString());

    return Bank(
      uuid: json['uuid']?.toString(),
      name: json['name']?.toString() ?? '',
      sender: json['sender']?.toString() ?? '',
      accountNumber: json['account_number']?.toString() ??
          json['accountNumber']?.toString() ?? '',
      balanceKey: json['balance_key']?.toString() ??
          json['balanceKey']?.toString() ?? '',
      balance: int.tryParse(json['balance']?.toString() ?? '') ?? 0,
      balanceDate: parseDate(json['balance_date'] ?? json['balanceDate']),
      createdAt: parseDate(json['created_at'] ?? json['createdAt']),
      updatedAt: parseDate(json['updated_at'] ?? json['updatedAt']),
      syncStatus: SyncStatus.synced,
    );
  }

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'name': name,
        'sender': sender,
        'account_number': accountNumber,
        'balance_key': balanceKey,
        'balance': balance,
        'balance_date': balanceDate?.toIso8601String(),
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'sync_status': syncStatus,
      };

//</editor-fold>
}
