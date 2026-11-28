import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/utils/constants.dart';

class WareCatalogHeader extends StatelessWidget {
  const WareCatalogHeader({
    super.key,
    this.showCategory = false,
    this.showWarehouseNavigation = true,
  });

  final bool showCategory;
  final bool showWarehouseNavigation;

  Widget _selection(
    BuildContext context,
    String text, {
    required VoidCallback onTap,
  }) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFF222222), width: 1.5),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
          child: Center(
            child: Text(text, style: const TextStyle(fontSize: 21)),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ware = Get.find<WareController>();
    final main = Get.find<MainController>();
    return Column(
      children: [
        if (showWarehouseNavigation)
          InkWell(
            onTap: () => main.to(ScreenNames.wareHouses),
            child: Container(
              height: 82,
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              decoration: BoxDecoration(
                color: const Color(0xFFD6EFFA),
                borderRadius: BorderRadius.circular(5),
              ),
              alignment: Alignment.center,
              child: const Text('انبارها', style: TextStyle(fontSize: 22)),
            ),
          ),
        if (main.selectedScreen.value != ScreenNames.factories)
          _selection(context, ware.selectedFactory.name, onTap: main.goBack),
        if (showCategory)
          _selection(context, ware.selectedCategory.name, onTap: main.goBack),
      ],
    );
  }
}
