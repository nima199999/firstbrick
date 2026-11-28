import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/responsive.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

class CarPlate extends StatelessWidget {
  final TextEditingController leftNumberController = TextEditingController();
  final TextEditingController middleNumberController = TextEditingController();
  final TextEditingController cityCodeController = TextEditingController();

  final FocusNode leftFocus = FocusNode();
  final FocusNode middleFocus = FocusNode();
  final FocusNode cityFocus = FocusNode();
  Function(String plate) onChange;

  final List<String> persianLetters = ['الف', 'ب', 'ج', 'د', 'س', 'ص', 'ط', 'ق', 'ل', 'م', 'ن', 'و', 'ه', 'ی'];
  final ValueNotifier<String> selectedLetter = ValueNotifier<String>('ب');

  CarPlate({required this.onChange,super.key}){
    leftNumberController.addListener(() {
      String plate='${leftNumberController.text}${selectedLetter.value}${middleNumberController.text}ایران${cityCodeController.text}';
      onChange(plate);
    });
    middleNumberController.addListener(() {
      String plate='${leftNumberController.text}${selectedLetter.value}${middleNumberController.text}ایران${cityCodeController.text}';
      onChange(plate);
    });
    cityCodeController.addListener(() {
      String plate='${leftNumberController.text}${selectedLetter.value}${middleNumberController.text}ایران${cityCodeController.text}';
      onChange(plate);
    });
    selectedLetter.addListener(() {
      String plate='${leftNumberController.text}${selectedLetter.value}${middleNumberController.text}ایران${cityCodeController.text}';
      onChange(plate);
    });
  }



  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("شماره پلاک خودرو:", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumberField(
                controller: cityCodeController,
                hint: "##",
                label: "ایران",
                width: 60,
                focusNode: cityFocus,
                inputAction: TextInputAction.done,
              ),
              _buildNumberField(
                controller: middleNumberController,
                hint: "456",
                width: 60,
                focusNode: middleFocus,
                inputAction: TextInputAction.next,
                nextFocus: cityFocus,
              ),
              ValueListenableBuilder(
                valueListenable: selectedLetter,
                builder: (_, value, __) => DropdownButton<String>(
                  value: value?.toString(),
                  underline: const SizedBox(),
                  items: persianLetters
                      .map((letter) => DropdownMenuItem(value: letter, child: Text(letter)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) selectedLetter.value = val;
                  },
                ),
              ),
              _buildNumberField(
                controller: leftNumberController,
                hint: "21",
                width: 40,
                focusNode: leftFocus,
                inputAction: TextInputAction.next,
                nextFocus: middleFocus,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String hint,
    double width = 40,
    String? label,
    FocusNode? focusNode,
    TextInputAction inputAction = TextInputAction.done,
    FocusNode? nextFocus,
  }) {
    return SizedBox(
      width: width,
      child: Focus(
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          textInputAction: inputAction,
          onSubmitted: (_) {
            if (nextFocus != null) {
              FocusScope.of(focusNode!.context!).requestFocus(nextFocus);
            }
          },
          textAlign: TextAlign.center,
          maxLength: hint.length,
          decoration: InputDecoration(
            labelText: label,
            counterText: '',
            hintText: hint,
            border: const OutlineInputBorder(),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
          ),
          onTap: () {
            controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length);
          },
        ),
      ),
    );
  }
}





