import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/submit_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/supplier_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/invoice_detail_list_item.dart';
import 'package:khesht/ui/items/submit_detail_list_item.dart';
import 'package:khesht/ui/widgets/submit_total.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class ConfirmSubmitScreen extends StatefulWidget {
  const ConfirmSubmitScreen({Key? key}) : super(key: key);

  @override
  _ConfirmSubmitScreenState createState() => _ConfirmSubmitScreenState();
}

class _ConfirmSubmitScreenState extends State<ConfirmSubmitScreen> {
  final WareController _wareController = Get.find();
  final SupplierController _supplierController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _detailsList(),
        SubmitTotalWidget(
          buttonText: AppStrings.submit,
          onNext: () => _invoiceController
              .saveSubmit()
              .then((v) => _mainController.to(ScreenNames.invoice, forgetList: [
                    ScreenNames.suppliers,
                    ScreenNames.drivers,
                    ScreenNames.confirmSubmit,
                    ScreenNames.submitDetailSelect
                  ])),
        )
      ],
    );
  }

  _detailsList() {
    return Expanded(
      child: GetBuilder<InvoiceController>(
          id: AppGetxId.invoiceDetailList,
          builder: (cont) {
            return ListView(
              children: List.generate(
                  cont.submitDetails().length,
                  (index) => Padding(
                        padding: EdgeInsets.only(
                            bottom: index == cont.details.length - 1
                                ? AppDimensions.bottomList
                                : 0),
                        child: SubmitDetailListItem(
                          index: index,
                          detail: cont.submitDetails()[index],
                          onClick: () {},
                        ),
                      )),
            );
          }),
    );
  }
}
