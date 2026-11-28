import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/dialogs/ware_house_dialogs.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';

class WareHouseListScreen extends StatefulWidget {
  const WareHouseListScreen({Key? key}) : super(key: key);

  @override
  _WareHouseListScreenState createState() => _WareHouseListScreenState();
}

class _WareHouseListScreenState extends State<WareHouseListScreen>
    with TickerProviderStateMixin {
  final _wareHouseController = Get.find<WareHouseController>();
  final _mainController = Get.find<MainController>();
  bool _showWarehouseAddresses = false;
  double _pullDistance = 0;

  @override
  void initState() {
    // TODO: implement initState
    _wareHouseController.loadWareHouses();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WareHouseController>(
      id: AppGetxId.wareHouseList,
      builder: (cont) {
        final brickWarehouses = cont.wareHouses
            .where(WareHouseController.isActiveWarehouse)
            .take(1)
            .toList();
        return Column(
          children: [
            _warehouseAddressesDrawer(cont.wareHouses),
            Expanded(
              child: ListView(
                children: List.generate(
                  brickWarehouses.length,
                  (index) => ListTile(
                    onTap: () {
                      _wareHouseController.selectWareHouse(
                        brickWarehouses[index],
                      );
                      _mainController.to(ScreenNames.wareHouse);
                    },
                    trailing: const Icon(Icons.arrow_forward_ios_rounded),
                    title: Text(brickWarehouses[index].name),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _warehouseAddressesDrawer(List<WareHouse> warehouses) {
    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() => _showWarehouseAddresses = !_showWarehouseAddresses);
          },
          onVerticalDragUpdate: (details) {
            if (details.delta.dy <= 0 && !_showWarehouseAddresses) return;
            setState(() {
              _pullDistance = (_pullDistance + details.delta.dy)
                  .clamp(0, 72)
                  .toDouble();
              if (_pullDistance >= 36) _showWarehouseAddresses = true;
            });
          },
          onVerticalDragEnd: (_) {
            setState(() {
              if (!_showWarehouseAddresses && _pullDistance >= 20) {
                _showWarehouseAddresses = true;
              }
              _pullDistance = 0;
            });
          },
          child: SizedBox(
            height: 28,
            child: Center(
              child: AnimatedRotation(
                turns: _showWarehouseAddresses ? 0.5 : 0,
                duration: const Duration(milliseconds: 180),
                child: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: _showWarehouseAddresses
              ? ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: Card(
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    elevation: 5,
                    shadowColor: const Color(0x44000000),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(
                        color: Color(0xFF263238),
                        width: 1.2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: warehouses.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final warehouse = warehouses[index];
                        final address = warehouse.description.trim();
                        return InkWell(
                          onTap: () => _editWarehouseAddress(warehouse),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  warehouse.name,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  address.isNotEmpty
                                      ? address
                                      : 'آدرس ثبت نشده است',
                                  softWrap: true,
                                  textAlign: TextAlign.right,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  void _editWarehouseAddress(WareHouse warehouse) {
    WareHouseDialogs.addWareHouse(
      context,
      wareHouse: warehouse,
      then: _wareHouseController.addWareHouse,
    );
  }
}
