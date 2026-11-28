import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/services/sms_message_generator.dart';
import 'package:khesht/services/sms_routing_settings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:permission_handler/permission_handler.dart';

class SmsHelper {
  static const _channel = MethodChannel('me.sms/send');
  static String? lastError;

  static Future<List<bool>> sendInvoiceProductReminders({
    required Invoice invoice,
    required String number,
  }) async {
    final results = <bool>[];
    if (SmsMessageGenerator.invoiceHasNanoProduct(invoice)) {
      results.add(
        await sendSms(
          number: number,
          message: SmsMessageGenerator.nanoProductReminder(),
          title: 'تذکر مهم',
        ),
      );
    }
    if (SmsMessageGenerator.invoiceHasResinProduct(invoice)) {
      results.add(
        await sendSms(
          number: number,
          message: SmsMessageGenerator.resinProductReminder(),
          title: 'تذکر مهم',
        ),
      );
    }
    return results;
  }

  static String normalizeNumber(String value) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final normalized = StringBuffer();
    for (final char in value.split('')) {
      final persianDigit = persian.indexOf(char);
      final arabicDigit = arabic.indexOf(char);
      if (persianDigit >= 0) {
        normalized.write(persianDigit);
      } else if (arabicDigit >= 0) {
        normalized.write(arabicDigit);
      } else if (RegExp(r'[0-9+]').hasMatch(char)) {
        normalized.write(char);
      }
    }
    final number = normalized.toString();
    return number.startsWith('00') ? '+${number.substring(2)}' : number;
  }

  static String mobileRecipient(Iterable<String?> numbers) {
    for (final value in numbers) {
      final number = normalizeNumber(value ?? '');
      if (RegExp(r'^(09\d{9}|\+989\d{9}|989\d{9})$').hasMatch(number)) {
        return number.startsWith('98') ? '+$number' : number;
      }
    }
    return '';
  }

  static Future<bool> sendSms({
    required String number,
    required String message,
    String? title,
    // Return as soon as Android accepts the request. Waiting for the per-part
    // SENT broadcast can take up to 45 seconds on some devices and makes the
    // send action look stuck.
    bool waitForSent = false,
  }) async {
    lastError = null;
    try {
      await SmsRoutingSettings.ensureLoaded();
      await _confirmRoutingIfNeeded();
      final requestedNumber = SmsRoutingSettings.enabled
          ? number
          : SmsRoutingSettings.personalPhone;
      if (!SmsRoutingSettings.enabled && requestedNumber.trim().isEmpty) {
        lastError =
            'ارسال پیامک خاموش است؛ ابتدا شمارهٔ شخصی دریافت پیامک را ثبت کنید.';
        return false;
      }
      final recipient = await routedRecipient(number);
      if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(recipient) ||
          message.trim().isEmpty) {
        lastError = 'شماره موبایل یا متن پیامک معتبر نیست.';
        return false;
      }
      final permitted = await requestPermission();
      if (!permitted) {
        lastError = 'مجوز ارسال پیامک داده نشده است.';
        return false;
      }
      final routedMessage = !SmsRoutingSettings.enabled &&
              title?.trim().isNotEmpty == true
          ? '【تست پیامک - ${title!.trim()}】\n$message'
          : message;
      final sent = await _channel.invokeMethod<bool>('send', {
        'number': recipient,
        'message': routedMessage,
        'waitForSent': waitForSent,
      });
      if (sent == false) {
        lastError = 'ارسال پیامک توسط گوشی انجام نشد.';
        return false;
      }
      return true;
    } catch (e) {
      lastError = e is PlatformException && e.message?.isNotEmpty == true
          ? e.message
          : e.toString();
      print('خطا در ارسال پیامک: ${e}');
      return false;
    }
  }

  static Future<void> _confirmRoutingIfNeeded() async {
    if (SmsRoutingSettings.enabled || Get.context == null) return;

    final shouldEnable = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('ارسال پیامک'),
        content: const Text(
          'دکمهٔ ارسال پیامک خاموش است. روشن شود؟\n\n'
          'با انتخاب «خیر»، پیامک به شمارهٔ شخصی ثبت‌شده ارسال می‌شود.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('خیر'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('بلی'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    if (shouldEnable == true) {
      await SmsRoutingSettings.setEnabled(true);
    }
  }

  static Future<String> routedRecipient(String originalNumber) async {
    await SmsRoutingSettings.ensureLoaded();
    final requestedNumber = SmsRoutingSettings.enabled
        ? originalNumber
        : SmsRoutingSettings.personalPhone;
    return normalizeNumber(requestedNumber);
  }

  static Future<Map<DateTime, int>?> readBankBalance({
    required String sender,
    required String balanceKey,
    String accountNumber = '',
    DateTime? startDate,
  }) async {
    try {
      final result = await _channel.invokeMethod('readBankBalance', {
        'sender': sender,
        'balance_key': balanceKey,
        'account_number': accountNumber,
        'startDate': startDate?.millisecondsSinceEpoch,
      });
      var message = Map<String, String>.from(result);
      return {
        DateTime.fromMillisecondsSinceEpoch(
          int.tryParse(message['date'] ?? '') ?? 0,
        ): (message['balance'] ?? '')
            .toIntFromFormatted(),
      };
    } on PlatformException catch (e) {
      print("Error: ${e.message}");
      return null;
    }
  }

  static Future<bool> requestPermission() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  static Future<void> ensureSmsPermission() async {
    var status = await Permission.sms.status;
    if (!status.isGranted) {
      await Permission.sms.request();
    }
  }
}
