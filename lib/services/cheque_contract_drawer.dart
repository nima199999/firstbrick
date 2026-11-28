import 'package:khesht/utils/platform_io.dart';
import 'package:flutter/services.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:open_file/open_file.dart';
import 'package:khesht/utils/platform_io.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ChequeContractDrawer {
  static Future<void> generateAndOpenFile(
    Person customer,
    List<Cheque> cheques,
  ) async {
    final pdf = pw.Document();
    int chequesTotalAmount = cheques.fold(
      0,
      (previousValue, element) => previousValue + element.amount,
    );
    // Load fonts (use actual font file paths)
    final titr = pw.Font.ttf(
      await rootBundle.load("fonts/titr.TTF"), // Assuming you have titr font
    );
    final nazanin = pw.Font.ttf(
      await rootBundle.load(
        "fonts/nazanin.TTF",
      ), // Assuming you have nazanin font
    );

    // Split text into lines and identify sections
    final List<pw.Widget> widgets = [];

    // Styles
    final headerStyle = pw.TextStyle(
      font: titr,
      fontSize: 40,
      fontWeight: pw.FontWeight.bold,
    );
    final bodyStyle = pw.TextStyle(
      font: nazanin, // Use nazanin or another suitable font for body text
      fontSize: 22,
    );
    final amountStyle = pw.TextStyle(font: titr, fontSize: 16);

    // Header
    widgets.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            "تاریخ: ${AppDate.shorDate(DateTime.now()).replaceAll('/', ' / ')}",
            style: amountStyle,
          ),
          pw.Text("قرارداد فروش", style: headerStyle),
          pw.Text(" ", style: headerStyle),
        ],
      ),
    );
    widgets.add(pw.SizedBox(height: 30));

    // Seller Info
    widgets.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              pw.Text(
                '.....................',
                style: amountStyle.copyWith(color: PdfColors.white),
              ),
              pw.Text("شماره همراه:", style: bodyStyle),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('', style: amountStyle),
              pw.Text("شماره ملی:", style: bodyStyle),
            ],
          ),
          pw.Row(
            children: [
              pw.Text(AppStrings.ownerName, style: amountStyle),
              pw.Text("فروشنده:", style: bodyStyle),
            ],
          ),
        ],
      ),
    );
    widgets.add(pw.SizedBox(height: 15));

    widgets.add(
      pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              " بزرگراه بعثت - پل بعثت - بلوار شهرزاد بسمت شوش دوست متر جلوتر سمت چپ سنگ فروشی پلاک ۲۴۰ تذکر مهم: )اختلاف رنگ در سنگها امری طبیعی بوده و تا ۳۰ درصد مورد توافق میباشد("
                  .trim(),
              style: amountStyle.copyWith(lineSpacing: 10),
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Text("آدرس:", style: bodyStyle),
        ],
      ),
    );
    widgets.add(pw.SizedBox(height: 25));

    widgets.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              pw.Text(customer.phone ?? '', style: amountStyle),
              pw.Text("شماره همراه:", style: bodyStyle),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('', style: amountStyle),
              pw.Text("شماره ملی:", style: bodyStyle),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('', style: amountStyle),
              pw.Text("فرزند:", style: bodyStyle),
            ],
          ),
          pw.Row(
            children: [
              pw.Text(customer.name, style: amountStyle),
              pw.Text("خریدار:", style: bodyStyle),
            ],
          ),
        ],
      ),
    );
    widgets.add(pw.SizedBox(height: 20));

    widgets.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              pw.Text(
                '.....................',
                style: amountStyle.copyWith(color: PdfColors.white),
              ),
              pw.Text("تلفن منزل:", style: bodyStyle),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('', style: amountStyle),
              pw.Text("آدرس منزل:", style: bodyStyle),
            ],
          ),
        ],
      ),
    );
    widgets.add(pw.SizedBox(height: 20));

    widgets.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              pw.Text(
                '.....................',
                style: amountStyle.copyWith(color: PdfColors.white),
              ),
              pw.Text("تلفن محل کار:", style: bodyStyle),
            ],
          ),
          pw.Row(
            children: [
              pw.Text('', style: amountStyle),
              pw.Text("آدرس محل کار:", style: bodyStyle),
            ],
          ),
        ],
      ),
    );
    widgets.add(pw.SizedBox(height: 40));

    // Body Text (This part requires careful parsing to maintain structure)
    // For simplicity, we'll add it as a block of text.
    // In a real-world scenario, you'd parse each clause and style it.
    final bodyText = """
-1	تمامی آجرهای  خریداری شده به رویت خریدار رسیده است و خریدار تایید مینماید محصولات خریداری شده دارای بازی رنگ و تا ۱۵ درصد مورد تایید ایشان میباشد.
-2	خریدار میبایست در هنگام تخلیه خود یا نماینده اش در محل پروژه  حضور داشته و بر شمارش نظارت داشته باشد. هرگونه ادعایی پس از  تخلیه  مبنی بر کیفیت یا کمیت پذیرفته نمی شود.
-3آجرهای  فروخته شده به خریدار پس از تسویه کامل و تایید حسابداری ارسال خواهد شد. در غیر اینصورت به اندازه حساب مانده از بارگیری جلوگیری خواهد شد.
-4	چک هایی که از خریدار دریافت گردیده است مورد استعلام قرار خواهد گرفت. چنانچه در وضعیتی غیر از سفید قرار داشته باشد (زرد / نارنجی / قهوه ای / قرمز) فروشنده می تواند معامله را منفسخ و محصولات  ارسال شده را به انبار برگرداند. و در صورت چنین موضوعی و عدم پذیرش خریدار، لازم است خریدار گواهی سفید بودن وضعیت حساب جاری چک مربوطه را از بانک ارائه نماید و در غیر اینصورت معامله منفسخ می باشد. همچنین هزینه حمل و نقل از حساب خریدار کسر می گردد.
-5	چنانچه یکی از چک های واگذار شده از سوی خریدار با عدم وصولی مواجه شود و توسط بانک برگشت شود، تاریخ مابقی چک ها بروز شده و معامله بطور کامل منفسخ و فروشنده می تواند تمامی محصولات ارسال شده را به انبار خودش منتقل نماید. همچنین در اینصورت 10 درصد از مبلغ معامله به عنوان ضرر و زیان از خریدار کسر و مابقی مسترد خواهد شد.
۶ - تمامی کالاهای خریداری شده تا وصول آخرین چک و تسویه حساب کامل امانت نزد خریدار میباشند.
۷- چنانچه خریدار به هر علتی بخواهد معامله را فسخ نماید قبل از بارگیری ۱۰ درصد و بعد از بارگیری ۲۰ درصد از مبلغ کل خرید بعلاوه کرایه حمل و بارگیری دوطرفه کسر و مابقی مسترد خواهد شد.
۸- خریدار متعهد میشود تمامی چکها را بنام فروشنده در سامانه بانک ثبت نماید و رسید مربوطه را به فروشنده تحویل نماید.
۹- این قرار داد براساس صورتحساب ضمیمه تنظیم و تمامی مفاد آن مورد تایید خریدار میباشد و با امضا این برگه تایید مینماید تمامی اقلام صورتحساب را تحویل گرفته است و در صورت نقض هر کدام از مفاد این قرارداد فروشنده میتواند تمام قرارداد را منفسخ نماید. همچنین چکهای دریافتی از سوی خریدار بشرح زیر میباشد.
    """;
    widgets.add(
      pw.Align(
        alignment: pw.Alignment.topRight,
        child: pw.Text(
          bodyText.trim(),
          style: bodyStyle.copyWith(lineSpacing: 15),
        ),
      ),
    );
    widgets.add(pw.SizedBox(height: 20));

    // Table
    widgets.add(
      pw.Align(
        alignment: pw.Alignment.topRight,
        child: pw.Table(
          columnWidths: {
            0: const pw.FlexColumnWidth(2), // تاریخ
            1: const pw.FlexColumnWidth(2), // شماره / سری
            2: const pw.FlexColumnWidth(1.5), // صیاد
            3: const pw.FlexColumnWidth(1.5), // بانک
            4: const pw.FlexColumnWidth(1.5), // کد شعبه
            5: const pw.FlexColumnWidth(2), // مبلغ ( ریال )
          },
          border: pw.TableBorder.all(color: PdfColors.black),
          children: [
            pw.TableRow(
              children: [
                pw.Text(
                  'مبلغ ) ریال (',
                  style: bodyStyle,
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'کد شعبه',
                  style: bodyStyle,
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'بانک',
                  style: bodyStyle,
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'شماره / سری',
                  style: bodyStyle,
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'صیاد',
                  style: bodyStyle,
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'تاریخ سررسید',
                  style: bodyStyle,
                  textAlign: pw.TextAlign.center,
                ),
              ],
            ),
            ...List.generate(
              cheques.length,
              (index) => pw.TableRow(
                children: [
                  pw.Padding(
                    padding: pw.EdgeInsets.symmetric(vertical: 8),
                    child: pw.Text(
                      cheques[index].amount.toFormattedString(),
                      style: amountStyle,
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.Padding(
                    padding: pw.EdgeInsets.symmetric(vertical: 8),
                    child: pw.Text(
                      cheques[index].bankCode?.toString() ?? '',
                      style: amountStyle,
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.Padding(
                    padding: pw.EdgeInsets.symmetric(vertical: 8),
                    child: pw.Text(
                      cheques[index].bank ?? '',
                      style: amountStyle,
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.Padding(
                    padding: pw.EdgeInsets.symmetric(vertical: 8),
                    child: pw.Text(
                      cheques[index].serie ?? '',
                      style: amountStyle,
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.Padding(
                    padding: pw.EdgeInsets.symmetric(vertical: 8),
                    child: pw.Text(
                      cheques[index].sayad ?? '',
                      style: amountStyle,
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.Padding(
                    padding: pw.EdgeInsets.symmetric(vertical: 8),
                    child: pw.Text(
                      AppDate.shorDate(cheques[index].date)
                          .replaceAll('/', ' / '),
                      style: amountStyle,
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    widgets.add(pw.SizedBox(height: 20));

    widgets.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.Text(35200000.toFormattedString() + ' ریال  ', style: amountStyle),
          pw.Text(
            " چک با مشخصات ثبت شده در این قرارداد و مانده ",
            style: bodyStyle,
          ),
          pw.Text(cheques.length.toString() + ' فقره  ', style: amountStyle),
          pw.Text("در ", style: bodyStyle),
          pw.Text(
            chequesTotalAmount.toFormattedString() + ' ریال  ',
            style: amountStyle,
          ),
          pw.Text("تأیید مینمایم مبلغ  ", style: bodyStyle),
          pw.Text(
            '.............................',
            style: amountStyle.copyWith(color: PdfColors.white),
          ),
          pw.Text("اینجانب", style: bodyStyle),
        ],
      ),
    );
    widgets.add(pw.SizedBox(height: 10));

    widgets.add(
      pw.Text(
        "نقدی بدهکار میباشم که عندالمطالبه از سوی فروشنده باید بپردازم. و مسئولیت وصول تمامی چک ها را می پذیرم.",
        style: bodyStyle,
      ),
    );

    widgets.add(pw.SizedBox(height: 30));

    // Signature area
    widgets.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text("امضاء خریدار", style: bodyStyle),
              pw.SizedBox(height: 40), // Space for signature
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text("امضاء فروشنده", style: bodyStyle),
              pw.SizedBox(height: 40), // Space for signature
            ],
          ),
        ],
      ),
    );

    // Add all widgets to the PDF page
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(1050, 1485, marginAll: 20),
        build: (context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            crossAxisAlignment:
                pw.CrossAxisAlignment.end, // Align content to the right
            children: widgets,
          ),
        ),
      ),
    );

    // Save and open the PDF
    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/contract_sale.pdf");
    await file.writeAsBytes(await pdf.save());
    await OpenFile.open(file.path);
  }
}
