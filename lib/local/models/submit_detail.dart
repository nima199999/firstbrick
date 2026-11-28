import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/submit.dart';
import 'package:khesht/local/models/ware.dart';

class SubmitDetailModel {
  final SubmitDetailData submitDetail;
  final SubmitModel? submit;
  final PersonData? supplier;
  final WareHouseData? wareHouse;
  final WareModel? ware;
  final ColorData? color;
  final List<ReturnedData> returned;

  SubmitDetailModel({
    required this.submitDetail,
    this.ware,
    this.color,
    this.submit,
    this.supplier,
    this.wareHouse,
    this.returned = const [],
  });
}
