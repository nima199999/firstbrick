import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/services/statement_bank_settings.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/submit_number.dart';
import 'package:khesht/utils/sync_status.dart';

class SmsMessageGenerator {
  static bool invoiceHasProductName(Invoice invoice, String productName) {
    return invoice.details.any((detail) {
      final ware = detail.ware;
      final names = <String>[
        detail.wareNameSnapshot ?? '',
        ware?.name ?? '',
        ware?.fullName ?? '',
        ware?.nameWithCategoryWithColor(detail.color) ?? '',
        ware?.category?.name ?? '',
        ware?.category?.fullName ?? '',
        ware?.category?.factory?.name ?? '',
      ];
      return names.any((name) => name.trim().contains(productName));
    });
  }

  static bool invoiceHasNanoProduct(Invoice invoice) =>
      invoiceHasProductName(invoice, 'نانو');

  static bool invoiceHasResinProduct(Invoice invoice) =>
      invoiceHasProductName(invoice, 'رزین');

  static String nanoProductReminder() =>
      'تذکر مهم\n'
      'مشتری گرامی\n'
      'لطفا قبل از استفاده از نانو حتما گالن نانو را بخوبی هم بزنید تا ذرات نانو با مایع مخلوط شوند و هنگام استفاده باید حتما یکبار نانو بزنید و تا عمق یکسانت در آجر یا ملات اجر نفوذ کند در غیر اینصورت نانو کارایی لازم را نخاهد داشت';

  static String resinProductReminder() =>
      'تذکر مهم:\n\n'
      'روغن رزین\n'
      'براق کننده سطوح آجری\n\n'
      'برای استفاده از رزین حتما باید اول با نانو سطح مورد نظر را ابگریز یا ضد اب کنید و پس از خشک شدن کامل(حداقل 24 ساعت بعد) و پس از خشک شدن کامل بطوریکه مغز کار خشک شود و با احتیاط از روغن رزین برای براقی کار استفاده نمایید';

