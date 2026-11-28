import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/services/incoming_calls_service.dart';

void main() {
  test('reads the cached contact name from a recent call', () {
    final call = RecentCall.fromMap({
      'number': '09120000000',
      'contactName': 'راننده آقای رضایی',
      'timestamp': 123,
      'type': 1,
    });

    expect(call.number, '09120000000');
    expect(call.contactName, 'راننده آقای رضایی');
  });

  test('treats an empty cached contact name as missing', () {
    final call = RecentCall.fromMap({
      'number': '09120000000',
      'contactName': '  ',
    });

    expect(call.contactName, isNull);
  });

  test('reads the sender, timestamp and body of a recent SMS', () {
    final message = RecentSms.fromMap({
      'number': '09120000000',
      'timestamp': 456,
      'body': 'آخرین پیامک دریافتی',
    });

    expect(message.number, '09120000000');
    expect(message.timestamp, 456);
    expect(message.body, 'آخرین پیامک دریافتی');
  });
}
