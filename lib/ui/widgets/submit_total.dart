import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class SubmitTotalWidget extends StatelessWidget {
  final InvoiceController _invoiceController = Get.find();
  final VoidCallback? onNext;
  final String buttonText;

  SubmitTotalWidget({
    this.onNext,
    this.buttonText = AppStrings.continueT,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceController>(
      id: AppGetxId.invoiceSubmitTotalBox,
      builder: (cont) {
        Map<String, double> totals = _invoiceController.totalCurrentSubmit();
        if (totals.values.any((element) => element > 0)) {
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(AppDimensions.medium),
                decoration: AppTheme.itemDecoration,
                child: Column(
                  children: [
                    // ردیف مجموع
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.large,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: totals.entries
                            .map(
                              (e) => AmountItem(title: e.key, amount: e.value),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.medium),
                    InkWell(
                      onTap: onNext,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.small,
                          horizontal: AppDimensions.extraLarge,
                        ),
                        alignment: Alignment.center,
                        decoration: AppTheme.bottomRound,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              buttonText,
                              style: AppTheme.titleMedium(context),
                            ),
                            const SizedBox(width: AppDimensions.medium),
                            const Icon(Icons.arrow_forward_ios_rounded),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        } else {
          return Container();
        }
      },
    );
  }
}
