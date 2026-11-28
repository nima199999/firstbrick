import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/repositories/marketer_repository.dart';
import 'package:khesht/services/marketer_invoice_sms.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/utils/sync_status.dart';

Future<void> showMarketerInvoiceSmsDialog(
  BuildContext context,
  Invoice invoice,
  Person customer,
) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _SmsDialog(invoice: invoice, customer: customer),
);

class _SmsDialog extends StatefulWidget {
  const _SmsDialog({required this.invoice, required this.customer});
  final Invoice invoice;
  final Person customer;
  @override
  State<_SmsDialog> createState() => _SmsDialogState();
}

class _SmsDialogState extends State<_SmsDialog> {
  final _repository = Get.find<MarketerRepository>();
  final _form = GlobalKey<FormState>();
  late final _customerPhone = TextEditingController(
    text: widget.customer.phone?.isNotEmpty == true
        ? widget.customer.phone
        : widget.customer.phones.firstOrNull?.phone,
  );
  bool _sending = false;
  String? _error;
  @override
  void dispose() {
    _customerPhone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_repository.isActive) {
      setState(() => _error = 'حساب بازاریاب غیرفعال است.');
      return;
    }
    if (!widget.customer.smsAllow) {
      setState(() => _error = 'ارسال پیامک برای این مشتری در پروفایل خاموش است.');
      return;
    }
    if (!_form.currentState!.validate()) return;
    final office = _repository.localIdentity?.marketerSmsCopyPhone ?? '';
    if (!MarketerInvoiceSms.validPhone(office)) {
      setState(
        () =>
            _error = 'شماره دریافت رونوشت باید در تنظیمات برنامه اصلی ثبت شود.',
      );
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final result = await MarketerInvoiceSms.sendCopies(
        customerPhone: _customerPhone.text,
        mainPhone: office,
        text: MarketerInvoiceSms.message(
          widget.invoice,
          widget.customer,
          _repository.localIdentity!.name,
        ),
      );
      if (result.values.every((sent) => sent)) {
        final db = _repository.database;
        await (db.update(
          db.invoice,
        )..where((row) => row.uuid.equals(widget.invoice.uuid!))).write(
          InvoiceCompanion(
            smsSent: const drift.Value(true),
            syncStatus: const drift.Value(SyncStatus.pending),
          ),
        );
        widget.invoice.smsSent = true;
        if (mounted) Navigator.pop(context);
      } else {
        if (mounted)
          setState(
            () => _error =
                'ارسال برای ${result.entries.where((entry) => !entry.value).map((entry) => entry.key).join('، ')} انجام نشد. ${SmsHelper.lastError ?? ''}',
          );
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'ارسال پیامک انجام نشد.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: PopScope(
      canPop: !_sending,
      child: AlertDialog(
        backgroundColor: const Color(0xFFFFF9DB),
        title: const Text('ارسال پیامک سند'),
        content: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _customerPhone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'شماره مشتری'),
                  validator: (value) =>
                      MarketerInvoiceSms.validPhone(value ?? '')
                      ? null
                      : 'شماره مشتری را وارد کنید.',
                ),
                const SizedBox(height: 12),
                Text(
                  'رونوشت برنامه اصلی: ${_repository.localIdentity?.marketerSmsCopyPhone ?? 'ثبت نشده'}',
                ),
                const Divider(),
                Text(
                  MarketerInvoiceSms.message(
                    widget.invoice,
                    widget.customer,
                    _repository.localIdentity!.name,
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FilledButton(
                onPressed: _sending ? null : _send,
                child: Text(_sending ? 'در حال ارسال…' : 'ارسال پیامک'),
              ),
              TextButton(
                onPressed: _sending ? null : () => Navigator.pop(context),
                child: const Text('انصراف'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
