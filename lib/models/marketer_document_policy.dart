enum MarketerDocumentPolicy {
  invoice('invoice', 'فقط فاکتور'),
  proforma('proforma', 'فقط پیش‌فاکتور'),
  both('both', 'فاکتور و پیش‌فاکتور');

  const MarketerDocumentPolicy(this.value, this.label);
  final String value;
  final String label;

  bool allows(bool isProforma) =>
      this == both || (isProforma ? this == proforma : this == invoice);

  static MarketerDocumentPolicy parse(String? value) =>
      values.firstWhere((mode) => mode.value == value, orElse: () => invoice);
}
