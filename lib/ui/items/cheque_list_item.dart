import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/theme.dart';

class ChequeListItem extends StatefulWidget {
  Cheque cheque;
  Function()? onDelete;
  Function()? onClick;

  ChequeListItem({required this.cheque, this.onDelete, this.onClick, Key? key})
    : super(key: key);

  @override
  State<ChequeListItem> createState() => _CustomerListItemState();

  static chequeStatus(
    BuildContext context,
    Cheque cheque, {
    Function()? onTap,
  }) {
    const color = AppColors.primaryColor;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.medium),
        child: Text(
          cheque.status,
          style: AppTheme.titleMedium(context)
              .copyWith(color: color, decoration: TextDecoration.underline),
        ),
      ),
    );
  }
}

class _CustomerListItemState extends State<ChequeListItem> {
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();

  @override
  Widget build(BuildContext context) {
    final Pay? pay = widget.cheque.pays.isNotEmpty
        ? widget.cheque.pays.first
        : null;
    final isReturnedCheque =
        widget.cheque.status == Cheque.returned ||
        widget.cheque.status == Cheque.emptyAccount;
    final isPassedCheque = widget.cheque.status == Cheque.passed;
    final returnStamp = widget.cheque.status == Cheque.returned
        ? 'عودت داده شد'
        : 'برگشت خورده';
    final payPerson = pay?.person?.name.trim();
    final relatedPerson = payPerson != null && payPerson.isNotEmpty
        ? payPerson
        : widget.cheque.owner.trim();
    final registrationDate = pay?.date ?? widget.cheque.createdAt;
    final hasValidDueDate = AppDate.tryJalali(widget.cheque.dueDate) != null;
    final validRegistrationDate = AppDate.tryJalali(registrationDate) != null;

    return GestureDetector(
      onLongPress: () {},
      onTap: widget.onClick,
      child: Card(
        margin: const EdgeInsets.symmetric(
          vertical: AppDimensions.medium,
          horizontal: AppDimensions.large,
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.medium),
        ),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: AppTheme.itemDecoration.copyWith(
            color:
                (pay?.type == Pay.pay
                        ? AppColors.errorLight
                        : AppColors.saveLight)
                    .withOpacity(0.1),
          ),
          padding: const EdgeInsets.all(AppDimensions.medium),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          if (widget.onDelete != null)
                            GestureDetector(
                              onTap: widget.onDelete,
                              child: const Icon(Icons.close),
                            ),
                          Text(
                            hasValidDueDate
                                ? '${AppDate.weekdayName(widget.cheque.dueDate)} ${AppDate.shortDate(widget.cheque.dueDate)}'
                                : 'تاریخ سررسید نامشخص',
                            style: AppTheme.titleSmall(context).copyWith(
                              color: AppColors.navyText,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${widget.cheque.serie ?? '-'} / ${widget.cheque.code ?? '-'}',
                          style: AppTheme.bodySmall(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.small),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.cheque.amount.toFormattedString(),
                        style: AppTheme.titleMedium(context),
                      ),
                      if (bankLogo[widget.cheque.bank] != null)
                        SizedBox(
                          width: AppDimensions.extraLarge,
                          height: AppDimensions.extraLarge,
                          child: Image.asset(
                            'images/bank/${bankLogo[widget.cheque.bank]}',
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.small),
                  if (relatedPerson.isNotEmpty)
                    Text(
                      'مربوط به: $relatedPerson',
                      style: AppTheme.bodySmall(context),
                    ),
                  if (registrationDate != null && validRegistrationDate)
                    Text(
                      'تاریخ ثبت: ${AppDate.shortDate(registrationDate)}',
                      style: AppTheme.bodySmall(context),
                    ),
                ],
              ),
              if (isReturnedCheque)
                Positioned(
                  left: AppDimensions.medium,
                  top: AppDimensions.large,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: -0.22,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.medium,
                          vertical: AppDimensions.small,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.82),
                          border: Border.all(
                            color: AppColors.errorLight,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          returnStamp,
                          style: AppTheme.bodySmall(context).copyWith(
                            color: AppColors.errorLight,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (isPassedCheque)
                Positioned(
                  left: AppDimensions.medium,
                  top: AppDimensions.large,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: -0.22,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.medium,
                          vertical: AppDimensions.small,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.82),
                          border: Border.all(
                            color: AppColors.saveLight,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          'پاس شد',
                          style: AppTheme.bodySmall(context).copyWith(
                            color: AppColors.saveLight,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static const Map<String, String> bankLogo = {
    'اقتصاد نوین': 'eghtesade-novin.png',
    'انصار': 'ansar.png',
    'آینده': 'ayandeh.png',
    'پارسیان': 'parsian.png',
    'پاسارگاد': 'pasargad.png',
    'تجارت': 'tejarat.png',
    'دی': 'day.png',
    'رفاه': 'refah.png',
    'سامان': 'saman.png',
    'سپه': 'sepah.png',
    'سرمایه': 'sarmayeh.png',
    'سینا': 'sina.png',
    'شهر': 'shahr.png',
    'صادرات': 'saderat.png',
    'کارآفرین': 'karafarin.png',
    'کشاورزی': 'keshavarzi.png',
    'گردشگری': 'gardeshgari.png',
    'مسکن': 'maskan.png',
    'ملت': 'melat.png',
    'ملی': 'melli.png',
  };
}
