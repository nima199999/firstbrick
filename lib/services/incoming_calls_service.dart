import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart' as permissions;

class IncomingCallsService {
  static const MethodChannel _channel = MethodChannel('khesht/incoming_calls');
  static const MethodChannel _smsChannel = MethodChannel('me.sms/send');
  static const EventChannel _events = EventChannel(
    'khesht/incoming_calls/events',
  );

  static Future<Map<String, int>> readIncomingCallTimes() async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      'readIncomingCallTimes',
    );
    return result?.map(
          (number, timestamp) => MapEntry(number, (timestamp as num).toInt()),
        ) ??
        <String, int>{};
  }

  static Future<Map<String, int>> readIncomingSmsTimes() async {
    final result = await _smsChannel.invokeMapMethod<String, dynamic>(
      'readIncomingSmsTimes',
    );
    return result?.map(
          (number, timestamp) => MapEntry(number, (timestamp as num).toInt()),
        ) ??
        <String, int>{};
  }

  static Future<List<RecentCall>> readRecentCalls() async {
    final result = await _channel.invokeListMethod<dynamic>('readRecentCalls');
    return (result ?? const [])
        .whereType<Map>()
        .map((entry) => RecentCall.fromMap(Map<String, dynamic>.from(entry)))
        .where((entry) => entry.number.isNotEmpty)
        .toList();
  }

  static Future<List<RecentSms>> readRecentSms() async {
    try {
      final result = await _smsChannel.invokeListMethod<dynamic>(
        'readRecentSms',
      );
      final messages = (result ?? const [])
          .whereType<Map>()
          .map((entry) => RecentSms.fromMap(Map<String, dynamic>.from(entry)))
          .where((entry) => entry.number.isNotEmpty)
          .toList();
      if (messages.isNotEmpty) return messages;
    } catch (_) {
      // Fall back to the existing SMS-times reader below.
    }

    final times = await readIncomingSmsTimes();
    return times.entries
        .map(
          (entry) => RecentSms(
            number: entry.key,
            timestamp: entry.value,
            body: '',
          ),
        )
        .toList();
  }

  static Future<String?> pickContactPhone() =>
      _channel.invokeMethod<String>('pickContactPhone');

  static Future<bool> openAppSettings() => permissions.openAppSettings();

  static Future<void> startMonitoring() =>
      _channel.invokeMethod<void>('startIncomingCallMonitoring');

  static Future<String?> readActiveIncomingCallNumber() =>
      _channel.invokeMethod<String>('readActiveIncomingCallNumber');

  static Future<void> bringAppToFrontForIncomingCall() =>
      _channel.invokeMethod<void>('bringAppToFrontForIncomingCall');

  static Stream<Map<String, dynamic>> get incomingCallEvents => _events
      .receiveBroadcastStream()
      .map((event) => Map<String, dynamic>.from(event as Map));
}

class RecentCall {
  final String number;
  final String? contactName;
  final int timestamp;
  final int type;

  const RecentCall({
    required this.number,
    this.contactName,
    required this.timestamp,
    required this.type,
  });

  factory RecentCall.fromMap(Map<String, dynamic> map) => RecentCall(
    number: map['number']?.toString() ?? '',
    contactName: map['contactName']?.toString().trim().isEmpty == true
        ? null
        : map['contactName']?.toString().trim(),
    timestamp: (map['timestamp'] as num?)?.toInt() ?? 0,
    type: (map['type'] as num?)?.toInt() ?? 0,
  );
}

class RecentSms {
  final String number;
  final String? contactName;
  final String body;
  final int timestamp;

  const RecentSms({
    required this.number,
    this.contactName,
    required this.body,
    required this.timestamp,
  });

  factory RecentSms.fromMap(Map<String, dynamic> map) => RecentSms(
    number: map['number']?.toString() ?? '',
    contactName: map['contactName']?.toString().trim().isEmpty == true
        ? null
        : map['contactName']?.toString().trim(),
    body: map['body']?.toString() ?? '',
    timestamp: (map['timestamp'] as num?)?.toInt() ?? 0,
  );
}
