import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

class Stock {

  WareHouse? wareHouse;
  Ware? ware;
  Color? color;
  double qty;
  int? purchasePrice;


  Stock({
    this.wareHouse,
    this.ware,
    this.color,
    this.qty=0,
    this.purchasePrice,
  });



}
