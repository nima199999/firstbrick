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

class AppNormalInput extends StatelessWidget {
  TextEditingController controller;
  TextInputAction textInputAction;
  String label;
  String hint;
  String counter;
  bool required;
  bool centerText;
  bool bold;
  FocusNode? focusNode;
  AppNormalInput({
    required this.controller,
    this.required = false,
    this.centerText = false,
    this.bold = false,
    this.focusNode,
    this.label = "",
    this.hint = "",
    this.counter = "",
    this.textInputAction = TextInputAction.next,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      style: bold ? const TextStyle(fontWeight: FontWeight.w800) : null,
      textInputAction: textInputAction,
      textAlign: centerText ? TextAlign.center : TextAlign.start,
      onTap: () {
        controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: controller.text.length,
        );
      },
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTheme.labelMedium(context)
            .copyWith(fontWeight: bold ? FontWeight.w900 : null),
        floatingLabelStyle: bold
            ? AppTheme.labelMedium(context)
                  .copyWith(fontWeight: FontWeight.w900)
            : null,
        hintText: hint,
        floatingLabelAlignment: centerText
            ? FloatingLabelAlignment.center
            : FloatingLabelAlignment.start,
      ),
      validator: required
          ? (value) {
              if (value == null || value.isEmpty) {
                return "$label ${AppStrings.enterField}";
              }
              return null;
            }
          : null,
    );
  }
}
