import 'package:uuid/uuid.dart';
import 'package:khesht/utils/server_date.dart';

class PendingWarehouseOrderItem {
  final String wareUuid;
  final String wareName;
  final String categoryName;
  final String factoryName;
  final String unit;
  final double qty;
  final int buyPrice;
  final double unitWeight;
  final int? numberPerPack;
  final double? numberPerMeter;
  final String? colorUuid;
  final String? colorName;

  const PendingWarehouseOrderItem({
    required this.wareUuid,
    required this.wareName,
    required this.categoryName,
    required this.factoryName,
    required this.unit,
    required this.qty,
    required this.buyPrice,
    required this.unitWeight,
    this.numberPerPack,
    this.numberPerMeter,
    this.colorUuid,
    this.colorName,
  });

  String get displayName => colorName?.trim().isNotEmpty == true
      ? '$wareName (${colorName!.trim()})'
      : wareName;

  PendingWarehouseOrderItem copyWith({double? qty}) {
    return PendingWarehouseOrderItem(
      wareUuid: wareUuid,
      wareName: wareName,
      categoryName: categoryName,
      factoryName: factoryName,
      unit: unit,
      qty: qty ?? this.qty,
      buyPrice: buyPrice,
      unitWeight: unitWeight,
      numberPerPack: numberPerPack,
      numberPerMeter: numberPerMeter,
      colorUuid: colorUuid,
      colorName: colorName,
    );
  }

  Map<String, dynamic> toJson() => {
    'wareUuid': wareUuid,
    'wareName': wareName,
    'categoryName': categoryName,
    'factoryName': factoryName,
    'unit': unit,
    'qty': qty,
    'buyPrice': buyPrice,
    'unitWeight': unitWeight,
    'numberPerPack': numberPerPack,
    'numberPerMeter': numberPerMeter,
    'colorUuid': colorUuid,
    'colorName': colorName,
  };

  factory PendingWarehouseOrderItem.fromJson(Map<String, dynamic> json) {
    return PendingWarehouseOrderItem(
      wareUuid: json['wareUuid']?.toString() ?? '',
      wareName: json['wareName']?.toString() ?? '',
      categoryName: json['categoryName']?.toString() ?? '',
      factoryName: json['factoryName']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      qty: double.tryParse(json['qty'].toString()) ?? 0,
      buyPrice: int.tryParse(json['buyPrice'].toString()) ?? 0,
      unitWeight: double.tryParse(json['unitWeight'].toString()) ?? 0,
      numberPerPack: int.tryParse(json['numberPerPack'].toString()),
      numberPerMeter: double.tryParse(json['numberPerMeter'].toString()),
      colorUuid: json['colorUuid']?.toString(),
      colorName: json['colorName']?.toString(),
    );
  }
}

class PendingWarehouseOrder {
  final String id;
  final DateTime createdAt;
  final String warehouseUuid;
  final String warehouseName;
  final String supplierUuid;
  final String supplierName;
  final String supplierPhone;
  final List<String> recipientPhones;
  final String? driverUuid;
  final String? driverName;
  final String? driverPhone;
  final Map<String, String> factoryAddresses;
  final Map<String, String> selectedFactoryAddresses;
  final List<PendingWarehouseOrderItem> items;

  PendingWarehouseOrder({
    String? id,
    DateTime? createdAt,
    required this.warehouseUuid,
    required this.warehouseName,
    required this.supplierUuid,
    required this.supplierName,
    required this.supplierPhone,
    required this.recipientPhones,
    this.driverUuid,
    this.driverName,
    this.driverPhone,
    this.factoryAddresses = const {},
    this.selectedFactoryAddresses = const {},
    required this.items,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'warehouseUuid': warehouseUuid,
    'warehouseName': warehouseName,
    'supplierUuid': supplierUuid,
    'supplierName': supplierName,
    'supplierPhone': supplierPhone,
    'recipientPhones': recipientPhones,
    'driverUuid': driverUuid,
    'driverName': driverName,
    'driverPhone': driverPhone,
    'factoryAddresses': factoryAddresses,
    'selectedFactoryAddresses': selectedFactoryAddresses,
    'items': items.map((item) => item.toJson()).toList(),
  };

  factory PendingWarehouseOrder.fromJson(Map<String, dynamic> json) {
    return PendingWarehouseOrder(
      id: json['id']?.toString(),
      createdAt: parseServerDate(json['createdAt']),
      warehouseUuid: json['warehouseUuid']?.toString() ?? '',
      warehouseName: json['warehouseName']?.toString() ?? '',
      supplierUuid: json['supplierUuid']?.toString() ?? '',
      supplierName: json['supplierName']?.toString() ?? '',
      supplierPhone: json['supplierPhone']?.toString() ?? '',
      recipientPhones: (json['recipientPhones'] as List? ?? [])
          .map((phone) => phone.toString())
          .toList(),
      driverUuid: json['driverUuid']?.toString(),
      driverName: json['driverName']?.toString(),
      driverPhone: json['driverPhone']?.toString(),
      factoryAddresses: (json['factoryAddresses'] as Map? ?? {}).map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      ),
      selectedFactoryAddresses: (json['selectedFactoryAddresses'] as Map? ?? {})
          .map((key, value) => MapEntry(key.toString(), value.toString())),
      items: (json['items'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => PendingWarehouseOrderItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }

  PendingWarehouseOrder copyWith({
    String? driverUuid,
    String? driverName,
    String? driverPhone,
    Map<String, String>? factoryAddresses,
    Map<String, String>? selectedFactoryAddresses,
    List<PendingWarehouseOrderItem>? items,
    bool replaceDriver = false,
  }) {
    return PendingWarehouseOrder(
      id: id,
      createdAt: createdAt,
      warehouseUuid: warehouseUuid,
      warehouseName: warehouseName,
      supplierUuid: supplierUuid,
      supplierName: supplierName,
      supplierPhone: supplierPhone,
      recipientPhones: recipientPhones,
      driverUuid: replaceDriver ? driverUuid : driverUuid ?? this.driverUuid,
      driverName: replaceDriver ? driverName : driverName ?? this.driverName,
      driverPhone: replaceDriver
          ? driverPhone
          : driverPhone ?? this.driverPhone,
      factoryAddresses: factoryAddresses ?? this.factoryAddresses,
      selectedFactoryAddresses:
          selectedFactoryAddresses ?? this.selectedFactoryAddresses,
      items: items ?? this.items,
    );
  }
}