  static String factoryForDriver(
    Submit submit, {
    Map<String, Factory> replacements = const <String, Factory>{},
    bool requireFactoryAddress = true,
  }) {
    final factories = factorySources(
      submit,
      requireFactoryAddress: requireFactoryAddress,
    );

    final factoryNames = <String>[];
    for (var element in factories) {
      final name = element.name.trim();
      if (name.isNotEmpty && !factoryNames.contains(name)) {
        factoryNames.add(name);
      }
    }
    if (factoryNames.isEmpty) {
      return '';
    }

    final displayFactories = factories
        .map((factory) => replacements[factoryKey(factory)] ?? factory)
        .toList();
    final displayFactoryNames = displayFactories
        .map((factory) => factory.name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    String result = '"${AppStrings.appTitle}"\n\n';
    result +=
        '${AppStrings.factoryAddress} ${displayFactoryNames.length > 1 ? ' (بارگیری از ${displayFactoryNames.length} کارخانه)' : ''}: \n\n';
    result += displayFactoryNames.map((name) => 'کارخانه $name').join('، ');

    return result;
  }

  /// The distinct source factories represented in a driver's load SMS.
  static List<Factory> factorySources(
    Submit submit, {
    bool requireFactoryAddress = true,
  }) {
    final factories = <String, Factory>{};
    for (final detail in submit.details) {
      if (detail.syncStatus == SyncStatus.deleted || detail.qty <= 0) continue;
      final factory = detail.ware?.category?.factory;
      if (factory == null ||
          (requireFactoryAddress && factory.address?.trim().isEmpty != false)) {
        continue;
      }
      factories.putIfAbsent(factoryKey(factory), () => factory);
    }
    return factories.values.toList(growable: false);
  }

  static String factoryKey(Factory factory) {
    return factory.uuid?.isNotEmpty == true
        ? factory.uuid!
        : '${factory.name}|${factory.address?.trim() ?? ''}';
  }

  /// For multi-factory loads, creates one SMS per factory so that each
  /// factory's items and address stay together in the driver's message.
  static List<String> factoryMessagesByFactory(
    Submit submit, {
    String recipientTitle = 'راننده محترم',
    Map<String, Factory> replacements = const <String, Factory>{},
    bool includeFactoryAddress = true,
  }) {
    final groups = <String, _FactorySmsGroup>{};
    for (final detail in submit.details) {
      if (detail.syncStatus == SyncStatus.deleted || detail.qty <= 0) continue;
      final factory = detail.ware?.category?.factory;
      final address = factory?.address?.trim() ?? '';
      if (factory == null || (includeFactoryAddress && address.isEmpty)) {
        continue;
      }
      final key = factoryKey(factory);
      groups
          .putIfAbsent(
            key,
            () => _FactorySmsGroup(factory: factory, details: <SubmitDetail>[]),
          )
          .details
          .add(detail);
    }

    final effectiveGroups = <String, _FactorySmsGroup>{};
    for (final group in groups.values) {
      final sourceKey = factoryKey(group.factory);
      final replacement = replacements[sourceKey];
      final displayFactory = replacement ?? group.factory;
      final effectiveGroup = effectiveGroups.putIfAbsent(
        factoryKey(displayFactory),
        () => _FactorySmsGroup(
          factory: displayFactory,
          details: <SubmitDetail>[],
        ),
      );
      effectiveGroup.details.addAll(group.details);
      if (replacement != null && factoryKey(replacement) != sourceKey) {
        effectiveGroup.withoutPackDetails.addAll(group.details);
      }
    }

    if (effectiveGroups.length <= 1) {
      final intro = factoryForDriver(
        submit,
        replacements: replacements,
        requireFactoryAddress: includeFactoryAddress,
      );
      if (intro.isEmpty || effectiveGroups.isEmpty) return <String>[];
      final group = effectiveGroups.values.first;
      return <String>[
        intro,
        _factoryDetailMessage(
          group,
          group.factory,
          includeFactoryAddress: includeFactoryAddress,
        ),
      ];
    }

    final factoryNames = effectiveGroups.values
        .map((group) => group.factory.name.trim())
        .where((name) => name.isNotEmpty)
        .map((name) => 'کارخانه $name')
        .join('، ');
    final messages = <String>[
      '"${AppStrings.appTitle}"\n\n'
          '$recipientTitle بارگیری بار شما از ${effectiveGroups.length} کارخانه '
          'به شرح ذیل می‌باشد.\n'
          '$factoryNames',
    ];
    messages.addAll(
      effectiveGroups.values.map(
        (group) => _factoryDetailMessage(
          group,
          group.factory,
          includeFactoryAddress: includeFactoryAddress,
        ),
      ),
    );
    return messages;
  }

  /// Builds the driver's load SMS from the selected parts.
  ///
  /// The factory name is always included. Factory address and invoice items
  /// are independent so that selecting both produces one combined message,
  /// while selecting only one never adds the other part implicitly.
  static List<String> driverLoadMessages(
    Submit submit, {
    required bool includeFactoryAddress,
    required bool includeInvoiceItems,
    Map<String, Factory> replacements = const <String, Factory>{},
  }) {
    if (!includeFactoryAddress && !includeInvoiceItems) return <String>[];

    final groups = <String, _FactorySmsGroup>{};
    for (final detail in submit.details) {
      if (detail.syncStatus == SyncStatus.deleted || detail.qty <= 0) {
        continue;
      }
      final factory = detail.ware?.category?.factory;
      if (factory == null) continue;
      groups
          .putIfAbsent(
            factoryKey(factory),
            () => _FactorySmsGroup(factory: factory, details: <SubmitDetail>[]),
          )
          .details
          .add(detail);
    }

    final effectiveGroups = <String, _FactorySmsGroup>{};
    for (final group in groups.values) {
      final sourceKey = factoryKey(group.factory);
      final replacement = replacements[sourceKey];
      final displayFactory = replacement ?? group.factory;
      final effectiveGroup = effectiveGroups.putIfAbsent(
        factoryKey(displayFactory),
        () => _FactorySmsGroup(
          factory: displayFactory,
          details: <SubmitDetail>[],
        ),
      );
      effectiveGroup.details.addAll(group.details);
      if (replacement != null && factoryKey(replacement) != sourceKey) {
        effectiveGroup.withoutPackDetails.addAll(group.details);
      }
    }

    return effectiveGroups.values
        .map(
          (group) => _factoryDetailMessage(
            group,
            group.factory,
            includeFactoryAddress: includeFactoryAddress,
            includeInvoiceItems: includeInvoiceItems,
          ),
        )
        .toList(growable: false);
  }

  static String _factoryDetailMessage(
    _FactorySmsGroup group,
    Factory displayFactory, {
    bool includeFactoryAddress = true,
    bool includeInvoiceItems = true,
  }) {
    final items = includeInvoiceItems
        ? group.details
              .map(
                (detail) => _itemLine(
                  detail,
                  includePackCount: !group.withoutPackDetails.contains(detail),
                ),
              )
              .join('\n')
        : '';
    final address = displayFactory.address?.trim() ?? '';
    final addressLine = includeFactoryAddress && address.isNotEmpty
        ? '\n\nآدرس کارخانه ${displayFactory.name}: $address'
        : '';
    final itemsSection = includeInvoiceItems ? '\nاقلام:\n$items' : '';
    final factoryTitle = displayFactory.name.trim() == 'کالاهای متفرقه'
        ? ''
        : '${displayFactory.name}\n';
    return '"${AppStrings.appTitle}"\n\n'
        '$factoryTitle'
        '$itemsSection'
        '$addressLine';
  }

  static String customerForDriver(
    Submit submit,
    String customerName,
    String customerPhone,
  ) {
    final customerContact = [customerName.trim(), customerPhone.trim()]
        .where((value) => value.isNotEmpty)
        .join(' - ');
    final address = submit.address?.address?.trim() ?? '';
    if (address.isEmpty) return customerContact;

    String result =
        '"${AppStrings.appTitle}  ${AppDate.shortDate(submit.date)}"\n\n';
    result += '${AppStrings.customerAddress} : $address\n';
    result += customerContact;

    return result;
  }

  static String cancelDriverForSupplier({
    String? driverName,
    String? driverPhone,
  }) {
    final name = driverName?.trim() ?? '';
    final driverText = name.isEmpty ? 'راننده معرفی‌شده' : 'راننده $name';
    final phone = driverPhone?.trim() ?? '';
    final phoneText = phone.isEmpty ? '' : ' با شماره تماس $phone';
    return '"${AppStrings.appTitle}"\n\n'
        'تامین کننده محترم\n'
        '$driverText$phoneText لغو شد.\n'
        'راننده بعدی متعاقبا معرفی میشود.';
  }

  static String driverForCustomer(Submit submit, {String? driverPhone}) {
    if (submit.driver == null) {
      return '';
    }

    String result =
        '"${AppStrings.appTitle}  ${AppDate.shortDate(submit.date)}"\n\n';
    result += '${AppStrings.riverDetails} : ${submit.driver!.name}\n';
    final phone = driverPhone?.trim().isNotEmpty == true
        ? driverPhone!.trim()
        : submit.driver!.phone?.trim();
    if (phone?.isNotEmpty == true) {
      result += '${AppStrings.phone} : $phone\n';
    }
    if (submit.fare > 0) {
      result +=
          'کرایه حمل مبلغ ${submit.fare.toFormattedString().replaceAll(',', '/')} ریال';
    }

    return result;
  }

  static String fareForDriver(Submit submit) {
    if (submit.fare <= 0) return '';
    final amount = submit.fare.toFormattedString().replaceAll(',', '/');
    return 'کرایه حمل و بارگیری شما به مشتری مبلغ $amount ریال اعلام گردید';
  }

  static String driverForSupplier(Submit submit, {String? driverPhone}) {
    if (submit.driver == null) {
      return '';
    }

    String result =
        '"${AppStrings.appTitle}  ${AppDate.shortDate(submit.date)}"\n\n';
    result += '${AppStrings.riverDetails} : ${submit.driver!.name}\n';
    final phone = driverPhone?.trim().isNotEmpty == true
        ? driverPhone!.trim()
        : submit.driver!.phone?.trim();
    if (phone?.isNotEmpty == true) {
      result += '${AppStrings.phone} : $phone\n';
    }
    return result;
  }

  static String supplierPhoneForDriver(Person supplier) {
    final phones = <String>{};
    final mainPhone = supplier.phone?.trim() ?? '';
    if (mainPhone.isNotEmpty) phones.add(mainPhone);
    for (final phone in supplier.phones) {
      final value = phone.phone?.trim() ?? '';
      if (value.isNotEmpty) phones.add(value);
    }
    if (phones.isEmpty) return '';

    String result = '"${AppStrings.appTitle}"\n\n';
    result += '${AppStrings.supplier} : ${supplier.name}\n';
    result += '${AppStrings.phone} : ${phones.join('، ')}';
    return result;
  }

  static String customerAddressForSupplier(Submit submit) {
    final address = submit.address?.address?.trim() ?? '';
    if (address.isEmpty) return '';
    return '"${AppStrings.appTitle}"\n\nآدرس مشتری : $address';
  }

  static String factoryForCustomer(Submit submit) => factoryForDriver(submit);

  static String listForSupplier(
    Invoice invoice,
    Submit submit,
    Person customer,
    Person supplier,
  ) {
    if (submit.details.isEmpty) {
      return '';
    }

    String result = '"${AppStrings.appTitle}"\n\n';
    result += '${AppStrings.date} : ${AppDate.shortDate(submit.date)}\n';
    result +=
        '${AppStrings.supplierSmsMessage} ${submitReferenceNumber(invoiceId: invoice.id, date: submit.date)}\n';

    for (var element in submit.details) {
      if (element.supplierUuid == supplier.uuid) {
        result +=
            '${element.qty.toFormattedString()} ${element.ware?.unit ?? ''} ${element.ware?.category?.name ?? ''} ${element.ware?.name ?? ''} ${_colorName(element)} ${element.packCount > 0 ? '(${element.packCount} ${AppStrings.pack})' : ''}\n';
      }
    }

    return result;
  }

  static String listForDriver(Submit submit) {
    if (submit.details.isEmpty) {
      return '';
    }

    String result = '"${AppStrings.appTitle}"\n\n';
    result += '${AppStrings.driverSmsMessage}\n';

    for (var element in submit.details) {
      result += '${_itemLine(element)}\n';
    }

    return result;
  }

  static String listForCustomer(Invoice invoice, Submit submit) {
    if (submit.details.isEmpty) {
      return '';
    }

    String result = '"${AppStrings.appTitle}"\n\n';
    result +=
        '${AppStrings.customerSmsMessage(submitReferenceNumber(invoiceId: invoice.id, date: submit.date))}\n';

    for (var element in submit.details) {
      result += '${_itemLine(element)}\n';
    }

    return result;
  }

  static String customerDeliveryAddress(String address) {
    final value = address.trim();
    if (value.isEmpty) return '';
    return 'مشتری گرامی آدرس زیر برای تحویل بار شما میباشد لطفا در صورت مغایرت اطلاع دهید\n\n'
        'آدرس:\n$value';
  }

  static String _itemLine(SubmitDetail detail, {bool includePackCount = true}) {
    final ware = detail.ware;
    final name = [
      ware?.category?.name ?? '',
      ware?.name ?? '',
      _colorName(detail),
    ].where((part) => part.trim().isNotEmpty).join(' ');
    final numberPerPack = ware?.numberPerPack ?? 0;
    final pack = includePackCount && detail.packCount > 0 && numberPerPack > 0
        ? ' (${detail.packCount} بسته $numberPerPack تایی)'
        : '';
    return 'تعداد ${detail.qty.toFormattedString()} ${ware?.unit ?? ''} '
            '$name$pack'
        .trim();
  }

  static String _colorName(SubmitDetail detail) {
    final directName = detail.color?.displayName.trim() ?? '';
    if (directName.isNotEmpty) return directName;

    final colorUuid = detail.colorUuid?.trim() ?? '';
    if (colorUuid.isEmpty) return '';
    for (final categoryColor
        in detail.ware?.category?.colors ?? const <CategoryColor>[]) {
      if (categoryColor.colorUuid == colorUuid) {
        return categoryColor.color?.displayName.trim() ?? '';
      }
    }
    return '';
  }

  static String customerWelcome() {
    return AppStrings.customerWelcome;
  }

  static String customerRemainReminder(
    Person customer, {
    bool sendReport = false,
    int? remainOverride,
  }) {
    final remain = remainOverride ?? customer.summary.remain;
    if (remain == 0) {
      return '';
    }

    final roundedRemain = (remain.abs() ~/ 100000) * 100000;
    if (remain < 0) {
      var result =
          'مشتری گرامی: مبلغ ${roundedRemain.toFormattedString()} ریال '
          'مانده حساب طلبکار میباشید لطفا شماره حساب بانکی خود را برای واریز '
          'مبلغ مذکور ارسال بفرمایید. با تشکر دنیای آجر تهران';
      if (sendReport) {
        final cacheVersion = DateTime.now().millisecondsSinceEpoch;
        result +=
            '\n${AppStrings.seeReportLink}\n'
            '${AppConstants.imageUrl}/Person/${customer.uuid}.pdf?v=$cacheVersion';
      }
      return result;
    }

    String result = '"${AppStrings.appTitle}"\n';
    result += '${AppStrings.customerRemain(roundedRemain)}\n';
    if (sendReport) {
      result += '${AppStrings.seeReportLink}\n';
      final cacheVersion = DateTime.now().millisecondsSinceEpoch;
      result +=
          '${AppConstants.imageUrl}/Person/${customer.uuid}.pdf?v=$cacheVersion\n\n';
    }
    final bankInfo = StatementBankSettings.value;
    final bankLines = <String>[
      if (bankInfo.cardNumber.trim().isNotEmpty)
        'شماره کارت: ${bankInfo.cardNumber.trim()}',
      if (bankInfo.shebaNumber.trim().isNotEmpty)
        'شماره شبا: ${bankInfo.shebaNumber.trim()}',
      if (bankInfo.bankName.trim().isNotEmpty)
        'بانک / صاحب حساب: ${bankInfo.bankName.trim()}',
    ];
    result +=
        '${bankLines.isEmpty ? AppStrings.cartNumber : bankLines.join('\n')}\n';

    return result;
  }

  static String payNotification(
    Person person,
    Pay pay, {
    bool isSupplier = false,
  }) {
    if (isSupplier && !pay.isReceive && pay.isCheque) {
      final chequeNumber =
          pay.cheque?.code?.trim() ?? pay.chequeNumber?.trim() ?? '';
      return 'همکار گرامی ${person.name}:\n'
          'مبلغ ${pay.amount.abs().toFormattedString()} ریال طی یک فقره چک '
          'بشماره $chequeNumber بنام شما صادر گردید';
    }

    if (isSupplier && !pay.isReceive) {
      return 'همکار گرامی ${person.name}:\n'
          'مبلغ ${pay.amount.abs().toFormattedString()} ریال در تاریخ '
          '${AppDate.shortDate(pay.date)} بحساب شما واریز گردید.\n'
          'مانده حساب شما ${person.summary.remain.abs().toFormattedString()} ریال میباشد';
    }

    if (pay.isReceive) {
      return '"${AppStrings.appTitle}"\n'
          'مشتری گرامی ${person.name}\n'
          'مبلغ ${pay.amount.abs().toFormattedString()} ریال پرداخت شما تأیید شد.\n'
          'مانده حساب شما ${person.summary.remain.abs().toFormattedString()} ریال می‌باشد.\n'
          'تاریخ: ${AppDate.shortDate(pay.date)}';
    }

    return '"${AppStrings.appTitle}"\n'
        '${person.name} محترم، پرداخت شما به مبلغ '
        '${pay.amount.abs().toFormattedString()} ریال در تاریخ '
        '${AppDate.shortDate(pay.date)} ثبت شد.';
  }

  static String statementLink(
    Person person, {
    String extension = 'png',
    DateTime? fromDate,
    DateTime? toDate,
    int? remainOverride,
  }) {
    final uuid = person.uuid ?? '';
    final balance = remainOverride ?? person.summary.remain;
    final balanceStatus = balance == 0
        ? 'تسویه'
        : balance > 0
        ? 'بدهکار میباشید'
        : 'بستانکار میباشید';
    final range = fromDate == null
        ? ''
        : 'از ${AppDate.shortDate(fromDate)} تا ${AppDate.shortDate(toDate ?? fromDate)}\n';
    final cacheVersion = DateTime.now().millisecondsSinceEpoch;
    return 'آقای ${person.name}، صورتحساب شما با مبلغ مانده '
        '${balance.abs().toInt().toFormattedString()} ریال ($balanceStatus) به‌شرح زیر می‌باشد.\n'
        '$range'
        'برای دیدن صورتحساب چاپی لطفاً لینک زیر را کلیک نمایید.\n'
        '${AppConstants.imageUrl}/Person/$uuid.$extension?v=$cacheVersion';
  }

  static String supplierStatementLink(
    Person supplier, {
    String extension = 'pdf',
    DateTime? fromDate,
    DateTime? toDate,
    int? remainOverride,
  }) {
    final uuid = supplier.uuid ?? '';
    final balance = remainOverride ?? supplier.summary.remain;
    final balanceStatus = balance == 0
        ? 'تسویه هستید'
        : balance > 0
        ? 'بدهکار هستید'
        : 'بستانکار هستید';
    final name = supplier.name
        .replaceAll(RegExp(r'\s*[\(（][^\)）]*[\)）]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final range = fromDate == null
        ? ''
        : 'از ${AppDate.shortDate(fromDate)} تا ${AppDate.shortDate(toDate ?? fromDate)}\n';
    final cacheVersion = DateTime.now().millisecondsSinceEpoch;
    return 'همکار گرامی، $name، مانده حساب شما مبلغ '
        '${balance.abs().toInt().toFormattedString()} ریال $balanceStatus.\n'
        '$range'
        'لینک صورت حساب برای بررسی جزییات به‌پیوست می‌باشد:\n'
        '${AppConstants.imageUrl}/Person/$uuid.$extension?v=$cacheVersion';
  }

  static String invoiceLink(Person customer, Invoice invoice) {
    String result = '"${AppStrings.dearCustomer} ${customer.name}"\n';
    result +=
        '${AppStrings.invoiceInfoSms(AppDate.shortDate(invoice.date), invoice.id.toString(), invoice.total.toFormattedString())}\n';
    result += '${AppStrings.seeInvoiceLink}\n';
    // The server resolves the stored image format (JPEG/PNG) by UUID.
    // Keeping the link extensionless avoids 404s when the upload format changes.
    final cacheVersion = DateTime.now().millisecondsSinceEpoch;
    result +=
        '${AppConstants.imageUrl}/Invoice/${invoice.uuid}?v=$cacheVersion';

    return result;
  }

  static String invoiceChangedLink(Invoice invoice, {bool includeLink = true}) {
    var result =
        'مشتری گرامی فاکتور شما تغییر کرد.\n'
        'مبلغ جدید فاکتور: ${invoice.total.toFormattedString()} ریال';
    final description = invoice.desc?.trim() ?? '';
    if (description.isNotEmpty) {
      result += '\nتوضیحات: $description';
    }
    if (includeLink) {
      final cacheVersion = DateTime.now().millisecondsSinceEpoch;
      result +=
          '\n${AppStrings.seeInvoiceLink}\n${AppConstants.imageUrl}/Invoice/${invoice.uuid}?v=$cacheVersion';
    }
    return result;
  }
}

class _FactorySmsGroup {
  final Factory factory;
  final List<SubmitDetail> details;
  final Set<SubmitDetail> withoutPackDetails;

  _FactorySmsGroup({
    required this.factory,
    required this.details,
    Set<SubmitDetail>? withoutPackDetails,
  }) : withoutPackDetails = withoutPackDetails ?? <SubmitDetail>{};
}
