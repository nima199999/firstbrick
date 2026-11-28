import 'dart:convert';

const supplierAccountantTagPrefix = 'supplier_accountant:';

Map<String, dynamic>? supplierAccountantMetadata(String? tag) {
  if (tag == null || !tag.startsWith(supplierAccountantTagPrefix)) return null;
  try {
    final value = jsonDecode(tag.substring(supplierAccountantTagPrefix.length));
    return value is Map<String, dynamic> ? value : null;
  } catch (_) {
    return null;
  }
}

String supplierAccountantTag({
  required String name,
  required int smsRecipientMode,
}) =>
    '$supplierAccountantTagPrefix${jsonEncode({
      'name': name,
      'smsRecipientMode': smsRecipientMode,
    })}';
