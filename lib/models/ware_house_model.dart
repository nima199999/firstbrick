
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';
class WareHouse {
  static const _hiddenStockPrefix = '\n[__khesht_hidden_stock_v1__:';
  static const _hiddenStockSuffix = ']';

  String? uuid;
  String name;
  String description;
  int costs;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;
  final Set<String> hiddenStockKeys;

  List<Stock> stocks=[];

  WareHouse({
    this.uuid,
    this.name = "",
    this.description = "",
    this.costs = 0,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
    Set<String>? hiddenStockKeys,
  }) : hiddenStockKeys = Set<String>.from(hiddenStockKeys ?? const {});

  static Set<String> _hiddenKeysFromDescription(String description) {
    final start = description.lastIndexOf(_hiddenStockPrefix);
    if (start < 0) return <String>{};
    final payloadStart = start + _hiddenStockPrefix.length;
    final end = description.indexOf(_hiddenStockSuffix, payloadStart);
    if (end < 0) return <String>{};
    try {
      final decoded = jsonDecode(
        utf8.decode(
          base64Url.decode(description.substring(payloadStart, end)),
        ),
      );
      if (decoded is List) {
        return decoded
            .map((value) => value.toString())
            .where((value) => value.trim().isNotEmpty)
            .toSet();
      }
    } catch (_) {}
    return <String>{};
  }

  static String _descriptionWithoutHiddenKeys(String description) {
    final start = description.lastIndexOf(_hiddenStockPrefix);
    if (start < 0) return description;
    final payloadStart = start + _hiddenStockPrefix.length;
    final end = description.indexOf(_hiddenStockSuffix, payloadStart);
    if (end < 0) return description;
    return description.substring(0, start).trimRight();
  }

  String _encodedDescription() {
    if (hiddenStockKeys.isEmpty) return description;
    final keys = hiddenStockKeys.toList()..sort();
    final payload = base64Url.encode(utf8.encode(jsonEncode(keys)));
    return '$description$_hiddenStockPrefix$payload$_hiddenStockSuffix';
  }

  factory WareHouse.fromJson(Map<String, dynamic> json) {
    final encodedDescription = json['description']?.toString() ?? '';
    return WareHouse(
      uuid: json['uuid'],
      name: json['name'],
      description: _descriptionWithoutHiddenKeys(encodedDescription),
      costs: json['costs'],
      createdAt: json['created_at'] != null
          ? parseServerDate(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? parseServerDate(json['updated_at'])
          : null,
      syncStatus: SyncStatus.synced,
      hiddenStockKeys: _hiddenKeysFromDescription(encodedDescription),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'name': name,
      'description': _encodedDescription(),
      'costs': costs,
      'sync_status': syncStatus,
    };
  }

  static WareHouse fromData(WareHouseData data) {
    final encodedDescription = data.description;
    return WareHouse(
      uuid: data.uuid,
      name: data.name,
      description: _descriptionWithoutHiddenKeys(encodedDescription),
      costs: data.costs,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
      hiddenStockKeys: _hiddenKeysFromDescription(encodedDescription),
    );
  }

  static WareHouse fromCompanion(WareHouseCompanion companion) {
    final encodedDescription = companion.description.value;
    return WareHouse(
      uuid: companion.uuid.value,
      name: companion.name.value,
      description: _descriptionWithoutHiddenKeys(encodedDescription),
      costs: companion.costs.value,
      createdAt: companion.createdAt.value,
      updatedAt: companion.updatedAt.value,
      syncStatus: companion.syncStatus.value,
      hiddenStockKeys: _hiddenKeysFromDescription(encodedDescription),
    );
  }

  static WareHouseCompanion toCompanion(WareHouse model) {
    return WareHouseCompanion.insert(
      uuid: model.uuid ?? const Uuid().v4(),
      name: model.name,
      description: model._encodedDescription(),
      costs: model.costs,
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }
}


































