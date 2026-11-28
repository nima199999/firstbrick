import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/widgets/driver_name.dart';
import 'package:khesht/ui/widgets/money_input.dart';
import 'package:khesht/ui/widgets/number_input.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/responsive.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class WareWidget extends StatefulWidget {
  Ware ware;
  double currentQty;
  double maxQty;
  String overFlowError;
  int price;
  bool showPrice;
  bool simpleEdit;
  Function(double qty, int price, double overFlow) onChange;

  WareWidget({
    required this.ware,
    required this.onChange,
    this.price = 0,
    this.currentQty = 0,
    this.maxQty = 0,
    this.showPrice = true,
    this.simpleEdit = false,
    this.overFlowError = '',
    Key? key,
  }) : super(key: key);

  @override
  State<WareWidget> createState() => _WareWidgetState();
}

class _WareWidgetState extends State<WareWidget> {
  final qtyController = TextEditingController();
  final priceController = TextEditingController();

  double qtyResult = 0;
  double submitOverFlow = 0.0;
  String selectedUnit = "";

  int tempPrice = 0;
  double tempQty = 0;

  List<String> selectableUnits = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.currentQty > 0) {
      qtyController.text = widget.currentQty.toFormattedString();
    }
    if (widget.price > 0) {
      priceController.text = widget.price.toFormattedString();
    }
    // واحد اصلی کالا به‌صورت پیش‌فرض استفاده می‌شود و انتخاب واحد در فرم
    // نمایش داده نمی‌شود.
    selectableUnits = const [];
    selectedUnit = widget.ware.unit;

    qtyController.addListener(() {
      calculateSubmitQty(qtyController.text, priceController.text);
    });
    priceController.addListener(() {
      calculateSubmitQty(qtyController.text, priceController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //تعداد
        if (widget.simpleEdit)
          AppNumberInput(
            controller: qtyController,
            label: AppStrings.qty,
            required: true,
            prominent: true,
            compact: true,
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppNumberInput(
                controller: qtyController,
                label: AppStrings.qty,
                required: true,
                prominent: true,
                prominentCounter: true,
                compact: true,
                counter: widget.ware.qtyString(qtyResult, includePack: false),
              ),
              if (selectableUnits.isNotEmpty) ...[
                const SizedBox(height: AppDimensions.small),
                Row(
                  children: List.generate(
                    selectableUnits.length,
                    (index) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.verySmall,
                        ),
                        child: InkWell(
                          onTap: () => calculateSubmitQty(
                            qtyController.text,
                            priceController.text,
                            unit: selectableUnits[index],
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: Chip(
                              backgroundColor:
                                  selectedUnit == selectableUnits[index]
                                  ? AppColors.primaryColor
                                  : AppColors.itemLight,
                              label: Center(
                                child: Text(selectableUnits[index]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),

        if (!widget.simpleEdit) const SizedBox(height: AppDimensions.medium),

        if (!widget.simpleEdit && submitOverFlow >= 0)
          Text(
            '${AppStrings.remain} : ${submitOverFlow.toFormattedString()}',
            style: AppTheme.bodySmall(context),
          )
        else if (!widget.simpleEdit)
          Text(widget.overFlowError, style: AppTheme.error(context)),

        if (!widget.simpleEdit && tempQty > 0)
          Padding(
            padding: const EdgeInsets.only(top: AppDimensions.small),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AmountItem(title: widget.ware.unit, amount: tempQty),
                AmountItem(
                  title: AppStrings.totalWeight,
                  amount: tempQty * (widget.ware.unitWeight ?? 0),
                ),
              ],
            ),
          ),

        //قیمت
        if (widget.showPrice)
          Container(
            child: AppMoneyInput(
              controller: priceController,
              label: AppStrings.price,
              required: true,
              prominent: true,
            ),
          ),
      ],
    );
  }

  calculateSubmitQty(String qty, String price, {String? unit}) {
    // Quantities loaded from an existing supplier purchase are formatted
    // (for example, "1,000"). Parse the formatted value so changing only
    // the price still updates the historical submit-detail row.
    var q = qty.toDoubleFromFormatted();

    //تعداد در حالت ساده، مستقیماً برحسب واحد اصلی کالا ثبت می‌شود.
    if (widget.simpleEdit) {
      submitOverFlow = widget.maxQty - q;
      if (q > 0 && submitOverFlow >= 0) {
        tempQty = q;
        tempPrice = price.toIntFromFormatted();
        widget.onChange(tempQty, tempPrice, submitOverFlow);
      }
      setState(() {});
      return;
    }

    //انتخاب واحد
    if (unit != null) {
      selectedUnit = unit;
    }

    //ثبت قیمت و تعداد
    if (selectedUnit.isNotEmpty) {
      //محاسبه تعداد بر حسب یکای انتخابی (بسته ، متر ...)
      qtyResult = widget.ware.qtyByPack(selectedUnit, q);
      var p = price.toIntFromFormatted();

      submitOverFlow = widget.maxQty - qtyResult;

      if (submitOverFlow >= 0) {
        tempQty = qtyResult;
        tempPrice = p;
      } else {
        tempQty = 0;
        tempPrice = 0;
      }
    }

    widget.onChange(tempQty, tempPrice, submitOverFlow);

    setState(() {});
  }
}
