import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/bank_model.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/platform_io.dart';

class StatementBankInfo {
  final String cardNumber;
  final String shebaNumber;
  final String bankName;

  const StatementBankInfo({
    this.cardNumber = '',
    this.shebaNumber = '',
    this.bankName = '',
  });

  bool get isConfigured =>
      cardNumber.trim().isNotEmpty &&
      shebaNumber.trim().isNotEmpty &&
      bankName.trim().isNotEmpty;

  factory StatementBankInfo.fromJson(Map<String, dynamic> json) {
    return StatementBankInfo(
      cardNumber: json['cardNumber']?.toString().trim() ?? '',
      shebaNumber:
          json['shebaNumber']?.toString().trim() ??
          json['accountNumber']?.toString().trim() ??
          '',
      bankName: json['bankName']?.toString().trim() ?? '',
    );
  }

  Map<String, String> toJson() => {
    'cardNumber': cardNumber.trim(),
    'shebaNumber': shebaNumber.trim(),
    'bankName': bankName.trim(),
  };
}

class StatementBankSettings {
  static const _fileName = 'statement_bank_info.json';
  static const StatementBankInfo _empty = StatementBankInfo();
  static StatementBankInfo _value = _empty;
  static Future<void>? _loadFuture;
  static AppDatabase? _database;

  static void bindDatabase(AppDatabase database) {
    _database = database;
    _loadFuture = null;
  }

  static StatementBankInfo get value => _value;

  static Future<void> ensureLoaded() {
    return _loadFuture ??= _load();
  }

  static Future<void> _load() async {
    final database = _database;
    if (database != null) {
      try {
        final serverRows = await database
            .customSelect(
              '''
              SELECT name, account_number, balance_key
              FROM bank
              WHERE uuid = ? AND sync_status NOT IN ('deleted', 'deleted_synced')
              ''',
              variables: [Variable<String>(AppConstants.statementBankUuid)],
            )
            .get();
        if (serverRows.isNotEmpty) {
          final row = serverRows.first;
          final stored = StatementBankInfo(
            cardNumber: row.read<String>('account_number').trim(),
            shebaNumber: row.read<String>('balance_key').trim(),
            bankName: row.read<String>('name').trim(),
          );
          if (stored.cardNumber.isNotEmpty ||
              stored.shebaNumber.isNotEmpty ||
              stored.bankName.isNotEmpty) {
            _value = stored;
            await _saveToDatabase(database, stored);
            return;
          }
        }
        final rows = await database
            .customSelect(
              '''
              SELECT card_number, sheba_number, bank_name
              FROM statement_bank_settings
              WHERE id = 1
              ''',
            )
            .get();
        if (rows.isNotEmpty) {
          final row = rows.first;
          final stored = StatementBankInfo(
            cardNumber: row.read<String>('card_number').trim(),
            shebaNumber: row.read<String>('sheba_number').trim(),
            bankName: row.read<String>('bank_name').trim(),
          );
          if (stored.cardNumber.isNotEmpty ||
              stored.shebaNumber.isNotEmpty ||
              stored.bankName.isNotEmpty) {
            _value = stored;
            return;
          }
        }
      } catch (_) {}
    }

    StatementBankInfo? legacyValue;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_fileName');
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map) {
        legacyValue = StatementBankInfo.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }
    } catch (_) {
      legacyValue = null;
    }

    if (legacyValue != null) {
      _value = legacyValue!;
      if (database != null) {
        await _saveToDatabase(database, _value);
      }
    }
  }

  static Future<void> save(StatementBankInfo value) async {
    await ensureLoaded();
    _value = value;
    final database = _database;
    if (database != null) {
      await _saveToDatabase(database, value);
      await _saveToServerBank(database, value);
    }
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$_fileName');
    await file.writeAsString(jsonEncode(value.toJson()), flush: true);
  }

  static Future<void> _saveToDatabase(
    AppDatabase database,
    StatementBankInfo value,
  ) async {
    await database.customStatement(
      '''
      INSERT INTO statement_bank_settings
        (id, card_number, sheba_number, bank_name)
      VALUES (1, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        card_number = excluded.card_number,
        sheba_number = excluded.sheba_number,
        bank_name = excluded.bank_name
      ''',
      [value.cardNumber.trim(), value.shebaNumber.trim(), value.bankName.trim()],
    );
  }

  static Future<void> _saveToServerBank(
    AppDatabase database,
    StatementBankInfo value,
  ) async {
    final now = DateTime.now();
    await database.customStatement(
      '''
      INSERT INTO bank
        (uuid, name, sender, balance_key, account_number, balance,
         balance_date, created_at, updated_at, sync_status)
      VALUES (?, ?, ?, ?, ?, 0, NULL, ?, ?, 'pending')
      ON CONFLICT(uuid) DO UPDATE SET
        name = excluded.name,
        sender = excluded.sender,
        balance_key = excluded.balance_key,
        account_number = excluded.account_number,
        updated_at = excluded.updated_at,
        sync_status = 'pending'
      ''',
      [
        AppConstants.statementBankUuid,
        value.bankName.trim(),
        'statement_bank',
        value.shebaNumber.trim(),
        value.cardNumber.trim(),
        now,
        now,
      ],
    );
  }

  static Future<void> applyServerBank(Bank bank) async {
    if (bank.uuid != AppConstants.statementBankUuid) return;
    final value = StatementBankInfo(
      cardNumber: bank.accountNumber,
      shebaNumber: bank.balanceKey,
      bankName: bank.name,
    );
    _value = value;
    final database = _database;
    if (database != null) await _saveToDatabase(database, value);
  }
}
