import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/ware.dart';

class WareHouseStockModel {
  final WareHouseStockData wareHouseStock;
  final WareModel ware;
  final ColorData? color;

  WareHouseStockModel({
    required this.wareHouseStock,
    required this.ware,
    required this.color,
  });
}
