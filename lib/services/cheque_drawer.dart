import 'package:khesht/utils/platform_io.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:open_file/open_file.dart';
import 'package:khesht/utils/platform_io.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shamsi_date/shamsi_date.dart';

import 'dart:ui' as ui;

class ChequeDrawer {
  Future<String> drawCheque(BuildContext context, List<Cheque> cheques) async {
    final pdf = pw.Document();

    final yekan = pw.Font.ttf(await rootBundle.load("fonts/yekan.TTF"));

    final titr = pw.Font.ttf(await rootBundle.load("fonts/titr.TTF"));

    for (final cheque in cheques) {
      final date = Jalali.fromDateTime(cheque.dueDate);
      final shortDate =
          "${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}";

      double r = 29.17;
      double h = -500;
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(2970, 2100),
          build: (context) {
            return pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Transform.rotate(
                angle: 0,
                child: pw.Stack(
                  children: [
                    drawCurrencySprite(shortDate, 1170 + h, 8 * r, yekan),

                    pw.Positioned(
                      right: 10 * r,
                      top: 1240 + h,
                      child: pw.Text(
                        "${numberToPersianWords(date.day)} ${AppStrings.months[date.month - 1]} ${numberToPersianWords(date.year)}",
                        style: pw.TextStyle(font: titr, fontSize: 35),
                      ),
                    ),

                    pw.Positioned(
                      right: 12 * r,
                      top: 1350 + h,
                      child: pw.Text(
                        "${numberToPersianWords(cheque.amount)} ***",
                        style: pw.TextStyle(font: titr, fontSize: 50),
                      ),
                    ),

                    pw.Positioned(
                      right: 5 * r,
                      top: 1480 + h,
                      child: pw.Text(
                        cheque.receiver ?? '',
                        style: pw.TextStyle(font: yekan, fontSize: 50),
                      ),
                    ),

                    pw.Positioned(
                      right: 33 * r,
                      top: 1480 + h,
                      child: pw.Text(
                        cheque.receiverCode ?? '',
                        style: pw.TextStyle(font: yekan, fontSize: 50),
                      ),
                    ),

                    drawCurrencySprite(
                      cheque.amount.toString(),
                      1650 + h,
                      34 * r,
                      yekan,
                    ),

                    pw.Positioned(
                      right: 40 * r,
                      top: 1580 + h,
                      child: pw.Text(
                        formatNumber(cheque.amount),
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 40,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    /// ذخیره فایل
    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/cheques.pdf");

    await file.writeAsBytes(await pdf.save());

    await OpenFile.open(file.path);

    return file.path;
  }

  pw.Widget drawCurrencySprite(
    String value,
    double top,
    double right,
    pw.Font font,
  ) {
    final digits = value.split('');

    return pw.Positioned(
      top: top,
      right: right,
      child: pw.Row(
        children: digits.map((d) {
          return pw.Container(
            width: 40,
            alignment: pw.Alignment.center,
            child: pw.Text(d, style: pw.TextStyle(font: font, fontSize: 50)),
          );
        }).toList(),
      ),
    );
  }

  String formatNumber(int number) {
    final s = number.toString();
    final reg = RegExp(r'\B(?=(\d{3})+(?!\d))');
    return s.replaceAllMapped(reg, (match) => ',');
  }

  String numberToPersianWords(int number) {
    if (number == 0) return "صفر";

    final ones = [
      "",
      "یک",
      "دو",
      "سه",
      "چهار",
      "پنج",
      "شش",
      "هفت",
      "هشت",
      "نه",
    ];

    final teens = [
      "ده",
      "یازده",
      "دوازده",
      "سیزده",
      "چهارده",
      "پانزده",
      "شانزده",
      "هفده",
      "هجده",
      "نوزده",
    ];

    final tens = [
      "",
      "",
      "بیست",
      "سی",
      "چهل",
      "پنجاه",
      "شصت",
      "هفتاد",
      "هشتاد",
      "نود",
    ];

    final hundreds = [
      "",
      "صد",
      "دویست",
      "سیصد",
      "چهارصد",
      "پانصد",
      "ششصد",
      "هفتصد",
      "هشتصد",
      "نهصد",
    ];

    final scales = ["", "هزار", "میلیون", "میلیارد", "تریلیون"];

    String threeDigitsToWords(int n) {
      List<String> parts = [];

      int h = n ~/ 100;
      int t = (n % 100) ~/ 10;
      int o = n % 10;

      if (h > 0) {
        parts.add(hundreds[h]);
      }

      if (t == 1) {
        parts.add(teens[o]);
      } else {
        if (t > 1) parts.add(tens[t]);
        if (o > 0) parts.add(ones[o]);
      }

      return parts.join(" و ");
    }

    List<String> result = [];
    int scaleIndex = 0;

    while (number > 0) {
      int chunk = number % 1000;

      if (chunk != 0) {
        String words = threeDigitsToWords(chunk);

        if (scales[scaleIndex].isNotEmpty) {
          words += " ${scales[scaleIndex]}";
        }

        result.insert(0, words);
      }

      number ~/= 1000;
      scaleIndex++;
    }

    return result.join(" و ");
  }

  Future<String> drawContract(
    BuildContext context,
    List<Cheque> cheques,
  ) async {
    final pdf = pw.Document();

    final yekan = pw.Font.ttf(await rootBundle.load("fonts/yekan.TTF"));

    final titr = pw.Font.ttf(await rootBundle.load("fonts/titr.TTF"));

    for (final cheque in cheques) {
      final date = Jalali.fromDateTime(cheque.dueDate);
      final shortDate =
          "${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}";

      double r = 29.17;
      double h = -500;
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(1050, 1485, marginAll: 20),
          build: (context) {
            return pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        "تاریخ: ${AppDate.shorDate(DateTime.now()).replaceAll('/', ' / ')}",
                        style: pw.TextStyle(font: titr, fontSize: 25),
                      ),
                      pw.Text(
                        "قرارداد فروش",
                        style: pw.TextStyle(font: titr, fontSize: 45),
                      ),
                      pw.Text(
                        "   ",
                        style: pw.TextStyle(font: titr, fontSize: 45),
                      ),
                    ],
                  ),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _amountWithTitle('فروشنده', 'فروشنده', yekan),
                      _amountWithTitle('فروشنده', 'فروشنده', yekan),
                      _amountWithTitle('فروشنده', 'فروشنده', yekan),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    /// ذخیره فایل
    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/cheques.pdf");

    await file.writeAsBytes(await pdf.save());

    await OpenFile.open(file.path);

    return file.path;
  }

  _amountWithTitle(String title, String amount, pw.Font font) {
    return pw.Row(
      children: [
        pw.Text(amount, style: pw.TextStyle(font: font, fontSize: 20)),
        pw.Text(
          title,
          style: pw.TextStyle(
            font: font,
            fontWeight: pw.FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ],
    );
  }
}
