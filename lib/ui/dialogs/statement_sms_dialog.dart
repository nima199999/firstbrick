import 'package:flutter/material.dart';
import 'package:khesht/services/sms_helper.dart';

/// Uploads the exact statement prepared for the selected dates before sending.
class StatementSmsDialog extends StatefulWidget {
  const StatementSmsDialog({
    super.key,
    required this.phone,
    required this.message,
    required this.uploadReport,
    this.loadPageCount,
    this.loadMessage,
  });

  final String phone;
  final String message;
  final Future<bool> Function() uploadReport;
  final Future<int> Function()? loadPageCount;
  final Future<String> Function()? loadMessage;

  @override
  State<StatementSmsDialog> createState() => _StatementSmsDialogState();
}

class _StatementSmsDialogState extends State<StatementSmsDialog> {
  late final TextEditingController _phone = TextEditingController(
    text: widget.phone,
  );
  bool _busy = false;
  bool _uploaded = false;
  String? _error;
  String _progress = '';
  int? _pageCount;
  bool _pageCountBusy = false;
  late String _message;
  Future<String>? _messageFuture;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _message = widget.message;
    final messageLoader = widget.loadMessage;
    if (messageLoader != null) {
      _messageFuture = messageLoader();
      _messageFuture!.then(
        (message) {
          if (!mounted) return;
          setState(() => _message = message);
        },
        onError: (Object error, StackTrace stack) {},
      );
    }
    final loader = widget.loadPageCount;
    if (loader != null) {
      _pageCountBusy = true;
      loader()
          .then((count) {
            if (!mounted) return;
            setState(() {
              _pageCount = count;
              _pageCountBusy = false;
            });
          })
          .catchError((_) {
            if (!mounted) return;
            setState(() => _pageCountBusy = false);
          });
    }
  }

  Future<void> _send() async {
    if (_busy) return;
    final recipient = SmsHelper.mobileRecipient([_phone.text]);
    if (recipient.isEmpty) {
      setState(() => _error = 'شماره موبایل معتبر مشتری را وارد کنید.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _progress = 'در حال آماده‌سازی و بارگذاری صورتحساب A4…';
    });
    try {
      final message = _messageFuture == null
          ? _message
          : await _messageFuture!;
      if (!_uploaded) {
        _uploaded = await widget.uploadReport();
        if (!_uploaded) {
          throw StateError(
            'بارگذاری صورتحساب انجام نشد. اتصال اینترنت را بررسی کنید.',
          );
        }
      }
      if (!mounted) return;
      setState(() => _progress = 'در حال ارسال پیامک…');
      final sent = await SmsHelper.sendSms(
        number: recipient,
        message: message,
        title: 'مشتری',
        waitForSent: true,
      );
      if (!mounted) return;
      if (sent) {
        Navigator.pop(context, true);
      } else {
        setState(
          () => _error = SmsHelper.lastError ?? 'ارسال پیامک انجام نشد.',
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: const Text('ارسال لینک صورت‌حساب'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _pageCountBusy
                    ? 'تعداد صفحات صورتحساب: در حال محاسبه…'
                    : 'تعداد صفحات صورتحساب: ${_pageCount ?? '-'}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phone,
                enabled: !_busy,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'شماره موبایل مشتری',
                ),
              ),
              const SizedBox(height: 12),
              SelectableText(_message),
              if (_busy) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Text(_progress),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context, false),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: _busy ? null : _send,
            child: const Text('ارسال'),
          ),
        ],
      ),
    );
  }
}
