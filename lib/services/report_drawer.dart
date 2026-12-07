import 'dart:ui' as ui;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:khesht/utils/platform_io.dart';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:khesht/models/person_model.dart';
import 'package:khesht/services/statement_bank_settings.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:open_file/open_file.dart';
import 'package:khesht/utils/platform_io.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shamsi_date/shamsi_date.dart';

class ReportDrawer {
  // حداقل ظرفیت هدف هر صفحه برای سطرهای صورتحساب.
  static const int singlePageRowCapacity = 20;
  static Future<List<pw.Font>>? _pdfFontsLoad;

  // PDF keeps the report as text/vector content and is much smaller than the
  // full-page PNG that was previously used for short statements.
  static bool requiresPdf(List<Report> reports) => true;

  static int pageCountForReports(List<Report> reports) =>
      math.max(1, (reports.length / _templateRowCapacity).ceil());

  // The statement is intentionally rendered on top of the supplied Persian
  // stationery.  Keeping one renderer for PNG previews and PDF uploads means
  // customers and suppliers receive exactly the same document in every flow.
  static const int _templateWidth = 1055;
  static const int _templateHeight = 1491;
  static const int _templateRowCapacity = 20;
  static const int _statementPdfWidth = 850;
  static const int _statementPdfHeight = 1201;
  static Future<ui.Image>? _statementTemplateLoad;

  static Future<ui.Image> _statementTemplate() {
    return _statementTemplateLoad ??= () async {
      final data = await rootBundle.load('images/statement_template.png');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      codec.dispose();
      return frame.image;
    }();
  }

  static String _statementCode(Person person) {
    final id = person.id;
    if (id != null && id > 0) return id.toString();
    final uuid = person.uuid?.trim() ?? '';
    return uuid.isEmpty
        ? '-'
        : uuid.substring(0, math.min(8, uuid.length).toInt());
  }

  static String _statementDate(Jalali date) =>
      '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';

  static (Jalali, Jalali) _statementRange(
    List<Report> reports, {
    Jalali? fromDate,
    Jalali? toDate,
  }) {
    final sorted = _stableDateOrder(reports);
    final fallback = Jalali.now();
    final from =
        fromDate ??
        (sorted.isEmpty ? fallback : Jalali.fromDateTime(sorted.first.date));
    final to =
        toDate ??
        (sorted.isEmpty ? from : Jalali.fromDateTime(sorted.last.date));
    return (from, to);
  }

