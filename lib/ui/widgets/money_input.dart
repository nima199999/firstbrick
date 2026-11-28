import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class AppMoneyInput extends StatelessWidget {
  TextEditingController controller;
  TextInputAction textInputAction;
  String label;
  String hint;
  bool required;
  bool prominent;
  bool compact;
  bool bold;
  bool showSuffix;
  String counter;
  bool centerText;
  FocusNode? focusNode;
  AppMoneyInput({
    required this.controller,
    this.required = false,
    this.prominent = false,
    this.compact = false,
    this.bold = false,
    this.showSuffix = true,
    this.centerText = false,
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
      style: prominent || bold
          ? TextStyle(
              fontSize: prominent ? 19 : null,
              fontWeight: FontWeight.w800,
            )
          : null,
      textInputAction: textInputAction,
      textAlign: centerText ? TextAlign.center : TextAlign.start,
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(r'^[\d۰-۹٠-٩,،٬]*\.?[\d۰-۹٠-٩]*$'),
        ),

        TextInputFormatter.withFunction((oldValue, newValue) {
          if (newValue.text.isEmpty) return newValue;

          // حذف تمام جداکننده‌ها برای پردازش
          String cleanText = newValue.text
              .replaceAll('۰', '0')
              .replaceAll('۱', '1')
              .replaceAll('۲', '2')
              .replaceAll('۳', '3')
              .replaceAll('۴', '4')
              .replaceAll('۵', '5')
              .replaceAll('۶', '6')
              .replaceAll('۷', '7')
              .replaceAll('۸', '8')
              .replaceAll('۹', '9')
              .replaceAll('٠', '0')
              .replaceAll('١', '1')
              .replaceAll('٢', '2')
              .replaceAll('٣', '3')
              .replaceAll('٤', '4')
              .replaceAll('٥', '5')
              .replaceAll('٦', '6')
              .replaceAll('٧', '7')
              .replaceAll('٨', '8')
              .replaceAll('٩', '9')
              .replaceAll(RegExp(r'[,،٬]'), '');

          // تبدیل به عدد و فرمت‌دهی مجدد
          if (cleanText.isNotEmpty) {
            try {
              int number = int.parse(cleanText);
              String formatted = number.toFormattedString();
              return newValue.copyWith(
                text: formatted,
                selection: TextSelection.collapsed(offset: formatted.length),
              );
            } catch (e) {
              return oldValue;
            }
          }
          return newValue;
        }),
      ],
      keyboardType: TextInputType.number,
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
        floatingLabelAlignment: centerText
            ? FloatingLabelAlignment.center
            : FloatingLabelAlignment.start,
        hintText: hint,
        counter: Row(
          mainAxisAlignment: centerText
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Text(
              counter,
              style: AppTheme.labelMedium(context)
                  .copyWith(fontWeight: bold ? FontWeight.w900 : null),
            ),
          ],
        ),
        suffixText: showSuffix ? AppStrings.rial : null,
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
