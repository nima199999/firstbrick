import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/ui/items/ware_list_item.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';

class WareSearchListScreen extends StatefulWidget {
  const WareSearchListScreen({Key? key}) : super(key: key);

  @override
  _WareSearchListScreenState createState() => _WareSearchListScreenState();
}

class _WareSearchListScreenState extends State<WareSearchListScreen> {
  final _searchController = TextEditingController();
  final _wareController = Get.find<WareController>();

  @override
  void initState() {
    super.initState();
    _wareController.loadFactories();
    _searchController.addListener(() {
      _wareController.searchWare(_searchController.text);
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _searchController.dispose();
    super.dispose();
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
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
        ),
        Expanded(
          child: GetBuilder<WareController>(
            id: AppGetxId.wareSearchList,
            builder: (cont) {
              return ListView.builder(
                itemCount: cont.searchWares.value.length,
                itemBuilder: (context, index) {
                  final ware = cont.searchWares.value[index];
                  return WareListItem(ware: ware, showCategory: true);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
