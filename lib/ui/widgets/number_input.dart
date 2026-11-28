import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/dimensions.dart';

class AppNumberInput extends StatelessWidget {
  TextEditingController controller;
  TextInputAction textInputAction;
  String label;
  String hint;
  String counter;
  String? suffix;
  bool required;
  bool prominent;
  bool prominentCounter;
  bool compact;
  bool bold;
  bool enabled;
  int? decimalDigits;
  FocusNode? focusNode;
  String? Function(String? value)? validation;
  bool centerText;
  AppNumberInput({
    required this.controller,
    this.required = false,
    this.prominent = false,
    this.prominentCounter = false,
    this.compact = false,
    this.bold = false,
    this.enabled = true,
    this.decimalDigits,
    this.focusNode,
    this.centerText = false,
    this.validation,
    this.label = "",
    this.suffix,
    this.hint = "",
    this.counter = "",
    this.textInputAction = TextInputAction.next,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final digitPattern = r'[\d۰-۹٠-٩]';
    final decimalPattern = decimalDigits == null
        ? '^$digitPattern*\\.?$digitPattern*\$'
        : '^$digitPattern*\\.?$digitPattern{0,$decimalDigits}\$';

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      style: prominent || bold
          ? TextStyle(
              fontSize: prominent ? 19 : null,
              fontWeight: FontWeight.w800,
            )
          : null,
      textInputAction: textInputAction,
      textAlign: centerText ? TextAlign.center : TextAlign.start,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(decimalPattern)),
      ],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onTap: () {
        controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: controller.text.length,
        );
      },
      decoration: InputDecoration(
        labelText: label,
        labelStyle: prominent
            ? const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)
            : AppTheme.labelMedium(context)
                  .copyWith(fontWeight: bold ? FontWeight.w900 : null),
        floatingLabelStyle: prominent
            ? const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)
            : bold
            ? AppTheme.labelMedium(context)
                  .copyWith(fontWeight: FontWeight.w900)
            : null,
        filled: prominent,
        fillColor: prominent ? const Color(0xFFF8FAFC) : null,
        contentPadding: prominent
            ? EdgeInsets.symmetric(horizontal: 16, vertical: compact ? 6 : 18)
            : null,
        enabledBorder: prominent
            ? OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFD6DCE5),
                  width: 1.4,
                ),
              )
            : null,
        focusedBorder: prominent
            ? OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primaryColor,
                  width: 2,
                ),
              )
            : null,
        hintText: hint,
        floatingLabelAlignment: centerText
            ? FloatingLabelAlignment.center
            : FloatingLabelAlignment.start,
        counter: Text(
          counter,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          textAlign: centerText ? TextAlign.center : TextAlign.start,
          style: AppTheme.labelMedium(context).copyWith(
            fontSize: prominentCounter ? 14 : null,
            fontWeight: prominentCounter || bold ? FontWeight.w900 : null,
            color: prominentCounter ? AppColors.textPrimary : null,
          ),
        ),
        suffixText: suffix,
      ),

      validator: required
          ? (value) {
              if ((value == null || value.isEmpty)) {
                return "${AppStrings.enterField} $label";
              }
              return null;
            }
          : validation,
    );
  }
}
