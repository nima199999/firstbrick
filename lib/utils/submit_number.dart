String submitReferenceNumber({
  required int? invoiceId,
  required DateTime date,
}) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');

  return '${invoiceId ?? ''}/${twoDigits(date.hour)}'
      '${twoDigits(date.minute)}${twoDigits(date.second)}';
}

String compactSubmitReferenceNumber({
  required int? invoiceId,
  required DateTime date,
}) {
  final seconds = date.second.toString().padLeft(2, '0');
  return '${invoiceId ?? ''}/$seconds';
}
