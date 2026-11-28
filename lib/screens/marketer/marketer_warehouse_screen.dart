import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/ui/items/ware_list_item.dart';
import 'package:khesht/utils/search_utils.dart';

class MarketerWarehouseScreen extends StatefulWidget {
  const MarketerWarehouseScreen({super.key});
  @override
  State<MarketerWarehouseScreen> createState() =>
      _MarketerWarehouseScreenState();
}

class _MarketerWarehouseScreenState extends State<MarketerWarehouseScreen> {
  final _warehouseController = Get.find<WareHouseController>();
  late final Future<List<Stock>> _stocks = _load();
  String _query = '';

  Future<List<Stock>> _load() async {
    await _warehouseController.loadWarehouseInventory();
    return _warehouseController.warehouseInventory
        .expand((warehouse) => warehouse.stocks)
        .where(_warehouseController.isWarehouseStockVisible)
        .toList();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search)),
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Stock>>(
          future: _stocks,
          builder: (context, snapshot) {
            if (snapshot.hasError)
              return const Center(
                child: Text('خواندن موجودی انبار انجام نشد.'),
              );
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            final stocks = snapshot.data!
                .where(
                  (stock) => AppSearch.matches(
                    stock.ware!.fullNameWithColor(stock.color),
                    _query,
                  ),
                )
                .toList();
            if (stocks.isEmpty)
              return const Center(
                child: Text('کالایی با موجودی مثبت وجود ندارد.'),
              );
            return ListView.builder(
              itemCount: stocks.length,
              itemBuilder: (context, index) => WareListItem(
                ware: stocks[index].ware!,
                singleColor: stocks[index].color,
                stock: stocks[index],
                showCategory: true,
              ),
            );
          },
        ),
      ),
    ],
  );
}
