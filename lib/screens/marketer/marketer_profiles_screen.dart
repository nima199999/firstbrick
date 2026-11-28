import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/marketer_document_policy.dart';
import 'package:khesht/models/monthly_report_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/repositories/marketer_repository.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

class MarketerListScreen extends StatefulWidget {
  const MarketerListScreen({super.key});
  @override
  State<MarketerListScreen> createState() => _MarketerListScreenState();
}

class _MarketerListScreenState extends State<MarketerListScreen> {
  final _repository = Get.find<MarketerRepository>();
  late Future<List<Person>> _people = _repository.allMarketers();

  Future<void> _create() async {
    final person = await editMarketer(context);
    if (person == null) return;
    await _repository.saveMarketer(person, isNew: true);
    if (mounted) setState(() => _people = _repository.allMarketers());
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _create,
            icon: const Icon(Icons.person_add_outlined),
            label: const Text('افزودن بازاریاب'),
          ),
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Person>>(
          future: _people,
          builder: (context, snapshot) {
            if (snapshot.hasError)
              return const Center(child: Text('خواندن بازاریابان انجام نشد.'));
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            if (snapshot.data!.isEmpty)
              return const Center(child: Text('هنوز بازاریابی ثبت نشده است.'));
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final person = snapshot.data![index];
                return Card(
                  color: const Color(0xFFFFF9EF),
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.badge_outlined),
                    ),
                    title: Text(person.name),
                    subtitle: Text(
                      '${person.isActive ? 'فعال' : 'غیرفعال'} • ${MarketerDocumentPolicy.parse(person.marketerDocumentMode).label}',
                      style: TextStyle(
                        color: person.isActive ? null : Colors.red,
                      ),
                    ),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              MarketerProfileScreen(marketer: person),
                        ),
                      );
                      if (mounted)
                        setState(() => _people = _repository.allMarketers());
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    ],
  );
}

class MarketerProfileScreen extends StatefulWidget {
  const MarketerProfileScreen({super.key, required this.marketer});
  final Person marketer;
  @override
  State<MarketerProfileScreen> createState() => _MarketerProfileScreenState();
}

class _MarketerProfileScreenState extends State<MarketerProfileScreen> {
  final _repository = Get.find<MarketerRepository>();
  late final Future<List<Invoice>> _invoices = _repository.invoicesFor(
    widget.marketer.uuid!,
  );
  final Map<int, Future<MonthlyReport>> _reports = {};
  final Map<String, String> _customerNames = {};
  late final Future<void> _names = _loadNames();
  int _visibleMonths = 5;
  bool _savingPermission = false;
  bool _savingActive = false;

  Future<void> _setActive(bool active) async {
    setState(() => _savingActive = true);
    try {
      await _repository.setMarketerActive(widget.marketer, active);
    } catch (_) {
      Get.snackbar('وضعیت بازاریاب', 'ذخیرهٔ وضعیت انجام نشد.');
    } finally {
      if (mounted) setState(() => _savingActive = false);
    }
  }

  Future<void> _loadNames() async {
    final invoices = await _invoices;
    final ids = invoices
        .map((invoice) => invoice.customerUuid)
        .toSet()
        .toList();
    final db = _repository.database;
    for (var offset = 0; offset < ids.length; offset += 400) {
      final end = offset + 400 < ids.length ? offset + 400 : ids.length;
      final people = await (db.select(
        db.person,
      )..where((person) => person.uuid.isIn(ids.sublist(offset, end)))).get();
      _customerNames.addAll({
        for (final person in people) person.uuid: person.name,
      });
    }
  }

