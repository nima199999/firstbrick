import 'dart:convert';

import 'package:khesht/utils/platform_io.dart';

import 'package:flutter/foundation.dart';
import 'package:khesht/utils/platform_io.dart';

class SmsRoutingState {
  final bool enabled;
  final String personalPhone;

  const SmsRoutingState({this.enabled = true, this.personalPhone = ''});
}

class SmsRoutingSettings {
  static const _fileName = 'sms_routing_settings.json';
  static final ValueNotifier<SmsRoutingState> notifier = ValueNotifier(
    const SmsRoutingState(),
  );
  static Future<void>? _loadFuture;

  static bool get enabled => notifier.value.enabled;
  static String get personalPhone => notifier.value.personalPhone;

  static Future<void> ensureLoaded() {
    return _loadFuture ??= _load();
  }

  static Future<void> _load() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_fileName');
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return;
      notifier.value = SmsRoutingState(
        enabled: decoded['enabled'] is bool ? decoded['enabled'] as bool : true,
        personalPhone: decoded['personalPhone']?.toString().trim() ?? '',
      );
    } catch (_) {
      // تنظیم پیش‌فرض: ارسال عادی پیامک‌ها فعال بماند.
    }
  }

  static Future<void> setEnabled(bool value) async {
    await ensureLoaded();
    notifier.value = SmsRoutingState(
      enabled: value,
      personalPhone: personalPhone,
    );
    await _save();
  }

  static Future<void> setPersonalPhone(String value) async {
    await ensureLoaded();
    notifier.value = SmsRoutingState(
      enabled: enabled,
      personalPhone: value.trim(),
    );
    await _save();
  }

  static Future<void> _save() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_fileName');
      await file.writeAsString(
        jsonEncode({'enabled': enabled, 'personalPhone': personalPhone}),
        flush: true,
      );
    } catch (_) {}
  }
}
