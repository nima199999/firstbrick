import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/driver_controller.dart';
import 'package:khesht/ui/items/driver_list_item.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';

class DriverListScreen extends StatefulWidget {
  const DriverListScreen({Key? key}) : super(key: key);

  @override
  _DriverListScreenState createState() => _DriverListScreenState();
}

class _DriverListScreenState extends State<DriverListScreen> {
  final _searchController = TextEditingController();
  final _driverController = Get.find<DriverController>();

  @override
  void initState() {
    super.initState();
    _driverController.loadDrivers();
    _searchController.addListener(() {
      _driverController.filterDrivers(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
        ),
        Expanded(
          child: GetBuilder<DriverController>(
            id: AppGetxId.driversList,
            builder: (cont) {
              if (cont.filteredDrivers.isEmpty) {
                return Center(child: Text(AppStrings.customerNotFound));
              }
              return ListView.builder(
                itemCount: cont.filteredDrivers.length,
                itemBuilder: (context, index) {
                  final driver = cont.filteredDrivers[index];
                  return DriverListItem(driver: driver, simple: false);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
