import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/utils/submit_number.dart';

void main() {
  test('formats voucher number from invoice and six-digit time', () {
    expect(
      submitReferenceNumber(
        invoiceId: 3252,
        date: DateTime(2026, 1, 1, 19, 52, 34),
      ),
      '3252/195234',
    );
  });
}
