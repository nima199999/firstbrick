import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:uuid/uuid.dart';

class Ware {
  String? uuid;
  String name;
  String categoryUuid;
  String unit;
  double? unitWeight;
  int? numberPerPack;
  double? numberPerMeter;
  int? buyPrice;
  int? salePrice;
  DateTime? salePriceUpdatedAt;
  double? factoryDiscount;
  double? length;
  double? width;
  double? thickness;
  bool isService;
  bool isActive;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  //تعداد در فاکتور
  double qty = 0;

  //رنگ انتخابی در فاکتور
  CategoryColor? selectedCategoryColor;
  Map<CategoryColor, double> selectedColors = {};

  bool get isSquareMeterUnit {
    final normalized = unit.replaceAll(' ', '').replaceAll('\u200c', '');
    return normalized.contains('مترمربع');
  }

  List<String> selectableUnits() {
    List<String> result = [unit];
    if ((numberPerPack ?? 0) > 0) {
      result.add(AppStrings.pack);
    }
    if ((numberPerMeter ?? 0) > 0) {
      result.add(AppStrings.meter);
    }
    return result;
  }

  Category? category;

  Ware({
    this.uuid,
    this.name = "",
    this.categoryUuid = "",
    this.unit = "",
    this.unitWeight,
    this.numberPerPack,
    this.numberPerMeter,
    this.buyPrice,
    this.salePrice,
    this.salePriceUpdatedAt,
    this.factoryDiscount,
    this.length,
    this.width,
    this.thickness,
    this.isService = false,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  factory Ware.fromJson(Map<String, dynamic> json) {
    return Ware(
      uuid: json['uuid'],
      name: json['name'],
      categoryUuid: json['category_uuid'],
      unit: json['unit'],
      unitWeight: double.tryParse(json['unit_weight'].toString()) ?? 0,
      numberPerPack: json['number_per_pack'],
      numberPerMeter: double.tryParse(json['number_per_meter'].toString()) ?? 0,
      buyPrice: json['buy_price'],
      salePrice: json['sale_price'],
      salePriceUpdatedAt: DateTime.tryParse(
        json['sale_price_updated_at']?.toString() ?? '',
      ),
      factoryDiscount:
          double.tryParse(json['factory_discount'].toString()) ?? 0,
      length: double.tryParse(json['length'].toString()) ?? 0,
      width: double.tryParse(json['width'].toString()) ?? 0,
      thickness: double.tryParse(json['thickness'].toString()) ?? 0,
      isService: json['is_service'] == 1,
      isActive: json['is_active'] == 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      syncStatus: SyncStatus.synced,
    );
  }

  String get fullName => "${category?.fullName ?? ""} $name";

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'name': name,
      'category_uuid': categoryUuid,
      'unit': unit,
      'unit_weight': unitWeight,
      'number_per_pack': numberPerPack,
      'number_per_meter': numberPerMeter,
      'buy_price': buyPrice,
      'sale_price': salePrice,
      'factory_discount': factoryDiscount,
      'length': length,
      'width': width,
      'thickness': thickness,
      'is_service': isService ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'sync_status': syncStatus,
    };
  }

  static Ware fromData(WareData data) {
    return Ware(
      uuid: data.uuid,
      name: data.name,
      categoryUuid: data.categoryUuid,
      unit: data.unit,
      unitWeight: data.unitWeight,
      numberPerPack: data.numberPerPack,
      numberPerMeter: data.numberPerMeter,
      buyPrice: data.buyPrice,
      salePrice: data.salePrice,
      salePriceUpdatedAt: data.salePriceUpdatedAt,
      factoryDiscount: data.factoryDiscount,
      length: data.length,
      width: data.width,
      thickness: data.thickness,
      isService: data.isService,
      isActive: data.isActive,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
    );
  }

