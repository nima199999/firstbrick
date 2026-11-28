import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/ware_house_stock.dart';


class WareHouseModel {
  final WareHouseData wareHouse;
  final List<WareHouseStockModel> stocks;

  WareHouseModel({required this.wareHouse, required this.stocks});
}