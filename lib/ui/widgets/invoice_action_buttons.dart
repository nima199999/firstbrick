import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/services/android_service.dart';
import 'package:khesht/services/invoice_drawer.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/services/sms_message_generator.dart';
import 'package:khesht/services/sms_routing_settings.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/utils/fonts.dart';
import 'package:khesht/utils/platform_image.dart';
import 'package:khesht/utils/platform_io.dart';

class InvoiceActionButtons extends StatefulWidget {
  final Invoice invoice;
  final VoidCallback? onActionSelected;

  const InvoiceActionButtons({
    super.key,
    required this.invoice,
    this.onActionSelected,
  });

  @override
  State<InvoiceActionButtons> createState() => _InvoiceActionButtonsState();
}

class _InvoiceActionButtonsState extends State<InvoiceActionButtons> {
  bool _busy = false;

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes بایت';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} کیلوبایت';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} مگابایت';
  }

  Future<void> _ensureInvoiceReadyForOutput() async {
    final controller = Get.find<InvoiceController>();
    await controller.ensureInvoiceDetailsLoaded(
      widget.invoice,
      forceRefresh: true,
    );
    await controller.ensureInvoiceSubmitsLoaded(widget.invoice);
  }

  Future<void> _printInvoice() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _ensureInvoiceReadyForOutput();
      final person = Get.find<PersonController>().selectedPerson;
      final path = await InvoiceDrawer.drawTextOnImage(
        widget.invoice,
        person,
        openFile: false,
      );
      await AndroidService.printInvoice(
        path,
        'فاکتور ${widget.invoice.id ?? ''}',
      );
    } catch (error) {
      if (mounted) Get.snackbar('خطا', 'چاپ فاکتور انجام نشد: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
      widget.onActionSelected?.call();
    }
  }

  Future<void> _shareInvoice() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _ensureInvoiceReadyForOutput();
      final person = Get.find<PersonController>().selectedPerson;
      final path = await InvoiceDrawer.drawTextOnImage(
        widget.invoice,
        person,
        openFile: false,
        optimizedForUpload: widget.invoice.details.length <= 8,
        allowMultiPagePdf: true,
      );
      await _previewAndShareInvoice(path);
    } catch (error) {
      if (mounted) {
        Get.snackbar('خطا', 'ساخت یا باز کردن تصویر فاکتور انجام نشد: $error');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      widget.onActionSelected?.call();
    }
  }

  Future<void> _previewAndShareInvoice(String path) async {
    if (!mounted) return;

    final isPdf = path.toLowerCase().endsWith('.pdf');
    final previewPaths = isPdf
        ? await AndroidService.renderPdfPreviews(path)
        : <String>[path];
    if (previewPaths.isEmpty) {
      throw StateError('پیش‌نمایش PDF فاکتور ساخته نشد.');
    }

    final shouldShare = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(10),
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width,
          height: MediaQuery.sizeOf(context).height * 0.86,
          child: Stack(
            children: [
              Positioned.fill(
                child: PageView.builder(
                  itemCount: previewPaths.length,
                  itemBuilder: (_, index) => InteractiveViewer(
                    minScale: 0.7,
                    maxScale: 3,
                    child: platformImage(
                      previewPaths[index],
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 18,
                child: FloatingActionButton(
                  heroTag: 'share-invoice-preview-${widget.invoice.id}',
                  tooltip: 'اشتراک‌گذاری',
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Icon(Icons.share_outlined),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (shouldShare == true) {
      await AndroidService.shareInvoice(path);
    }
  }

  Future<void> _sendLink() async {
    if (_busy) return;
    final customer = Get.find<PersonController>().selectedPerson;
    final phone = await CustomerDialogs.selectSmsPhone(context, customer);
    if (phone == null || !mounted) return;
    await _ensureInvoiceReadyForOutput();
    final message = SmsMessageGenerator.invoiceLink(customer, widget.invoice);
    await SmsRoutingSettings.ensureLoaded();
    final recipientPreview = !SmsRoutingSettings.enabled
        ? 'به شماره اختصاصی'
        : phone.isEmpty
        ? 'شماره تماس مشتری ثبت نشده است.'
        : 'شماره: $phone';

    var initialUploadSizeText = '';
    try {
      final uploadPath = await InvoiceDrawer.drawTextOnImage(
        widget.invoice,
        customer,
        openFile: false,
        optimizedForUpload: true,
        allowMultiPagePdf: false,
      );
      final uploadBytes = await File(uploadPath).readAsBytes();
      initialUploadSizeText =
          'حجم فایل فاکتور: ${_formatFileSize(uploadBytes.length)}';
    } catch (_) {
      // نمایش پیش‌نمایش پیامک نباید به‌خاطر محاسبه حجم متوقف شود.
    }

    setState(() => _busy = true);
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          var busy = false;
          var progress = 'در حال آماده‌سازی لینک و دریافت پاسخ از سرور…';
          var uploadSizeText = initialUploadSizeText;
          return StatefulBuilder(
            builder: (dialogContext, setState) => AlertDialog(
              title: const Text('ارسال لینک فاکتور'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipientPreview,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontFamily: AppFonts.yekan),
                  ),
                  const SizedBox(height: 12),
                  SelectableText(message),
                  if (busy) ...[
                    const SizedBox(height: 16),
                    const Directionality(
                      textDirection: TextDirection.ltr,
                      child: LinearProgressIndicator(),
                    ),
                    const SizedBox(height: 8),
                    Text(progress),
                  ],
                  if (uploadSizeText.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(uploadSizeText),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: busy ? null : () => Navigator.pop(dialogContext),
                  child: const Text('انصراف'),
                ),
                TextButton(
                  onPressed: phone.isEmpty || busy
                      ? null
                      : () async {
                          setState(() {
                            busy = true;
                            progress =
                                'در حال آماده‌سازی و بارگذاری لینک فاکتور…';
                          });
                          try {
                            final ready = await Get.find<InvoiceController>()
                                .prepareInvoiceForSms(widget.invoice);
                            if (!ready) {
                              if (dialogContext.mounted) {
                                setState(() => busy = false);
                              }
                              final sendWithoutInternet =
                                  await showDialog<bool>(
                                    context: dialogContext,
                                    builder: (confirmContext) => AlertDialog(
                                      title: const Text('پاسخ سرور دریافت نشد'),
                                      content: const Text(
                                        'هنوز پاسخی از سرور دریافت نشده است. صبر می‌کنید یا بدون پاسخ سرور پیامک را ارسال کنم؟',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            confirmContext,
                                            false,
                                          ),
                                          child: const Text('صبر می‌کنم'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () => Navigator.pop(
                                            confirmContext,
                                            true,
                                          ),
                                          child: const Text('ارسال پیامک'),
                                        ),
                                      ],
                                    ),
                                  );
                              if (sendWithoutInternet != true) return;
                              if (dialogContext.mounted) {
                                setState(() {
                                  busy = true;
                                  progress = 'در حال ارسال پیامک…';
                                });
                              }
                            } else if (dialogContext.mounted) {
                              setState(() => progress = 'در حال ارسال پیامک…');
                            }

                            final sent = await SmsHelper.sendSms(
                              number: phone,
                              message: message,
                              title: 'مشتری',
                            );
                            final reminderResults = sent
                                ? await SmsHelper.sendInvoiceProductReminders(
                                    invoice: widget.invoice,
                                    number: phone,
                                  )
                                : const <bool>[];
                            if (!dialogContext.mounted) return;
                            Navigator.pop(dialogContext);
                            Get.snackbar(
                              sent ? 'ارسال شد' : 'ارسال ناموفق',
                              !sent
                                  ? 'ارسال پیامک انجام نشد.'
                                  : reminderResults.any((result) => !result)
                                  ? 'لینک فاکتور ارسال شد، اما یکی از پیامک‌های تذکر مهم ارسال نشد.'
                                  : 'لینک فاکتور برای مشتری ارسال شد.',
                            );
                          } finally {
                            if (dialogContext.mounted) {
                              setState(() => busy = false);
                            }
                          }
                        },
                  child: const Text('ارسال'),
                ),
              ],
            ),
          );
        },
      );
    } finally {
      if (mounted) setState(() => _busy = false);
      widget.onActionSelected?.call();
    }
  }

  void _tap(VoidCallback action) {
    HapticFeedback.lightImpact();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final buttonStyle = TextButton.styleFrom(
      foregroundColor: colors.primary,
      backgroundColor: colors.primary.withOpacity(0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
    );

    return Card(
      margin: EdgeInsets.zero,
      elevation: 4,
      shadowColor: colors.primary.withOpacity(0.18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.primary.withOpacity(0.14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: TextButton.icon(
                style: buttonStyle,
                onPressed: _busy ? null : () => _tap(_shareInvoice),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text(
                  'اشتراک‌گذاری',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: TextButton.icon(
                style: buttonStyle,
                onPressed: _busy ? null : () => _tap(_sendLink),
                icon: const Icon(Icons.link, size: 18),
                label: const Text('لینک'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: TextButton.icon(
                style: buttonStyle,
                onPressed: _busy ? null : () => _tap(_printInvoice),
                icon: const Icon(Icons.print_outlined, size: 18),
                label: const Text('چاپ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
