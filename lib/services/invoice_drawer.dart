import 'dart:ui' as ui;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/submit_number.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:open_file/open_file.dart';
import 'package:khesht/utils/platform_io.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:khesht/utils/platform_io.dart';

bool _isDonyayeAjrSupplier(String? name) {
  final normalized = (name ?? '')
      .trim()
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('آ', 'ا')
      .replaceAll(RegExp(r'[\s‌_-]+'), '');
  return normalized.contains('دنیایاجر');
}

String _cleanInvoiceProjectTitle(String value) {
  final clean = value.trim();
  if (RegExp(r'^invoice[-_ ]*contact[-_ ]*only$', caseSensitive: false)
      .hasMatch(clean)) {
    return '';
  }
  return clean
      .replaceFirst(
        RegExp(
          r'^(?:invoice[-_ ]*contact[-_ ]*only|project|proj|عنوان پروژه|پروژه)\s*[:：-]\s*',
          caseSensitive: false,
        ),
        '',
      )
      .trim();
}

class InvoiceDrawer {
  static const int _a5LandscapeWidth = 2480;
  static const int _a5LandscapeHeight = 1748;
  static const int _invoiceDescriptionMaxChars = 38;

  // شرح کالا باید در همان ارتفاع ثابت سطر باقی بماند تا روی ردیف بعدی
  // نیفتد و چیدمان فاکتور چاپی به‌هم نریزد.
  static String _singleLineDescription(String value) {
    final text = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.length <= _invoiceDescriptionMaxChars) return text;
    return '${text.substring(0, _invoiceDescriptionMaxChars - 3)}...';
  }

  static Future<String> drawTextOnImage(
    Invoice invoice,
    Person person, {
    bool openFile = true,
    bool forPrint = true,
    bool optimizedForUpload = false,
    bool allowMultiPagePdf = true,
  }) async {
    // لود تصویر از assets
    final imageData = await rootBundle.load(
      'images/factor${person.organization}.jpg',
    );
    final imageBytes = imageData.buffer.asUint8List();
    final uiImage = await decodeImageFromList(imageBytes);

    // قالب جدید فاکتور مشتریان سازمان «دنیای آجر تهران» عمودی است و
    // مختصات جداگانه‌ای از قالب‌های قدیمی افقی دارد.
    if (person.organization == 0) {
      if (allowMultiPagePdf &&
          !optimizedForUpload &&
          invoice.details.length > 8) {
        return _drawPortraitCustomerInvoicePdf(
          invoice,
          person,
          uiImage,
          openFile: openFile,
        );
      }
      return _drawPortraitCustomerInvoice(
        invoice,
        person,
        uiImage,
        openFile: openFile,
        optimizedForUpload: optimizedForUpload,
      );
    }

    // خروجی با نسبت کاغذ A5 افقی و وضوح مناسب چاپ ساخته می‌شود.
    final recorder = ui.PictureRecorder();
    // The upload copy is intentionally smaller than the print/share copy:
    // keep text readable on a phone while reducing transfer time and size.
    final renderScale = optimizedForUpload ? 0.48 : 1.0;
    final outputWidth = (_a5LandscapeWidth * renderScale).round();
    final outputHeight = (_a5LandscapeHeight * renderScale).round();
    final canvas = Canvas(
      recorder,
      ui.Rect.fromLTWH(0, 0, outputWidth.toDouble(), outputHeight.toDouble()),
    );
    final scale = (_a5LandscapeWidth / uiImage.width) * renderScale;
    canvas.scale(scale);

    // کشیدن عکس به عنوان پس‌زمینه
    canvas.drawImage(
      uiImage,
      Offset.zero,
      Paint()..filterQuality = ui.FilterQuality.high,
    );
    _moveLengthColumnBoundary(canvas, uiImage);

    // تعریف فونت سفارشی
    final style1 = ui.TextStyle(
      color: Colors.black,
      fontSize: 25,
      fontWeight: FontWeight.w900,
      fontFamily: 'iransans', // فونت باید در pubspec.yaml ثبت شده باشه
    );
    final style2 = ui.TextStyle(
      color: Colors.black,
      fontSize: 25,
      fontFamily: 'yekan', // فونت باید در pubspec.yaml ثبت شده باشه
    );
    final style3 = ui.TextStyle(
      color: Colors.black,
      fontSize: 18,
      fontFamily: 'iransans', // فونت باید در pubspec.yaml ثبت شده باشه
    );
    final projectStyle = ui.TextStyle(
      color: Colors.black,
      fontSize: 24,
      fontWeight: FontWeight.w700,
      fontFamily: 'iransans',
    );
    final projectAddressStyle = ui.TextStyle(
      color: Colors.black,
      fontSize: 16,
      fontFamily: 'iransans',
    );
    final style4 = ui.TextStyle(
      color: Colors.black,
      fontSize: 40,
      fontFamily: 'yekan', // فونت باید در pubspec.yaml ثبت شده باشه
    );
    final style5 = ui.TextStyle(
      color: Colors.black,
      fontSize: 14,
      fontFamily: 'iransans', // فونت باید در pubspec.yaml ثبت شده باشه
    );
    final showInvoiceAddress = invoice.details.any(
      (detail) => detail.submits.any(
        (submit) => _isDonyayeAjrSupplier(submit.supplier?.name),
      ),
    );
    Address? invoiceAddress;
    if (showInvoiceAddress) {
      invoiceAddress = invoice.address != null &&
              isCustomerOwnedAddress(invoice.address!)
          ? invoice.address
          : null;
      if (invoiceAddress == null && invoice.addressUuid?.isNotEmpty == true) {
        for (final address in person.addresses) {
          if (address.uuid == invoice.addressUuid &&
              isCustomerOwnedAddress(address)) {
            invoiceAddress = address;
            break;
          }
        }
      }
    }

    canvas.drawParagraph(
      _d(uiImage.width.toDouble(), style2, invoice.id.toString()),
      Offset(-1055, 30),
    ); // کد فاکتور
    canvas.drawParagraph(
      _d(uiImage.width.toDouble(), style2, AppDate.shortDate(invoice.date)),
      Offset(-1055, 85),
    ); // تاریخ
    final headerPaint = Paint()..color = const Color(0xFFFFFBE8);
    final headerBorder = Paint()
      ..color = const Color(0xFF777777)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRect(const ui.Rect.fromLTWH(18, 170, 1770, 95), headerPaint);
    canvas.drawRect(const ui.Rect.fromLTWH(18, 170, 1770, 95), headerBorder);
    canvas.drawParagraph(
      _d(uiImage.width.toDouble(), style3, 'نام مشتری:'),
      const Offset(-20, 190),
    ); // برچسب نام مشتری
    canvas.drawParagraph(
      _d(uiImage.width.toDouble(), style1, person.name),
      const Offset(-170, 192),
    ); // نام مشتری
    if (showInvoiceAddress) {
      final project = _cleanInvoiceProjectTitle(
        invoiceAddress?.tag ?? '',
      );
      final address = (invoiceAddress?.address ?? '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      final addressPreview = address.length > 62
          ? '${address.substring(0, 62)}…'
          : address;
      final projectLine = project.isEmpty ? 'پروژه: -' : 'پروژه: $project';
      canvas.drawParagraph(
        _d(650, projectStyle, projectLine),
        const Offset(0, 187),
      );
      if (addressPreview.isNotEmpty) {
        canvas.drawParagraph(
          _d(650, projectAddressStyle, 'آدرس: $addressPreview'),
          const Offset(0, 225),
        );
      }
      canvas.drawParagraph(
        _d(
          uiImage.width.toDouble() - 520,
          style3,
          (invoiceAddress?.address ?? ''),
        ),
        const Offset(440, 680),
      ); // آدرس
    }
    canvas.drawParagraph(
      _d(uiImage.width.toDouble(), style4, invoice.total.toFormattedString()),
      Offset(-945, 775),
    ); // جمع کل

    for (int i = 0; i < invoice.details.length; i++) {
      var d = invoice.details[i];
      final ware = d.ware;
      final groupName = ware != null && WareController.isMiscellaneousWare(ware)
          ? ''
          : ware?.category?.name.trim() ?? '';
      final itemName = ware?.nameWithColor(d.color) ?? '';
      final numberPerPack = ware?.numberPerPack ?? 0;
      final packText = numberPerPack > 0
          ? '${(d.qty ~/ numberPerPack).toFormattedString()} ${AppStrings.pack} ${numberPerPack.toFormattedString()} تایی'
          : '';
      final baseDescription = [
        groupName,
        if (itemName.isNotEmpty) itemName,
      ].where((part) => part.isNotEmpty).join(' - ');
      final descriptionWithPack = packText.isEmpty
          ? baseDescription
          : '$baseDescription ($packText)';
      // اگر تعداد بسته و «تایی» در عرض شرح جا نشد، کل این بخش حذف شود؛
      // فقط در صورت نیاز خود نام کالا کوتاه و سه‌نقطه‌دار می‌شود.
      final name = descriptionWithPack.length <= _invoiceDescriptionMaxChars
          ? descriptionWithPack
          : _singleLineDescription(baseDescription);
      final rowNumberLeft = uiImage.width.toDouble() - 55;
      // فقط ستون «طول» کمی باریک‌تر شده تا فضای بیشتری به شرح کالا برسد؛
      // ستون‌های «عرض» و «ضخامت» بدون تغییر باقی می‌مانند.
      final descriptionLeft = uiImage.width.toDouble() - 380;
      const descriptionWidth = 322.0;
      final lengthLeft = uiImage.width.toDouble() - 455;
      const lengthWidth = 75.0;
      final widthLeft = uiImage.width.toDouble() - 500;
      const widthColumnWidth = 45.0;
      final thicknessLeft = uiImage.width.toDouble() - 545;
      const thicknessWidth = 45.0;
      final quantityLeft = uiImage.width.toDouble() - 700;
      const quantityWidth = 110.0;
      final unitLeft = uiImage.width.toDouble() - 770;
      const unitWidth = 70.0;
      final priceLeft = uiImage.width.toDouble() - 932;
      const priceWidth = 162.0;
      final totalLeft = uiImage.width.toDouble() - 1268;
      const totalWidth = 336.0;
      final description = _singleLineDescription(name);
      double row = 360 + i * 36;

      // تمام مقادیر جدول کالا باید وسط‌چین باشند. نام مشتری و پروژه
      // عمداً با تنظیم پیش‌فرض راست‌چین در بخش سربرگ رسم می‌شوند.
      canvas.drawParagraph(
        _centeredCell(40, style2, (i + 1).toString()),
        Offset(rowNumberLeft, row),
      ); // ردیف
      canvas.drawParagraph(
        _centeredCell(
          descriptionWidth,
          style5,
          description,
          maxLines: 1,
          ellipsis: '...',
        ),
        Offset(descriptionLeft, row),
      ); // شرح
      if ((d.ware!.width ?? 0) > 0) {
        canvas.drawParagraph(
          _centeredCell(
            lengthWidth,
            style2,
            d.ware!.width.toDimensionFormattedString(),
          ),
          Offset(lengthLeft, row),
        );
      } // طول
      if ((d.ware!.length ?? 0) > 0) {
        canvas.drawParagraph(
          _centeredCell(
            widthColumnWidth,
            style2,
            d.ware!.length.toDimensionFormattedString(),
          ),
          Offset(widthLeft, row),
        );
      } // عرض
      if ((d.ware!.thickness ?? 0) > 0) {
        canvas.drawParagraph(
          _centeredCell(
            thicknessWidth,
            style2,
            d.ware!.thickness.toDimensionFormattedString(),
          ),
          Offset(thicknessLeft, row),
        );
      } // ضخامت
      // رقم‌های زیر «مقدار» و متن زیر «واحد» همیشه وسط‌چین هستند.
      canvas.drawParagraph(
        _centeredCell(quantityWidth, style2, d.qty.toFormattedString()),
        Offset(quantityLeft, row),
      ); // تعداد
      canvas.drawParagraph(
        _centeredCell(unitWidth, style5, d.ware?.unit ?? ''),
        Offset(unitLeft, row),
      ); // واحد
      canvas.drawParagraph(
        _centeredCell(priceWidth, style2, d.price.toFormattedString()),
        Offset(priceLeft, row),
      ); // قیمت

      //جمع ردیف
      final rowTotal = (d.qty * d.price).toInt().toFormattedString();
      canvas.drawParagraph(
        _rightAlignedCell(totalWidth, style2, rowTotal),
        Offset(totalLeft, row),
      );
    }

    final picture = recorder.endRecording();
    final resultImage = await picture.toImage(outputWidth, outputHeight);
    final byteData = await resultImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final pngBytes = byteData!.buffer.asUint8List();
    final decodedImage = img.decodePng(pngBytes);
    if (decodedImage == null) {
      throw StateError('تبدیل تصویر فاکتور به JPEG ناموفق بود.');
    }
    final jpegBytes = img.encodeJpg(
      decodedImage,
      quality: optimizedForUpload ? 64 : 95,
    );

    // ذخیره فایل
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${person.name}-${invoice.id ?? ''}.jpg');
    await file.writeAsBytes(jpegBytes);

    if (openFile) {
      final result = await OpenFile.open(file.path);
    }
    return file.path;
  }

  static Future<String> _drawPortraitCustomerInvoice(
    Invoice invoice,
    Person person,
    ui.Image template, {
    required bool openFile,
    required bool optimizedForUpload,
    int rowNumberOffset = 0,
    bool showTotal = true,
  }) async {
    const outputWidth = 2480.0;
    final renderScale = optimizedForUpload ? 0.48 : 1.0;
    final scale = (outputWidth / template.width) * renderScale;
    final outputImageWidth = (template.width * scale).round();
    final outputImageHeight = (template.height * scale).round();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      ui.Rect.fromLTWH(
        0,
        0,
        outputImageWidth.toDouble(),
        outputImageHeight.toDouble(),
      ),
    );
    canvas.scale(scale);
    canvas.drawImage(
      template,
      Offset.zero,
      Paint()..filterQuality = ui.FilterQuality.high,
    );

    final valueStyle = ui.TextStyle(
      color: Colors.black,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      fontFamily: 'iransans',
    );
    final nameStyle = ui.TextStyle(
      color: Colors.black,
      fontSize: 32,
      fontWeight: FontWeight.w900,
      fontFamily: 'iransansBold',
    );
    final projectStyle = ui.TextStyle(
      color: Colors.black,
      fontSize: 27,
      fontWeight: FontWeight.w700,
      fontFamily: 'iransansBold',
    );
    final projectAddressStyle = ui.TextStyle(
      color: Colors.black,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      fontFamily: 'iransans',
    );
    final itemStyle = ui.TextStyle(
      color: Colors.black,
      fontSize: 19,
      fontWeight: FontWeight.w600,
      fontFamily: 'iransans',
    );
    final totalStyle = ui.TextStyle(
      color: Colors.black,
      fontSize: 35,
      fontWeight: FontWeight.w700,
      fontFamily: 'iransansBold',
    );

    // فیلدهای سربرگ قالب جدید.
    _drawCenteredInCell(
      canvas,
      _centeredCell(125, valueStyle, AppDate.shortDate(invoice.date)),
      left: 40,
      top: 238,
      width: 125,
      height: 32,
    );
    _drawCenteredInCell(
      canvas,
      _centeredCell(125, valueStyle, _loadingSlipNumber(invoice)),
      left: 40,
      top: 271,
      width: 125,
      height: 31,
    );
    _drawCenteredInCell(
      canvas,
      _centeredCell(125, valueStyle, invoice.id.toString()),
      left: 40,
      top: 303,
      width: 125,
      height: 27,
    );
    _drawCenteredInCell(
      canvas,
      _d(
        470,
        nameStyle,
        person.name,
        textAlign: TextAlign.right,
        maxLines: 1,
        ellipsis: '...',
      ),
      left: 240,
      top: 241,
      width: 440,
      height: 39,
    );

    Address? projectAddress = invoice.address;
    if (projectAddress == null && invoice.addressUuid?.isNotEmpty == true) {
      for (final address in person.addresses) {
        if (address.uuid == invoice.addressUuid &&
            isCustomerOwnedAddress(address)) {
          projectAddress = address;
          break;
        }
      }
    }
    final project = _cleanInvoiceProjectTitle(projectAddress?.tag ?? '');
    final address = (projectAddress?.address ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (project.isNotEmpty || address.isNotEmpty) {
      final projectParagraph = _d(
        470,
        projectStyle,
        project,
        textAlign: TextAlign.right,
        maxLines: 1,
        ellipsis: '...',
      );
      final projectTextWidth = project.isEmpty
          ? 0.0
          : math.min(projectParagraph.longestLine, 470.0);
      if (project.isNotEmpty) {
        _drawCenteredInCell(
          canvas,
          projectParagraph,
          left: 300,
          top: 292,
          // نام پروژه با فونت بزرگ در سمت راست کادر قرار می‌گیرد.
          width: 470,
          height: 38,
        );
      }
      if (address.isNotEmpty) {
        const addressLeft = 320.0;
        final addressRight = 300 + 470 - projectTextWidth - 10;
        final addressWidth = math.max(0.0, addressRight - addressLeft);
        if (addressWidth > 20) {
          final addressParagraph = _d(
            addressWidth,
            projectAddressStyle,
            ' - $address',
            textAlign: TextAlign.right,
            maxLines: 1,
            ellipsis: '...',
          );
          canvas.save();
          canvas.clipRect(
            ui.Rect.fromLTWH(addressLeft, 292, addressWidth, 38),
          );
          _drawCenteredInCell(
            canvas,
            addressParagraph,
            left: addressLeft,
            top: 292,
            width: addressWidth,
            height: 38,
          );
          canvas.restore();
        }
      }
    }

    // جدول قالب جدید پنج ستون دارد و هشت ردیف قابل استفاده است.
    for (int i = 0; i < invoice.details.length && i < 8; i++) {
      final detail = invoice.details[i];
      final ware = detail.ware;
      if (ware == null) continue;
      final groupName = WareController.isMiscellaneousWare(ware)
          ? ''
          : ware.category?.name.trim() ?? '';
      final itemName = ware.nameWithColor(detail.color);
      final baseDescription = [
        groupName,
        if (itemName.isNotEmpty) itemName,
      ].where((part) => part.isNotEmpty).join(' - ');
      final description = baseDescription.length > 30
          ? '${baseDescription.substring(0, 27)}...'
          : baseDescription;
      final rowTop = 467.0 + i * 38.5;
      const rowHeight = 38.5;

      _drawCenteredInCell(
        canvas,
        _centeredCell(64, itemStyle, (rowNumberOffset + i + 1).toString()),
        left: 811,
        top: rowTop,
        width: 64,
        height: rowHeight,
      );
      _drawCenteredInCell(
        canvas,
        _centeredCell(
          280,
          itemStyle,
          description,
          maxLines: 1,
          ellipsis: '...',
        ),
        left: 525,
        top: rowTop,
        width: 280,
        height: rowHeight,
      );
      _drawCenteredInCell(
        canvas,
        _centeredCell(106, itemStyle, detail.qty.toFormattedString()),
        left: 416,
        top: rowTop,
        width: 106,
        height: rowHeight,
      );
      _drawCenteredInCell(
        canvas,
        _centeredCell(104, itemStyle, ware.unit),
        left: 310,
        top: rowTop,
        width: 104,
        height: rowHeight,
      );
      _drawCenteredInCell(
        canvas,
        _centeredCell(108, itemStyle, detail.price.toFormattedString()),
        left: 200,
        top: rowTop,
        width: 108,
        height: rowHeight,
      );
      _drawCenteredInCell(
        canvas,
        _centeredCell(
          170,
          itemStyle,
          (detail.qty * detail.price).toInt().toFormattedString(),
        ),
        left: 26,
        top: rowTop,
        width: 170,
        height: rowHeight,
      );
    }

    if (showTotal) {
      _drawCenteredInCell(
        canvas,
        _centeredCell(580, totalStyle, invoice.total.toFormattedString()),
        left: 35,
        top: 814,
        width: 580,
        height: 56,
      );
    }

    final picture = recorder.endRecording();
    final resultImage = await picture.toImage(
      outputImageWidth,
      outputImageHeight,
    );
    final byteData = await resultImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final pngBytes = byteData!.buffer.asUint8List();
    final decodedImage = img.decodePng(pngBytes);
    if (decodedImage == null) {
      throw StateError('تبدیل تصویر فاکتور به JPEG ناموفق بود.');
    }
    final outputJpegImage = img.copyResize(
      decodedImage,
      width: template.width,
    );
    final jpegBytes = img.encodeJpg(
      outputJpegImage,
      quality: optimizedForUpload ? 60 : 70,
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${person.name}-${invoice.id ?? ''}.jpg');
    await file.writeAsBytes(jpegBytes);

    if (openFile) {
      await OpenFile.open(file.path);
    }
    return file.path;
  }

  static Future<String> _drawPortraitCustomerInvoicePdf(
    Invoice invoice,
    Person person,
    ui.Image template, {
    required bool openFile,
  }) async {
    final document = pw.Document();

    for (int start = 0; start < invoice.details.length; start += 8) {
      final end = math.min(start + 8, invoice.details.length);
      final pageInvoice = invoice.copyWith(
        details: invoice.details.sublist(start, end),
      );
      final pagePath = await _drawPortraitCustomerInvoice(
        pageInvoice,
        person,
        template,
        openFile: false,
        optimizedForUpload: false,
        rowNumberOffset: start,
        showTotal: end == invoice.details.length,
      );
      final pageBytes = await File(pagePath).readAsBytes();
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(595, 794, marginAll: 0),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(
            pw.MemoryImage(Uint8List.fromList(pageBytes)),
            width: double.infinity,
            height: double.infinity,
            fit: pw.BoxFit.fill,
          ),
        ),
      );
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${person.name}-${invoice.id ?? ''}.pdf');
    await file.writeAsBytes(await document.save());

    if (openFile) {
      await OpenFile.open(file.path);
    }
    return file.path;
  }

  static String _loadingSlipNumber(Invoice invoice) {
    return compactSubmitReferenceNumber(
      invoiceId: invoice.id,
      date: invoice.date,
    );
  }

  static ui.Paragraph _d(
    double width,
    ui.TextStyle textStyle,
    String text, {
    TextAlign textAlign = TextAlign.right,
    int? maxLines,
    String? ellipsis,
  }) {
    final paragraphStyle = ui.ParagraphStyle(
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
      maxLines: maxLines,
      ellipsis: ellipsis,
    );
    final builder = ui.ParagraphBuilder(paragraphStyle)
      ..pushStyle(textStyle)
      ..addText(text);

    final paragraph = builder.build();
    paragraph.layout(ui.ParagraphConstraints(width: width));
    return paragraph;
  }

  static void _moveLengthColumnBoundary(Canvas canvas, ui.Image template) {
    // قالب فاکتور خط جداکنندهٔ شرح و «طول» را در x=935 دارد. چون ستون
    // طول باریک‌تر شده، خط را در کل کادر ابعاد (هدر و ردیف‌ها) به x=900
    // می‌بریم تا کادر «ابعاد/طول» ناقص یا دو تکه دیده نشود.
    const sourceWidth = 1280.0;
    const originalBoundaryX = 935.0;
    const shiftedBoundaryX = 900.0;
    const lineWidth = 3.0;
    const tableRowsTop = 304.0;
    const tableRowsBottom = 679.0;
    final scaleX = template.width / sourceWidth;
    final scaleY = template.height / 903.0;
    final oldX = originalBoundaryX * scaleX;
    final newX = shiftedBoundaryX * scaleX;
    final stripWidth = lineWidth * scaleX;
    final top = tableRowsTop * scaleY;
    final height = (tableRowsBottom - tableRowsTop) * scaleY;

    final oldStrip = ui.Rect.fromLTWH(
      oldX - stripWidth / 2,
      top,
      stripWidth,
      height,
    );
    final newStrip = ui.Rect.fromLTWH(
      newX - stripWidth / 2,
      top,
      stripWidth,
      height,
    );
    final paint = Paint()..filterQuality = ui.FilterQuality.high;

    // ابتدا جای خط قبلی را با قسمت خالیِ کادر شرح پر می‌کنیم تا امتداد
    // افقی قدیمی باقی نماند، سپس خط را در محل جدید قرار می‌دهیم.
    final blankSource = ui.Rect.fromLTWH(
      1180.0 * scaleX,
      top,
      stripWidth,
      height,
    );
    canvas.drawImageRect(template, blankSource, oldStrip, paint);
    canvas.drawImageRect(template, oldStrip, newStrip, paint);

    // عنوان «طول» هم کمی به چپ منتقل می‌شود تا داخل کادر باریک‌شده بماند.
    const lengthHeaderTop = 325.0;
    const lengthHeaderBottom = 355.0;
    const lengthHeaderLeft = 850.0;
    const lengthHeaderWidth = 65.0;
    const lengthHeaderShift = 18.0;
    final headerTop = lengthHeaderTop * scaleY;
    final headerHeight = (lengthHeaderBottom - lengthHeaderTop) * scaleY;
    final headerSource = ui.Rect.fromLTWH(
      lengthHeaderLeft * scaleX,
      headerTop,
      lengthHeaderWidth * scaleX,
      headerHeight,
    );
    final headerBlankSource = ui.Rect.fromLTWH(
      1180.0 * scaleX,
      headerTop,
      lengthHeaderWidth * scaleX,
      headerHeight,
    );
    final headerDestination = ui.Rect.fromLTWH(
      (lengthHeaderLeft - lengthHeaderShift) * scaleX,
      headerTop,
      lengthHeaderWidth * scaleX,
      headerHeight,
    );
    canvas.drawImageRect(template, headerBlankSource, headerSource, paint);
    canvas.drawImageRect(template, headerSource, headerDestination, paint);

    // خط جدید را دوباره رسم می‌کنیم تا پاک‌کردن عنوان روی آن اثر نگذارد.
    // جای خط قبلی را با همان قسمتِ بدون خط از قالب پر می‌کنیم،
    // سپس خود خط را در محل جدید قرار می‌دهیم.
    canvas.drawImageRect(template, blankSource, oldStrip, paint);
    canvas.drawImageRect(template, oldStrip, newStrip, paint);
  }

  static ui.Paragraph _centeredCell(
    double width,
    ui.TextStyle textStyle,
    String text, {
    int? maxLines,
    String? ellipsis,
  }) {
    return _d(
      width,
      textStyle,
      text,
      textAlign: TextAlign.center,
      maxLines: maxLines,
      ellipsis: ellipsis,
    );
  }

  static void _drawCenteredInCell(
    Canvas canvas,
    ui.Paragraph paragraph, {
    required double left,
    required double top,
    required double width,
    required double height,
  }) {
    final verticalOffset = (height - paragraph.height) / 2;
    canvas.drawParagraph(
      paragraph,
      Offset(left, top + verticalOffset),
    );
  }

  static ui.Paragraph _rightAlignedCell(
    double width,
    ui.TextStyle textStyle,
    String text,
  ) {
    return _d(width, textStyle, text, textAlign: TextAlign.right);
  }
}