  Future<void> _setPermission(MarketerDocumentPolicy mode) async {
    setState(() => _savingPermission = true);
    final old = widget.marketer.marketerDocumentMode;
    try {
      widget.marketer.marketerDocumentMode = mode.value;
      await _repository.saveMarketer(widget.marketer);
    } catch (_) {
      widget.marketer.marketerDocumentMode = old;
      Get.snackbar('مجوز بازاریاب', 'ذخیرهٔ مجوز انجام نشد.');
    } finally {
      if (mounted) setState(() => _savingPermission = false);
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.marketer.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'ویرایش مشخصات',
            onPressed: () async {
              final edited = await editMarketer(
                context,
                initial: widget.marketer,
              );
              if (edited == null) return;
              await _repository.saveMarketer(edited);
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          Card(
            color: const Color(0xFFFFF9EF),
            elevation: 3,
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.marketer.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (widget.marketer.phone?.isNotEmpty == true)
                    Text(
                      widget.marketer.phone!,
                      textDirection: TextDirection.ltr,
                    ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('بازاریاب فعال'),
                    subtitle: Text(
                      widget.marketer.isActive ? 'فعال' : 'غیرفعال',
                    ),
                    value: widget.marketer.isActive,
                    onChanged: _savingActive || _savingPermission
                        ? null
                        : _setActive,
                  ),
                  DropdownButtonFormField<MarketerDocumentPolicy>(
                    initialValue: MarketerDocumentPolicy.parse(
                      widget.marketer.marketerDocumentMode,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'مجوز ثبت اسناد',
                    ),
                    items: MarketerDocumentPolicy.values
                        .map(
                          (mode) => DropdownMenuItem(
                            value: mode,
                            child: Text(mode.label),
                          ),
                        )
                        .toList(),
                    onChanged: _savingPermission || _savingActive
                        ? null
                        : (mode) {
                            if (mode != null) _setPermission(mode);
                          },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'تنظیمات پس از همگام‌سازی به بازاریاب منتقل می‌شود.',
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          FutureBuilder<void>(
            future: _names,
            builder: (context, names) => FutureBuilder<List<Invoice>>(
              future: _invoices,
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('خواندن فروش انجام نشد.'),
                  );
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final grouped = <int, List<Invoice>>{};
                for (final invoice in snapshot.data!) {
                  final date = Jalali.fromDateTime(invoice.date);
                  grouped
                      .putIfAbsent(date.year * 100 + date.month, () => [])
                      .add(invoice);
                }
                final months = grouped.keys.toList()
                  ..sort((a, b) => b.compareTo(a));
                if (months.isEmpty)
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('هنوز فروشی برای این بازاریاب ثبت نشده است.'),
                  );
                return Column(
                  children: [
                    for (final key in months.take(_visibleMonths))
                      FutureBuilder<MonthlyReport>(
                        future: _reports.putIfAbsent(
                          key,
                          () => Get.find<ReportController>().monthlySnapshot(
                            key ~/ 100,
                            key % 100,
                            AppDate.lastDayInMonth(key ~/ 100, key % 100),
                            marketerUuid: widget.marketer.uuid,
                          ),
                        ),
                        builder: (context, report) => Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          color: const Color(0xFFFFF9EF),
                          elevation: 2,
                          child: ExpansionTile(
                            title: Text(
                              '${AppStrings.months[key % 100 - 1]} ${key ~/ 100}',
                            ),
                            subtitle: report.hasData
                                ? Wrap(
                                    spacing: 14,
                                    children: [
                                      Text(
                                        'فروش ${report.data!.totalSell.toFormattedString()}',
                                        style: const TextStyle(
                                          color: Colors.blue,
                                        ),
                                      ),
                                      Text(
                                        'سود ${report.data!.benefit.toFormattedString()}',
                                        style: TextStyle(
                                          color: report.data!.benefit >= 0
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                      Text('${report.data!.sellCount} فاکتور'),
                                    ],
                                  )
                                : Text(
                                    report.hasError
                                        ? 'محاسبه انجام نشد'
                                        : 'در حال محاسبه…',
                                  ),
                            children: [
                              for (final invoice
                                  in (grouped[key]!
                                    ..sort((a, b) => b.date.compareTo(a.date))))
                                ListTile(
                                  title: Text(
                                    _customerNames[invoice.customerUuid] ??
                                        'مشتری',
                                  ),
                                  subtitle: Text(
                                    '${invoice.isTemp ? 'پیش‌فاکتور' : 'فاکتور'} ${invoice.id} — ${AppDate.shortDate(invoice.date)}',
                                  ),
                                  trailing: Text(
                                    invoice.total.toFormattedString(),
                                    style: TextStyle(
                                      color: invoice.isTemp
                                          ? Colors.grey
                                          : null,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    if (months.length > _visibleMonths)
                      TextButton(
                        onPressed: () => setState(() => _visibleMonths += 5),
                        child: const Text('بیشتر'),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

Future<Person?> editMarketer(BuildContext context, {Person? initial}) =>
    showDialog<Person>(
      context: context,
      builder: (_) => _MarketerEditor(initial: initial),
    );

class _MarketerEditor extends StatefulWidget {
  const _MarketerEditor({this.initial});
  final Person? initial;
  @override
  State<_MarketerEditor> createState() => _MarketerEditorState();
}

class _MarketerEditorState extends State<_MarketerEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _phone = TextEditingController(text: widget.initial?.phone);
  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: AlertDialog(
      title: const Text('مشخصات بازاریاب'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'نام بازاریاب'),
              validator: (value) =>
                  value?.trim().isNotEmpty == true ? null : 'نام را وارد کنید.',
            ),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'شماره تماس'),
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            final person =
                widget.initial ??
                Person(
                  marketerDocumentMode: MarketerDocumentPolicy.invoice.value,
                );
            person.name = _name.text.trim();
            person.phone = _phone.text.trim();
            Navigator.pop(context, person);
          },
          child: const Text('ذخیره'),
        ),
      ],
    ),
  );
}