  static ui.Paragraph _templateText(
    String text, {
    required double width,
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w700,
    TextAlign align = TextAlign.center,
    int maxLines = 1,
    Color color = Colors.black,
  }) {
    final builder =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(
              textAlign: align,
              textDirection: TextDirection.rtl,
              maxLines: maxLines,
              ellipsis: '…',
            ),
          )
          ..pushStyle(
            ui.TextStyle(
              color: color,
              fontSize: fontSize,
              fontFamily: 'iransans',
              fontWeight: fontWeight,
            ),
          )
          ..addText(text);
    final paragraph = builder.build();
    paragraph.layout(ui.ParagraphConstraints(width: width));
    return paragraph;
  }

  static void _drawTemplateText(
    Canvas canvas,
    String text,
    double x,
    double y,
    double width,
    double height, {
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w700,
    TextAlign align = TextAlign.center,
    int maxLines = 1,
    Color color = Colors.black,
  }) {
    final paragraph = _templateText(
      text,
      width: width,
      fontSize: fontSize,
      fontWeight: fontWeight,
      align: align,
      maxLines: maxLines,
      color: color,
    );
    canvas.drawParagraph(
      paragraph,
      Offset(x, y + math.max(0, (height - paragraph.height) / 2)),
    );
  }

  static void _drawStatementBankInfo(
    Canvas canvas,
    StatementBankInfo bankInfo,
  ) {
    _drawTemplateText(
      canvas,
      'بانک: ${bankInfo.bankName}    شماره شبا: IR${bankInfo.shebaNumber}',
      34,
      1424,
      985,
      26,
      fontSize: 14,
      fontWeight: FontWeight.w800,
      align: TextAlign.center,
    );
    _drawTemplateText(
      canvas,
      'شماره کارت: ${bankInfo.cardNumber}',
      34,
      1450,
      985,
      26,
      fontSize: 15,
      fontWeight: FontWeight.w800,
      align: TextAlign.center,
    );
  }

  static void _drawTemplateBalanceRow(Canvas canvas, int balance) {
    const left = 23.0;
    const right = 1034.0;
    const top = 1248.0;
    const rowHeight = 39.75;
    const columns = <double>[23, 173, 328, 417, 807, 951, 1034];

    canvas.drawRect(
      const Rect.fromLTWH(left, top, right - left, rowHeight),
      Paint()..color = const Color(0xFFF1F5F9),
    );
    final border = Paint()
      ..color = const Color(0xFF142B45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawRect(
      const Rect.fromLTWH(left, top, right - left, rowHeight),
      border,
    );
    for (final x in columns.skip(1).take(columns.length - 2)) {
      canvas.drawLine(Offset(x, top), Offset(x, top + rowHeight), border);
    }

    final status = balance == 0
        ? 'تسویه'
        : balance > 0
        ? 'بستانکار'
        : 'بدهکار';
    final amount = balance.abs() == 0
        ? ''
        : balance.abs().toFormattedString();
    _drawTemplateText(
      canvas,
      'مانده',
      417,
      top,
      391,
      rowHeight,
      fontSize: 14,
      fontWeight: FontWeight.w800,
      align: TextAlign.center,
    );
    _drawTemplateText(
      canvas,
      status,
      808,
      top,
      143,
      rowHeight,
      fontSize: 13,
      fontWeight: FontWeight.w700,
      align: TextAlign.center,
    );
    _drawTemplateText(
      canvas,
      balance < 0 ? amount : '',
      173,
      top,
      155,
      rowHeight,
      fontSize: 14,
      fontWeight: FontWeight.w800,
    );
    _drawTemplateText(
      canvas,
      balance > 0 ? amount : '',
      24,
      top,
      149,
      rowHeight,
      fontSize: 14,
      fontWeight: FontWeight.w800,
    );
  }

  static void _rebuildTemplateTableBody(Canvas canvas) {
    const left = 23.0;
    const right = 1034.0;
    const headerTop = 393.0;
    const headerBottom = 449.0;
    const top = 449.0;
    const bottom = 1244.0;
    const rowHeight = (bottom - top) / _templateRowCapacity;
    const columns = <double>[23, 140, 270, 400, 480, 807, 951, 1034];

    // The supplied stationery has 25 short rows. Cover only the table body
    // and redraw a clean 20-row grid with taller cells for readable Persian.
    canvas.drawRect(
      const Rect.fromLTRB(left, top, right, bottom),
      Paint()..color = Colors.white,
    );
    final border = Paint()
      ..color = const Color(0xFF142B45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var row = 0; row < _templateRowCapacity; row++) {
      final y = top + row * rowHeight;
      canvas.drawRect(
        Rect.fromLTWH(left, y, right - left, rowHeight),
        Paint()..color = Colors.white,
      );
    }
    for (final x in columns) {
      canvas.drawLine(Offset(x, top), Offset(x, bottom), border);
    }
    for (var row = 0; row <= _templateRowCapacity; row++) {
      final y = top + row * rowHeight;
      canvas.drawLine(Offset(left, y), Offset(right, y), border);
    }

    final headerPaint = Paint()..color = const Color(0xFF06243E);
    canvas.drawRect(
      const Rect.fromLTRB(left, headerTop, right, headerBottom),
      headerPaint,
    );
    for (final x in columns) {
      canvas.drawLine(Offset(x, headerTop), Offset(x, headerBottom), border);
    }
    canvas.drawLine(
      const Offset(left, headerTop),
      const Offset(right, headerTop),
      border,
    );
    canvas.drawLine(
      const Offset(left, headerBottom),
      const Offset(right, headerBottom),
      border,
    );
    const headerStyle = FontWeight.w800;
    _drawTemplateText(
      canvas,
      'مانده',
      23,
      headerTop,
      117,
      headerBottom - headerTop,
      fontSize: 13,
      fontWeight: headerStyle,
      color: Colors.white,
    );
    _drawTemplateText(
      canvas,
      'بستانکار',
      140,
      headerTop,
      130,
      headerBottom - headerTop,
      fontSize: 15,
      fontWeight: headerStyle,
      color: Colors.white,
    );
    _drawTemplateText(
      canvas,
      'بدهکار',
      270,
      headerTop,
      130,
      headerBottom - headerTop,
      fontSize: 15,
      fontWeight: headerStyle,
      color: Colors.white,
    );
    _drawTemplateText(
      canvas,
      'تعداد',
      400,
      headerTop,
      80,
      headerBottom - headerTop,
      fontSize: 14,
      fontWeight: headerStyle,
      color: Colors.white,
    );
    _drawTemplateText(
      canvas,
      'شرح',
      480,
      headerTop,
      327,
      headerBottom - headerTop,
      fontSize: 15,
      fontWeight: headerStyle,
      color: Colors.white,
    );
    _drawTemplateText(
      canvas,
      'تاریخ',
      807,
      headerTop,
      144,
      headerBottom - headerTop,
      fontSize: 15,
      fontWeight: headerStyle,
      color: Colors.white,
    );
    _drawTemplateText(
      canvas,
      'ردیف',
      951,
      headerTop,
      82,
      headerBottom - headerTop,
      fontSize: 15,
      fontWeight: headerStyle,
      color: Colors.white,
    );
  }

  static Future<List<Uint8List>> _renderStatementTemplatePages(
    List<Report> reports,
    Person person, {
    Jalali? fromDate,
    Jalali? toDate,
  }) async {
    final template = await _statementTemplate();
    await StatementBankSettings.ensureLoaded();
    final statementBankInfo = StatementBankSettings.value;
    final sorted = _stableDateOrder(reports);
    final finalBalance = sorted.fold<int>(
      0,
      (balance, report) => balance + report.credit - report.debt,
    );
    final pageCount = math.max(
      1,
      (sorted.length / _templateRowCapacity).ceil(),
    );
    final (rangeFrom, rangeTo) = _statementRange(
      sorted,
      fromDate: fromDate,
      toDate: toDate,
    );
    final pages = <Uint8List>[];
    var runningBalance = 0;

    for (var page = 0; page < pageCount; page++) {
      final start = page * _templateRowCapacity;
      final end = math.min(start + _templateRowCapacity, sorted.length);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        const Rect.fromLTWH(0, 0, 1055.0, 1491.0),
      );
      canvas.drawImage(
        template,
        Offset.zero,
        Paint()..filterQuality = ui.FilterQuality.high,
      );
      _rebuildTemplateTableBody(canvas);

      // Header fields in the supplied stationery.
      _drawTemplateText(
        canvas,
        person.name.trim().isEmpty ? '-' : person.name,
        620,
        267,
        268,
        38,
        fontSize: 17,
        align: TextAlign.center,
        maxLines: 1,
      );
      _drawTemplateText(
        canvas,
        _statementCode(person),
        620,
        316,
        268,
        38,
        fontSize: 16,
        align: TextAlign.center,
      );
      _drawTemplateText(
        canvas,
        _statementDate(rangeFrom),
        270,
        298,
        168,
        40,
        fontSize: 14,
      );
      _drawTemplateText(
        canvas,
        _statementDate(rangeTo),
        46,
        298,
        168,
        40,
        fontSize: 14,
      );

      const rowTop = 449.0;
      const rowHeight = 39.75;
      for (var localIndex = 0; localIndex < end - start; localIndex++) {
        final report = sorted[start + localIndex];
        runningBalance += report.credit - report.debt;
        final y = rowTop + localIndex * rowHeight;
        final date = Jalali.fromDateTime(report.date);
        final rowBalance = runningBalance == 0
            ? 'تسویه'
            : '${runningBalance.abs().toFormattedString()} ${runningBalance > 0 ? 'بس' : 'بد'}';
        _drawTemplateText(
          canvas,
          rowBalance,
          23,
          y,
          117,
          rowHeight,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          align: TextAlign.center,
          maxLines: 1,
        );
        _drawTemplateText(
          canvas,
          '${start + localIndex + 1}',
          953,
          y,
          78,
          rowHeight,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        );
        _drawTemplateText(
          canvas,
          _statementDate(date),
          808,
          y,
          143,
          rowHeight,
          fontSize: 14,
        );
        _drawTemplateText(
          canvas,
          report.subject,
          480,
          y,
          327,
          rowHeight,
          fontSize: 13,
          align: TextAlign.center,
          maxLines: 1,
        );
        _drawTemplateText(
          canvas,
          report.qty == 0 ? '' : report.qty.toFormattedString(),
          400,
          y,
          80,
          rowHeight,
          fontSize: 15,
        );
        _drawTemplateText(
          canvas,
          report.debt == 0 ? '' : report.debt.toFormattedString(),
          270,
          y,
          130,
          rowHeight,
          fontSize: 14,
        );
        _drawTemplateText(
          canvas,
          report.credit == 0 ? '' : report.credit.toFormattedString(),
          140,
          y,
          130,
          rowHeight,
          fontSize: 14,
        );
      }

      // Keep the balance meaningful on every page, including long histories.
      final balanceText = runningBalance == 0
          ? 'تسویه'
          : '${runningBalance.abs().toFormattedString()} ریال - ${runningBalance > 0 ? 'بستانکار' : 'بدهکار'}';
      _drawTemplateText(
        canvas,
        balanceText,
        75,
        1298,
        662,
        87,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        align: TextAlign.center,
      );
      _drawTemplateText(
        canvas,
        _balanceAmountInWords(runningBalance),
        75,
        1388,
        662,
        36,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        align: TextAlign.center,
        maxLines: 1,
      );
      if (page == pageCount - 1 &&
          finalBalance < 0 &&
          statementBankInfo.isConfigured) {
        _drawStatementBankInfo(canvas, statementBankInfo);
      }

      final picture = recorder.endRecording();
      final image = await picture.toImage(_templateWidth, _templateHeight);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('ساخت تصویر صورت‌حساب ناموفق بود.');
      pages.add(bytes.buffer.asUint8List());
    }
    return pages;
  }

  static Future<String> _drawStatementTemplatePng(
    List<Report> reports,
    Person person, {
    Jalali? fromDate,
    Jalali? toDate,
  }) async {
    final pages = await _renderStatementTemplatePages(
      reports,
      person,
      fromDate: fromDate,
      toDate: toDate,
    );
    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}/statement-${person.uuid ?? 'person'}.png',
    );
    await file.writeAsBytes(pages.first, flush: true);
    return file.path;
  }

  /// Builds the shareable PDF and keeps the already-rendered stationery pages
  /// for the in-app preview. Rendering the PDF again through Android's
  /// PdfRenderer made sharing needlessly slow, especially for long statements.
  static Future<({String pdfPath, List<String> previewPaths})>
  drawReportForShare(
    List<Report> reports,
    Person person, {
    Jalali? fromDate,
    Jalali? toDate,
  }) async {
    final pages = await _renderStatementTemplatePages(
      reports,
      person,
      fromDate: fromDate,
      toDate: toDate,
    );
    final directory = await getTemporaryDirectory();
    final token = DateTime.now().microsecondsSinceEpoch;
    final previewPaths = <String>[];
    for (var index = 0; index < pages.length; index++) {
      final previewFile = File(
        '${directory.path}/statement-${person.uuid ?? 'person'}-$token-preview-$index.png',
      );
      await previewFile.writeAsBytes(pages[index], flush: true);
      previewPaths.add(previewFile.path);
    }
    final pdfPath = await _writeStatementTemplatePdf(
      pages,
      person,
      directory: directory,
    );
    return (pdfPath: pdfPath, previewPaths: previewPaths);
  }

  static Future<String> _writeStatementTemplatePdf(
    List<Uint8List> pages,
    Person person, {
    required Directory directory,
    bool openFile = false,
  }) async {
    final pdf = pw.Document(compress: true);
    for (final pageBytes in pages) {
      // A multi-page statement is uploaded over mobile connections. Resize
      // each stationery page before JPEG encoding so long statements stay
      // below common server upload limits while remaining readable on screen
      // and at normal A4 print size.
      final decoded = img.decodePng(pageBytes);
      if (decoded == null) {
        throw StateError('فشرده‌سازی تصویر صورت‌حساب ناموفق بود.');
      }
      final uploadPage = img.copyResize(
        decoded,
        width: _statementPdfWidth,
        height: _statementPdfHeight,
        interpolation: img.Interpolation.average,
      );
      final compressedPage = Uint8List.fromList(
        img.encodeJpg(uploadPage, quality: 70),
      );
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (_) =>
              pw.Image(pw.MemoryImage(compressedPage), fit: pw.BoxFit.fill),
        ),
      );
    }
    final file = File(
      '${directory.path}/statement-${person.uuid ?? 'person'}.pdf',
    );
    await file.writeAsBytes(await pdf.save(), flush: true);
    if (openFile) await OpenFile.open(file.path);
    return file.path;
  }

  static Future<String> _drawStatementTemplatePdf(
    List<Report> reports,
    Person person, {
    bool openFile = true,
    Jalali? fromDate,
    Jalali? toDate,
  }) async {
    final pages = await _renderStatementTemplatePages(
      reports,
      person,
      fromDate: fromDate,
      toDate: toDate,
    );
    final directory = await getTemporaryDirectory();
    return _writeStatementTemplatePdf(
      pages,
      person,
      directory: directory,
      openFile: openFile,
    );
  }

  static Future<List<pw.Font>> _loadPdfFonts() {
    return _pdfFontsLoad ??= () async {
      final fontData = await rootBundle.load('fonts/iransans.ttf');
      return [pw.Font.ttf(fontData.buffer.asByteData())];
    }();
  }

  static List<Report> forMonth(List<Report> reports, Jalali month) {
    final start = Jalali(month.year, month.month, 1).toDateTime();
    final nextMonth = month.month == 12
        ? Jalali(month.year + 1, 1, 1)
        : Jalali(month.year, month.month + 1, 1);
    final end = nextMonth.toDateTime();
    final sorted = _stableDateOrder(reports);

    final before = sorted.where((item) => item.date.isBefore(start));
    final selected = sorted
        .where((item) => !item.date.isBefore(start) && item.date.isBefore(end))
        .toList();
    final openingBalance = before.fold<int>(
      0,
      (sum, item) => sum + item.credit - item.debt,
    );

    if (selected.isEmpty && openingBalance == 0) return <Report>[];

    final opening = Report(
      date: start.subtract(const Duration(microseconds: 1)),
      number: '',
      subject: 'مانده از قبل',
      groupKey: 'opening-balance',
      debt: openingBalance < 0 ? -openingBalance : 0,
      credit: openingBalance > 0 ? openingBalance : 0,
    );
    return [opening, ...selected];
  }

  /// Keeps chronological order except for a contiguous financial chain. If a
  /// discount and its payment/receipt have no invoice, return or other row
  /// between them, the discount is always moved to the start of that chain.
  static List<Report> _stableDateOrder(List<Report> reports) {
    final indexed = <MapEntry<int, Report>>[
      for (var index = 0; index < reports.length; index++)
        MapEntry(index, reports[index]),
    ];
    indexed.sort((a, b) {
      final dateOrder = a.value.date.compareTo(b.value.date);
      return dateOrder != 0 ? dateOrder : a.key.compareTo(b.key);
    });

    final ordered = <Report>[];
    var index = 0;
    while (index < indexed.length) {
      if (!isFinancialTransaction(indexed[index].value)) {
        ordered.add(indexed[index].value);
        index++;
        continue;
      }

      final chain = <MapEntry<int, Report>>[];
      while (index < indexed.length &&
          isFinancialTransaction(indexed[index].value)) {
        chain.add(indexed[index]);
        index++;
      }
      chain.sort((a, b) {
        final aDiscount = _isDiscountTransaction(a.value);
        final bDiscount = _isDiscountTransaction(b.value);
        if (aDiscount != bDiscount) return aDiscount ? -1 : 1;
        return a.key.compareTo(b.key);
      });
      ordered.addAll(chain.map((entry) => entry.value));
    }
    return ordered;
  }

  static bool _isDiscountTransaction(Report report) =>
      report.subject.trim() == AppStrings.discount;

  static List<Report> forDateRange(
    List<Report> reports, {
    required Jalali fromDate,
    required Jalali toDate,
    String? startReportKey,
  }) {
    final start = Jalali(
      fromDate.year,
      fromDate.month,
      fromDate.day,
    ).toDateTime();
    final endExclusive = Jalali(
      toDate.year,
      toDate.month,
      toDate.day,
    ).toDateTime().add(const Duration(days: 1));
    final sorted = _stableDateOrder(reports);
    final before = sorted.where((item) => item.date.isBefore(start));
    final rangeStartIndex = startReportKey == null
        ? -1
        : sorted.indexWhere(
            (item) =>
                item.date.isBefore(endExclusive) &&
                reportSelectionKey(item) == startReportKey,
          );
    final selected = (rangeStartIndex >= 0
            ? sorted.skip(rangeStartIndex)
            : sorted.where(
                (item) =>
                    !item.date.isBefore(start) &&
                    item.date.isBefore(endExclusive),
              ))
        .where((item) => item.date.isBefore(endExclusive))
        .toList();
    final openingBalance = (rangeStartIndex >= 0
            ? sorted.take(rangeStartIndex)
            : before)
        .fold<int>(
      0,
      (sum, item) => sum + item.credit - item.debt,
    );

    if (selected.isEmpty && openingBalance == 0) return <Report>[];
    final opening = Report(
      date: (rangeStartIndex >= 0
              ? sorted[rangeStartIndex].date
              : start)
          .subtract(const Duration(microseconds: 1)),
      number: '',
      subject: 'مانده از قبل',
      groupKey: 'opening-balance',
      debt: openingBalance < 0 ? -openingBalance : 0,
      credit: openingBalance > 0 ? openingBalance : 0,
    );
    return [opening, ...selected];
  }

  /// کلید پایدار انتخاب یک ردیف تراکنش در UI. کلید گروه هم در امضا می‌آید تا
  /// ردیف‌های مشابهِ دو فاکتور با هم اشتباه نشوند.
  static String reportSelectionKey(Report report) {
    return [
      report.groupKey,
      report.date.microsecondsSinceEpoch,
      report.number,
      report.subject,
      report.qty,
      report.unitPrice,
      report.debt,
      report.credit,
    ].join('|');
  }

  static bool isFinancialTransaction(Report report) {
    return report.groupKey.startsWith('pay:') ||
        report.groupKey.startsWith('customer-pay:');
  }

  // A payment and an invoice can legitimately have the same timestamp when
  // the date picker stores both at midnight. For settlement detection, the
  // invoice must be applied first; otherwise a payment that clears that
  // invoice is processed while the balance is still zero and no settlement
  // date is returned.
  static List<Report> _settlementOrder(List<Report> reports) {
    final ordered = _stableDateOrder(reports);
    final result = <Report>[];
    var start = 0;
    while (start < ordered.length) {
      var end = start + 1;
      while (end < ordered.length &&
          ordered[end].date.compareTo(ordered[start].date) == 0) {
        end++;
      }
      final sameTimestamp = ordered.sublist(start, end);
      result.addAll(
        sameTimestamp.where((report) => !isFinancialTransaction(report)),
      );
      result.addAll(
        sameTimestamp.where(isFinancialTransaction),
      );
      start = end;
    }
    return result;
  }

  /// Finds the latest payment/receipt that changed a non-zero account balance
  /// to zero before the end of a statement period.
  static Report? lastSettlement(
    List<Report> reports, {
    required Jalali through,
  }) {
    // Small residual balances are treated as settled so rounding or minor
    // account differences do not prevent finding the real settlement date.
    const settlementTolerance = 1000000;
    final endExclusive = through.toDateTime().add(const Duration(days: 1));
    var balance = 0;
    Report? settlement;
    for (final report in _settlementOrder(reports)) {
      if (!report.date.isBefore(endExclusive)) continue;
      final previousBalance = balance;
      balance += report.credit - report.debt;
      if (balance.abs() < settlementTolerance) balance = 0;
      final subject = report.subject.trim();
      final crossedZero =
          previousBalance != 0 &&
          (balance == 0 ||
              (previousBalance < 0 && balance > 0) ||
              (previousBalance > 0 && balance < 0));
      if (crossedZero &&
          isFinancialTransaction(report) &&
          !_isDiscountTransaction(report) &&
          !subject.startsWith('عودت چک') &&
          report.date.millisecondsSinceEpoch > 0) {
        settlement = report;
      }
    }
    return settlement;
  }

  static String _reportRangeLabel(
    List<Report> reports, {
    Jalali? fromDate,
    Jalali? toDate,
  }) {
    final sorted = List<Report>.from(reports)
      ..sort((a, b) => a.date.compareTo(b.date));
    final firstDate = sorted.isEmpty
        ? null
        : Jalali.fromDateTime(sorted.first.date);
    final lastDate = sorted.isEmpty
        ? null
        : Jalali.fromDateTime(sorted.last.date);
    final start = fromDate ?? firstDate ?? toDate ?? Jalali.now();
    final end = toDate ?? lastDate ?? start;
    return '${_jalaliDateText(start)} تا ${_jalaliDateText(end)}';
  }

  static String _jalaliDateText(Jalali date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}/$month/$day';
  }

  static String _numberToPersianWords(int number) {
    if (number == 0) return 'صفر';
    if (number < 0) return 'منفی ${_numberToPersianWords(-number)}';

    const ones = [
      '',
      'یک',
      'دو',
      'سه',
      'چهار',
      'پنج',
      'شش',
      'هفت',
      'هشت',
      'نه',
    ];
    const teens = [
      'ده',
      'یازده',
      'دوازده',
      'سیزده',
      'چهارده',
      'پانزده',
      'شانزده',
      'هفده',
      'هجده',
      'نوزده',
    ];
    const tens = [
      '',
      '',
      'بیست',
      'سی',
      'چهل',
      'پنجاه',
      'شصت',
      'هفتاد',
      'هشتاد',
      'نود',
    ];
    const hundreds = [
      '',
      'صد',
      'دویست',
      'سیصد',
      'چهارصد',
      'پانصد',
      'ششصد',
      'هفتصد',
      'هشتصد',
      'نهصد',
    ];
    const scales = ['', 'هزار', 'میلیون', 'میلیارد', 'تریلیون'];

    String threeDigits(int value) {
      final parts = <String>[];
      final hundred = value ~/ 100;
      final ten = (value % 100) ~/ 10;
      final one = value % 10;
      if (hundred > 0) parts.add(hundreds[hundred]);
      if (ten == 1) {
        parts.add(teens[one]);
      } else {
        if (ten > 1) parts.add(tens[ten]);
        if (one > 0) parts.add(ones[one]);
      }
      return parts.join(' و ');
    }

    var value = number;
    var scaleIndex = 0;
    final parts = <String>[];
    while (value > 0) {
      final chunk = value % 1000;
      if (chunk != 0) {
        var words = threeDigits(chunk);
        if (scales[scaleIndex].isNotEmpty) {
          words += ' ${scales[scaleIndex]}';
        }
        parts.insert(0, words);
      }
      value ~/= 1000;
      scaleIndex++;
    }
    return parts.join(' و ');
  }

  static String _balanceInWords(int balance) {
    final status = balance == 0
        ? ''
        : balance > 0
        ? ' (بستانکار)'
        : ' (بدهکار)';
    return 'مانده شما: ${_numberToPersianWords(balance.abs())} ریال$status می‌باشد';
  }

  static String _balanceAmountInWords(int balance) {
    final status = balance == 0
        ? ''
        : balance > 0
        ? '، بستانکار'
        : '، بدهکار';
    return 'مبلغ به حروف: ${_numberToPersianWords(balance.abs())} ریال$status';
  }

  // شرح کالا باید همیشه در همان ارتفاع یک سطر باقی بماند؛ کوتاه‌سازی قبل
  // از ساخت PDF انجام می‌شود تا متن بلند باعث شکستن سطرهای جدول نشود.
  static String _singleLineDescription(String value) {
    final text = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.length <= 20) return text;
    return '${text.substring(0, 20)}...';
  }

  static pw.Widget _reportHeader({
    required Person person,
    required String reportRange,
    required String reportDate,
    required pw.Font font,
  }) {
    final labelStyle = pw.TextStyle(
      font: font,
      fontSize: 7,
      color: PdfColors.grey600,
    );
    final valueStyle = pw.TextStyle(
      font: font,
      fontSize: 8,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.grey900,
    );

    pw.Widget infoLine(String label, String value) {
      return pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.45),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text(value, style: valueStyle, textAlign: pw.TextAlign.right),
            pw.SizedBox(width: 5),
            pw.Text(
              '$label:',
              style: labelStyle,
              textAlign: pw.TextAlign.right,
            ),
          ],
        ),
      );
    }

    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Container(
        width: double.infinity,
        padding: pw.EdgeInsets.zero,
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey700, width: 0.8),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Container(
              width: double.infinity,
              color: PdfColors.grey800,
              padding: const pw.EdgeInsets.fromLTRB(9, 7, 9, 6),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'صورت‌حساب معین',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                    textAlign: pw.TextAlign.right,
                  ),
                  pw.Text(
                    'گزارش حسابداری',
                    style: labelStyle.copyWith(color: PdfColors.grey300),
                    textAlign: pw.TextAlign.right,
                  ),
                ],
              ),
            ),
            pw.Container(
              width: double.infinity,
              color: PdfColors.white,
              padding: const pw.EdgeInsets.fromLTRB(9, 4, 9, 4),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  infoLine('طرف حساب', person.name),
                  infoLine('بازه گزارش', reportRange),
                  infoLine('تاریخ تهیه گزارش', reportDate),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<String> drawReportPng(
    List<Report> reports,
    Person person, {
    Jalali? fromDate,
    Jalali? toDate,
  }) async {
    return _drawStatementTemplatePng(
      reports,
      person,
      fromDate: fromDate,
      toDate: toDate,
    );

    // Kept below for backwards compatibility with older callers that may be
    // copied into a local build; the active renderer is the stationery above.
    final sortedReports = List<Report>.from(reports)
      ..sort((a, b) => a.date.compareTo(b.date));
    const width = 1320.0;
    const a4Width = 2480;
    const a4Height = 3508;
    const margin = 36.0;
    const tableRight = width - margin;
    const titleHeight = 220.0;
    const headerHeight = 62.0;
    const summaryHeight = 76.0;
    const wordsHeight = 64.0;
    const height = width * a4Height / a4Width;
    final availableRowsHeight =
        height -
        margin * 2 -
        titleHeight -
        headerHeight -
        summaryHeight -
        wordsHeight;
    final rowHeight = sortedReports.isEmpty
        ? 62.0
        : math.min(62.0, availableRowsHeight / sortedReports.length);
    const outputWidth = a4Width;
    const pixelHeight = a4Height;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, outputWidth.toDouble(), pixelHeight.toDouble()),
    )..scale(outputWidth / width);
    final background = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), background);

    void drawText(
      String text,
      double x,
      double y,
      double cellWidth,
      double cellHeight, {
      double fontSize = 22,
      bool bold = false,
      TextAlign align = TextAlign.center,
      Color color = Colors.black,
      int maxLines = 2,
    }) {
      final builder =
          ui.ParagraphBuilder(
              ui.ParagraphStyle(
                textAlign: align,
                textDirection: TextDirection.rtl,
                maxLines: maxLines,
                ellipsis: '…',
              ),
            )
            ..pushStyle(
              ui.TextStyle(
                color: color,
                fontSize: fontSize,
                fontFamily: 'yekan',
                fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              ),
            )
            ..addText(text);
      final paragraph = builder.build()
        ..layout(ui.ParagraphConstraints(width: cellWidth - 12));
      final textY = y + (cellHeight - paragraph.height) / 2;
      canvas.drawParagraph(paragraph, Offset(x + 6, textY));
    }

    final ink = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    void drawCell(
      String text,
      double x,
      double y,
      double cellWidth,
      double cellHeight, {
      bool bold = false,
      TextAlign align = TextAlign.center,
      Color? fill,
      Color textColor = Colors.black,
      double fontSize = 20,
      int maxLines = 2,
    }) {
      if (fill != null) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, cellWidth, cellHeight),
          Paint()..color = fill,
        );
      }
      canvas.drawRect(Rect.fromLTWH(x, y, cellWidth, cellHeight), ink);
      drawText(
        text,
        x,
        y,
        cellWidth,
        cellHeight,
        bold: bold,
        align: align,
        color: textColor,
        fontSize: fontSize,
        maxLines: maxLines,
      );
    }

    final titleY = margin;
    drawText(
      'صورت‌حساب معین',
      margin,
      titleY,
      width - margin * 2,
      54,
      fontSize: 36,
      bold: true,
    );
    drawText(
      AppStrings.appTitle,
      margin,
      titleY + 54,
      width - margin * 2,
      36,
      fontSize: 25,
      bold: true,
    );
    final now = Jalali.now();
    final reportRange = _reportRangeLabel(
      sortedReports,
      fromDate: fromDate,
      toDate: toDate,
    );
    drawText(
      'طرف حساب: ${person.name}',
      margin,
      titleY + 100,
      width - margin * 2,
      48,
      fontSize: 23,
      align: TextAlign.right,
    );
    drawText(
      'بازه گزارش: $reportRange',
      margin,
      titleY + 142,
      width - margin * 2,
      36,
      fontSize: 21,
      align: TextAlign.right,
    );
    drawText(
      'تاریخ تنظیم گزارش: ${_jalaliDateText(now)}',
      margin,
      titleY + 176,
      width - margin * 2,
      36,
      fontSize: 21,
      align: TextAlign.right,
    );

    // Column definitions are listed from the right edge toward the left.
    const columns = <(String, double)>[
      ('ردیف', 58),
      ('تاریخ', 112),
      ('شرح', 296),
      ('تعداد', 82),
      ('فی', 120),
      ('بدهکار', 140),
      ('بستانکار', 190),
      ('مانده', 174),
      ('بد/بس', 76),
    ];
    var y = margin + titleHeight;
    void drawRow(
      List<String> values, {
      bool header = false,
      bool summary = false,
      Color textColor = Colors.black,
    }) {
      final cellHeight = header
          ? headerHeight
          : summary
          ? summaryHeight
          : rowHeight;
      if (summary) {
        final mergedWidth = columns
            .take(5)
            .fold<double>(0, (total, column) => total + column.$2);
        var x = tableRight - mergedWidth;
        drawCell(
          'جمع',
          x,
          y,
          mergedWidth,
          cellHeight,
          bold: true,
          align: TextAlign.center,
          fill: const Color(0xFFF1F5F9),
          fontSize: 22,
        );
        for (var i = 5; i < columns.length; i++) {
          final cellWidth = columns[i].$2;
          x -= cellWidth;
          drawCell(
            i < values.length ? values[i] : '',
            x,
            y,
            cellWidth,
            cellHeight,
            bold: true,
            align: TextAlign.center,
            fill: const Color(0xFFF1F5F9),
            fontSize: 22,
          );
        }
      } else {
        var x = tableRight;
        for (var i = 0; i < columns.length; i++) {
          final cellWidth = columns[i].$2;
          x -= cellWidth;
          final cellText = i < values.length ? values[i] : '';
          drawCell(
            cellText,
            x,
            y,
            cellWidth,
            cellHeight,
            bold: header,
            align: i == 2 && !header ? TextAlign.right : TextAlign.center,
            fill: header ? const Color(0xFFF1F5F9) : null,
            textColor: textColor,
            fontSize: header ? 23 : (i == 2 ? 18 : 22),
            maxLines: header || i != 2 ? 2 : 1,
          );
        }
      }
      y += cellHeight;
    }

    drawRow(columns.map((column) => column.$1).toList(), header: true);
    var remain = 0;
    var totalDebt = 0;
    var totalCredit = 0;
    String balanceStatus(int value) => value == 0
        ? '-'
        : value > 0
        ? 'بس'
        : 'بد';
    String balanceText(int value) =>
        value == 0 ? '-' : value.abs().toFormattedString();
    for (var i = 0; i < sortedReports.length; i++) {
      final report = sortedReports[i];
      remain += report.credit - report.debt;
      totalDebt += report.debt;
      totalCredit += report.credit;
      final date = Jalali.fromDateTime(report.date);
      drawRow([
        '${i + 1}',
        '${(date.year % 100).toString().padLeft(2, '0')}/${date.month}/${date.day}',
        report.subject,
        report.qty == 0 ? '' : report.qty.toFormattedString(),
        report.unitPrice == 0 ? '' : report.unitPrice.toFormattedString(),
        report.debt == 0 ? '' : report.debt.toFormattedString(),
        report.credit == 0 ? '' : report.credit.toFormattedString(),
        balanceText(remain),
        balanceStatus(remain),
      ], textColor: report.isReturn ? const Color(0xFFC62828) : Colors.black);
    }
    drawRow([
      'جمع',
      '',
      '',
      '',
      '',
      totalDebt == 0 ? '' : totalDebt.toFormattedString(),
      totalCredit == 0 ? '' : totalCredit.toFormattedString(),
      balanceText(remain),
      balanceStatus(remain),
    ], summary: true);
    drawText(
      _balanceInWords(remain),
      margin,
      y + 8,
      width - margin * 2,
      wordsHeight - 8,
      fontSize: 22,
      bold: true,
      color: const Color(0xFF263238),
    );

    final image = await recorder.endRecording().toImage(
      outputWidth,
      pixelHeight,
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('ساخت تصویر صورت‌حساب ناموفق بود.');
    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}/statement-${person.uuid ?? 'person'}.png',
    );
    await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
    return file.path;
  }

  static Future<String> drawReport(
    List<Report> reports,
    Person person, {
    bool openFile = true,
    Jalali? fromDate,
    Jalali? toDate,
  }) async {
    return _drawStatementTemplatePdf(
      reports,
      person,
      openFile: openFile,
      fromDate: fromDate,
      toDate: toDate,
    );

    // Legacy vector renderer retained for source compatibility.  New
    // customer/supplier share, link and print flows use the stationery above.
    // متن و فونت فقط یک‌بار در PDF ذخیره می‌شوند و خروجی فشرده می‌ماند.
    final pdf = pw.Document(compress: true);

    final pdfFonts = await _loadPdfFonts();
    final dataFont = pdfFonts[0];
    final boldFont = dataFont;
    final titleStyle = pw.TextStyle(
      fontSize: 10,
      font: boldFont,
      fontFallback: [dataFont],
    );
    final dataStyle = pw.TextStyle(
      fontSize: 8,
      font: dataFont,
      fontFallback: [boldFont],
    );

    // داده‌های جدول
    final List<List<String>> tableData = [];
    final returnRows = <bool>[];

    final sortedReports = List<Report>.from(reports)
      ..sort((a, b) => a.date.compareTo(b.date));
    final reportDate = Jalali.now();
    final reportRange = _reportRangeLabel(
      sortedReports,
      fromDate: fromDate,
      toDate: toDate,
    );
    int remain = 0;
    int totalDebt = 0;
    int totalCredit = 0;

    for (int i = 0; i < sortedReports.length; i++) {
      remain += (sortedReports[i].credit - sortedReports[i].debt);
      totalDebt += sortedReports[i].debt;
      totalCredit += sortedReports[i].credit;
      final jalali = Jalali.fromDateTime(sortedReports[i].date);
      var item = [
        remain == 0
            ? '-'
            : remain > 0
            ? 'بس'
            : 'بد',
        remain == 0 ? '-' : remain.abs().toFormattedString(),
        sortedReports[i].credit == 0
            ? ''
            : sortedReports[i].credit.toFormattedString(),
        sortedReports[i].debt == 0
            ? ''
            : sortedReports[i].debt.toFormattedString(),
        sortedReports[i].unitPrice == 0
            ? ''
            : sortedReports[i].unitPrice.toFormattedString(),
        sortedReports[i].qty == 0
            ? ''
            : sortedReports[i].qty.toFormattedString(),
        sortedReports[i].number,
        sortedReports[i].subject,
        '${(jalali.year % 100).toString().padLeft(2, '0')}/${jalali.month}/${jalali.day}',
        (i + 1).toString(),
      ];
      tableData.add(item);
      returnRows.add(sortedReports[i].isReturn);
    }

    // ردیف آخر جمع‌بندی
    final summaryRow = [
      remain == 0
          ? '-'
          : remain > 0
          ? 'بس'
          : 'بد',
      remain == 0 ? '-' : remain.abs().toFormattedString(),
      totalCredit == 0 ? '' : totalCredit.toFormattedString(),
      totalDebt == 0 ? '' : totalDebt.toFormattedString(),
      '',
      '',
      '',
      'جمع',
      '',
      '',
    ];
    final balanceInWords = _balanceInWords(remain);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(14),
        maxPages: 100,
        footer: (context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Align(
            alignment: pw.Alignment.center,
            child: pw.Text(
              ' صفحه ${context.pageNumber} از ${context.pagesCount} ',
              style: dataStyle,
            ),
          ),
        ),

        header: (context) => _reportHeader(
          person: person,
          reportRange: reportRange,
          reportDate: _jalaliDateText(reportDate),
          font: dataFont,
        ),

        build: (context) => [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
              columnWidths: {
                0: pw.FlexColumnWidth(0.5),
                1: pw.FlexColumnWidth(1.2),
                2: pw.FlexColumnWidth(1.2),
                3: pw.FlexColumnWidth(1.2),
                4: pw.FlexColumnWidth(0.8),
                5: pw.FlexColumnWidth(0.5),
                6: pw.FlexColumnWidth(0.8),
                7: pw.FlexColumnWidth(1.7),
                8: pw.FlexColumnWidth(0.9),
                9: pw.FlexColumnWidth(0.4),
              },

              children: [
                // هدر جدول
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: PdfColors.grey100),
                  children:
                      [
                            "تش",
                            "باقیمانده",
                            "بستانکار",
                            "بدهکار",
                            "فی",
                            "تعداد",
                            "شماره",
                            "شرح",
                            "تاریخ",
                            "ردیف",
                          ]
                          .map(
                            (e) => pw.Padding(
                              padding: pw.EdgeInsets.symmetric(vertical: 8),
                              child: pw.Text(
                                e,
                                style: titleStyle,
                                textAlign: pw.TextAlign.center,
                                maxLines: 1,
                                overflow: pw.TextOverflow.clip,
                              ),
                            ),
                          )
                          .toList(),
                ),

                // ردیف‌ها
                ...tableData.asMap().entries.map(
                  (entry) => pw.TableRow(
                    children: entry.value.asMap().entries.map((cell) {
                      return pw.Padding(
                        padding: pw.EdgeInsets.symmetric(
                          vertical: 2,
                          horizontal: 4,
                        ),
                        child: pw.Text(
                          cell.key == 7
                              ? _singleLineDescription(cell.value)
                              : cell.value,
                          style: returnRows[entry.key]
                              ? dataStyle.copyWith(color: PdfColors.red)
                              : dataStyle,
                          textAlign: cell.key == 7
                              ? pw.TextAlign.right
                              : cell.key == 8
                              ? pw.TextAlign.left
                              : pw.TextAlign.center,
                          maxLines: cell.key == 7 ? 1 : 2,
                          overflow: cell.key == 7
                              ? pw.TextOverflow.clip
                              : pw.TextOverflow.visible,
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // ردیف جمع‌بندی
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: PdfColors.grey100),
                  children: summaryRow
                      .map(
                        (cell) => pw.Padding(
                          padding: pw.EdgeInsets.all(4),
                          child: pw.Text(
                            cell,
                            style: dataStyle,
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Align(
              alignment: pw.Alignment.center,
              child: pw.Text(
                balanceInWords,
                style: dataStyle.copyWith(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );

    // ذخیره فایل
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/statement-${person.uuid ?? 'person'}.pdf');
    await file.writeAsBytes(await pdf.save());

    if (openFile) {
      final result = await OpenFile.open(file.path);
    }
    return file.path;
  }

  static ui.Paragraph _d(double width, ui.TextStyle textStyle, String text) {
    final paragraphStyle = ui.ParagraphStyle(
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
    );
    final builder = ui.ParagraphBuilder(paragraphStyle)
      ..pushStyle(textStyle)
      ..addText(text);

    final paragraph = builder.build();
    paragraph.layout(ui.ParagraphConstraints(width: width));
    return paragraph;
  }
}

class Report {
  int row = 0;
  DateTime date = DateTime.now();
  String subject = '';
  String number = '';
  String groupKey = '';
  double qty = 0;
  int unitPrice = 0;
  int debt = 0;
  int credit = 0;
  int remain = 0;
  String status = '';
  bool isReturn = false;

  Report({
    required this.subject,
    required this.date,
    required this.number,
    this.groupKey = '',
    this.row = 0,
    this.qty = 0,
    this.unitPrice = 0,
    this.debt = 0,
    this.credit = 0,
    this.remain = 0,
    this.isReturn = false,
  });
}
