import 'dart:convert';

import 'package:khesht/local/database.dart';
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
}
