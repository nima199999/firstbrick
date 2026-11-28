import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:khesht/services/sms_routing_settings.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/fetch_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/log_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';

class AndroidService {
  static const MethodChannel _smsChannel = MethodChannel('me.sms/send');

  static Future<void> call(String? phone) async {
    if (phone == null) {
      return;
    }

    final Uri uri = Uri(scheme: 'tel', path: phone);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $uri';
    }
  }

  static Future<void> sms(String? phone, {String? title}) async {
    if (phone == null || phone.trim().isEmpty) return;
    await SmsRoutingSettings.ensureLoaded();
    final recipient = SmsRoutingSettings.enabled
        ? phone.trim()
        : SmsRoutingSettings.personalPhone;
    if (recipient.isEmpty) {
      throw StateError(
        'ارسال پیامک خاموش است؛ شمارهٔ شخصی دریافت پیامک را ثبت کنید.',
      );
    }
    await _smsChannel.invokeMethod<void>('openSms', {
      'number': recipient,
      if (!SmsRoutingSettings.enabled && title?.trim().isNotEmpty == true)
        'body': '【تست پیامک - ${title!.trim()}】\n',
    });
  }

  static Future<void> openSmsConversation(String? phone) async {
    if (phone == null || phone.trim().isEmpty) return;
    await _smsChannel.invokeMethod<void>('openSmsConversation', {
      'number': phone.trim(),
    });
  }

  static Future<String?> exportFileToDownloads(
    String sourcePath, {
    required String fileName,
    required String mimeType,
  }) async {
    return _smsChannel.invokeMethod<String>('exportFileToDownloads', {
      'sourcePath': sourcePath,
      'fileName': fileName,
      'mimeType': mimeType,
    });
  }

  static Future<List<String>> importBackupFilesFromDownloads(
    String destinationPath,
  ) async {
    final result = await _smsChannel.invokeMethod<List<dynamic>>(
      'importBackupFilesFromDownloads',
      {'destinationPath': destinationPath},
    );
    return (result ?? const []).whereType<String>().toList();
  }

  static Future<String?> pickBackupFile(String destinationPath) async {
    return _smsChannel.invokeMethod<String>('pickBackupFile', {
      'destinationPath': destinationPath,
    });
  }

  static Future<void> shareInvoice(String path) async {
    await _smsChannel.invokeMethod<void>('shareInvoice', {'path': path});
  }

  static Future<void> shareFile(String path, {String? title}) async {
    await _smsChannel.invokeMethod<void>('shareFile', {
      'path': path,
      'title': title ?? 'اشتراک‌گذاری فایل',
    });
  }

  static Future<void> shareFiles(List<String> paths, {String? title}) async {
    await _smsChannel.invokeMethod<void>('shareFiles', {
      'paths': paths,
      'title': title ?? 'اشتراک‌گذاری فایل‌ها',
    });
  }

  static Future<void> openPdfPreview(String path) async {
    await _smsChannel.invokeMethod<void>('openPdfPreview', {'path': path});
  }

  static Future<void> openInvoicePreview(String path) async {
    await _smsChannel.invokeMethod<void>('openInvoicePreview', {'path': path});
  }

  static Future<List<String>> renderPdfPreviews(String path) async {
    final previewPaths = await _smsChannel.invokeMethod<List<dynamic>>(
      'renderPdfPreviews',
      {'path': path},
    );
    if (previewPaths == null || previewPaths.isEmpty) {
      throw StateError('ساخت پیش‌نمایش PDF ناموفق بود.');
    }
    return previewPaths.cast<String>();
  }

  static Future<void> printInvoice(
    String path,
    String jobName, {
    bool a4Portrait = false,
  }) async {
    await _smsChannel.invokeMethod<void>('printInvoice', {
      'path': path,
      'jobName': jobName,
      'a4Portrait': a4Portrait,
    });
  }
}