  static Ware fromCompanion(WareCompanion companion) {
    return Ware(
      uuid: companion.uuid.value,
      name: companion.name.value,
      categoryUuid: companion.categoryUuid.value,
      unit: companion.unit.value,
      unitWeight: companion.unitWeight.value,
      numberPerPack: companion.numberPerPack.value,
      numberPerMeter: companion.numberPerMeter.value,
      buyPrice: companion.buyPrice.value,
      salePrice: companion.salePrice.value,
      salePriceUpdatedAt: companion.salePriceUpdatedAt.value,
      factoryDiscount: companion.factoryDiscount.value,
      length: companion.length.value,
      width: companion.width.value,
      thickness: companion.thickness.value,
      isService: companion.isService.value,
      isActive: companion.isActive.value,
      createdAt: companion.createdAt.value,
      updatedAt: companion.updatedAt.value,
      syncStatus: companion.syncStatus.value,
    );
  }

  static WareCompanion toCompanion(Ware model) {
    return WareCompanion.insert(
      uuid: model.uuid ?? const Uuid().v4(),
      name: model.name,
      categoryUuid: model.categoryUuid,
      unit: model.unit,
      unitWeight: Value(model.unitWeight),
      numberPerPack: Value(model.numberPerPack),
      numberPerMeter: Value(model.numberPerMeter),
      buyPrice: Value(model.buyPrice),
      salePrice: Value(model.salePrice),
      salePriceUpdatedAt: Value(model.salePriceUpdatedAt),
      factoryDiscount: Value(model.factoryDiscount),
      length: Value(model.length),
      width: Value(model.width),
      thickness: Value(model.thickness),
      isService: model.isService,
      isActive: model.isActive,
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }

  double qtyByPack(String selectedUnit, double q) {
    final perPack = numberPerPack ?? 0;

    double roundUpToPack(double quantity) {
      if (perPack <= 0) return quantity;
      return (quantity / perPack).ceil() * perPack.toDouble();
    }

    double qtyResult = 0;
    // برای کالاهایی که واحد اصلی آن‌ها مترمربع است، مقدار ورودی باید ابتدا
    // با ضریب تعداد در هر مترمربع به تعداد پایه تبدیل شود.
    if (selectedUnit == unit) {
      final baseQuantity = isSquareMeterUnit && (numberPerMeter ?? 0) > 0
          ? q * numberPerMeter!
          : q;
      return roundUpToPack(baseQuantity);
    }

    //تعداد بر حسب بسته در صورتی که تعداد در بسته غیرصفر باشد
    if (selectedUnit == AppStrings.pack && perPack > 0) {
      qtyResult = q * perPack;
    }

    //تعداد بر حسب متر در صورتی که تعداد در متر غیرصفر باشد
    if (selectedUnit == AppStrings.meter && (numberPerMeter ?? 0) > 0) {
      qty = q * numberPerMeter!;

      // ابتدا مترمربع به تعداد واقعی کالا تبدیل می‌شود، سپس برای بسته کامل
      // رو به بالا گرد می‌شود تا مقدار فاکتور از مقدار مترمربع کمتر نشود.
      qtyResult = roundUpToPack(qty);
    }

    return qtyResult == 0 ? q : qtyResult;
  }

  String qtyString(double qtyResult, {bool includePack = true}) {
    if (qtyResult == 0) {
      return "";
    }
    String result = "${qtyResult.toFormattedString()} $unit";
    if (includePack && (numberPerPack ?? 0) > 0) {
      result +=
          "\n(${(qtyResult ~/ numberPerPack!).toFormattedString()} ${AppStrings.pack})";
    }
    return result;
  }

  String fullNameWithColor(Color? color) {
    String result = fullName;
    if (color?.displayName.isNotEmpty == true) {
      result += ' ${color!.displayName}';
    }
    return result;
  }

  String nameWithCategoryWithColor(Color? color) {
    String result = "${category?.name ?? ""} $name";
    if (color?.displayName.isNotEmpty == true) {
      result += ' ${color!.displayName}';
    }
    return result;
  }

  String nameWithColor(Color? color) {
    String result = name;
    if (color?.displayName.isNotEmpty == true) {
      result += ' ${color!.displayName}';
    }
    return result;
  }
}
