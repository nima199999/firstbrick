import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/platform_io.dart';

class SupplierPaymentExtraRow {
  const SupplierPaymentExtraRow({this.label = '', this.value = ''});

  final String label;
  final String value;

  factory SupplierPaymentExtraRow.fromJson(Map<String, dynamic> json) {
    return SupplierPaymentExtraRow(
      label: json['label']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }

  Map<String, String> toJson() => {
        'label': label.trim(),
        'value': value.trim(),
      };
}

class SupplierPaymentInfo {
  const SupplierPaymentInfo({
    this.fullNameLabel = '',
    this.cardNumberLabel = 'شماره کارت',
    this.shebaNumberLabel = 'شماره شبا',
    this.nationalIdLabel = 'شماره ملی',
    this.cardNumber = '',
    this.shebaNumber = '',
    this.nationalId = '',
    this.fullName = '',
    this.extraRows = const [],
  });

  final String cardNumber;
  final String shebaNumber;
  final String nationalId;
  final String fullName;
  final String fullNameLabel;
  final String cardNumberLabel;
  final String shebaNumberLabel;
  final String nationalIdLabel;
  final List<SupplierPaymentExtraRow> extraRows;

  factory SupplierPaymentInfo.fromJson(Map<String, dynamic> json) {
    final extraRows = json['extraRows'] is List
        ? (json['extraRows'] as List)
              .whereType<Map>()
              .map((row) => SupplierPaymentExtraRow.fromJson(
                    Map<String, dynamic>.from(row),
                  ))
              .toList()
        : const <SupplierPaymentExtraRow>[];
    return SupplierPaymentInfo(
      fullNameLabel: json['fullNameLabel']?.toString() ?? '',
      cardNumberLabel: json['cardNumberLabel']?.toString() ?? 'شماره کارت',
      shebaNumberLabel: json['shebaNumberLabel']?.toString() ?? 'شماره شبا',
      nationalIdLabel: json['nationalIdLabel']?.toString() ?? 'شماره ملی',
      cardNumber: json['cardNumber']?.toString() ?? '',
      shebaNumber: json['shebaNumber']?.toString() ?? '',
      nationalId: json['nationalId']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      extraRows: extraRows,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullNameLabel': fullNameLabel.trim(),
        'cardNumberLabel': cardNumberLabel.trim(),
        'shebaNumberLabel': shebaNumberLabel.trim(),
        'nationalIdLabel': nationalIdLabel.trim(),
        'cardNumber': cardNumber.trim(),
        'shebaNumber': shebaNumber.trim(),
        'nationalId': nationalId.trim(),
        'fullName': fullName.trim(),
        'extraRows': extraRows.map((row) => row.toJson()).toList(),
      };
}

class SupplierPaymentInfoService {
  static AppDatabase? _database;
  static const _legacyFileName = 'supplier_payment_info.json';

  static void bindDatabase(AppDatabase database) {
    _database = database;
  }

  static Future<SupplierPaymentInfo> load(String supplierUuid) async {
    final database = _database;
    if (database == null) return const SupplierPaymentInfo();
    final rows = await database.customSelect(
      'SELECT * FROM supplier_payment_info WHERE supplier_uuid = ?',
      variables: [Variable<String>(supplierUuid)],
    ).get();
    if (rows.isEmpty) {
      final legacy = await _loadLegacy(supplierUuid);
      if (legacy != null) {
        await save(supplierUuid, legacy);
        return legacy;
      }
      return const SupplierPaymentInfo();
    }
    final row = rows.single;
    final extraRows = (jsonDecode(row.read<String>('extra_rows')) as List)
        .whereType<Map>()
        .map(
          (item) => SupplierPaymentExtraRow.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
    return SupplierPaymentInfo(
      fullNameLabel: row.read<String>('full_name_label'),
      cardNumberLabel: row.read<String>('card_number_label'),
      shebaNumberLabel: row.read<String>('sheba_number_label'),
      nationalIdLabel: row.read<String>('national_id_label'),
      cardNumber: row.read<String>('card_number'),
      shebaNumber: row.read<String>('sheba_number'),
      nationalId: row.read<String>('national_id'),
      fullName: row.read<String>('full_name'),
      extraRows: extraRows,
    );
  }

  static Future<SupplierPaymentInfo?> _loadLegacy(String supplierUuid) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_legacyFileName');
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map || decoded[supplierUuid] is! Map) return null;
      return SupplierPaymentInfo.fromJson(
        Map<String, dynamic>.from(decoded[supplierUuid] as Map),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(
    String supplierUuid,
    SupplierPaymentInfo info,
  ) async {
    final database = _database;
    if (database == null) return;
    await database.customStatement(
      '''INSERT INTO supplier_payment_info
      (supplier_uuid, full_name_label, card_number_label, sheba_number_label,
       national_id_label, card_number, sheba_number, national_id, full_name,
       extra_rows)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(supplier_uuid) DO UPDATE SET
        full_name_label = excluded.full_name_label,
        card_number_label = excluded.card_number_label,
        sheba_number_label = excluded.sheba_number_label,
        national_id_label = excluded.national_id_label,
        card_number = excluded.card_number,
        sheba_number = excluded.sheba_number,
        national_id = excluded.national_id,
        full_name = excluded.full_name,
        extra_rows = excluded.extra_rows''',
      [
        supplierUuid,
        info.fullNameLabel.trim(),
        info.cardNumberLabel.trim(),
        info.shebaNumberLabel.trim(),
        info.nationalIdLabel.trim(),
        info.cardNumber.trim(),
        info.shebaNumber.trim(),
        info.nationalId.trim(),
        info.fullName.trim(),
        jsonEncode(info.extraRows.map((row) => row.toJson()).toList()),
      ],
    );
  }
}
