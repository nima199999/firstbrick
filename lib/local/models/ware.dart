import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/category.dart';
import 'package:khesht/local/models/invoice_detail.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';


class WareModel {
  final WareData ware;
  final CategoryModel category;

  WareModel({required this.category, required this.ware});
}