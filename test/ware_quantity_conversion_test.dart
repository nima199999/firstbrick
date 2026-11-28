import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/strings.dart';

void main() {
  test('square-meter input is converted to enough complete packs', () {
    final ware = Ware(unit: 'عدد', numberPerMeter: 15, numberPerPack: 10);

    expect(ware.qtyByPack(AppStrings.meter, 1), 20);
    expect(ware.qtyByPack(AppStrings.meter, 1.5), 30);
    expect(ware.qtyByPack(AppStrings.pack, 2), 20);

    final areaWare = Ware(
      unit: 'متر مربع',
      numberPerMeter: 73,
      numberPerPack: 7,
    );
    expect(areaWare.qtyByPack(areaWare.unit, 1), 77);
  });

  test('meter input keeps decimal base quantity when packs are not used', () {
    final ware = Ware(unit: 'عدد', numberPerMeter: 2.5);

    expect(ware.qtyByPack(AppStrings.meter, 1.2), 3.0);
  });
}
