import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/services/backup_service.dart';
import 'package:khesht/utils/strings.dart';
import 'package:shamsi_date/shamsi_date.dart';

class BackupDialog extends StatefulWidget {
  const BackupDialog({super.key, this.selectFromStorage = false});

  final bool selectFromStorage;

  @override
  State<BackupDialog> createState() => _BackupDialogState();
}

class _BackupDialogState extends State<BackupDialog> {
  final BackupService _service = Get.find();
  String? _selectedPath;
  String? _savedPathNotice;
  Timer? _savedPathNoticeTimer;
  bool _busy = false;
  bool _backupSavedInCurrentDialog = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectFromStorage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_pickBackupFromStorage());
      });
    } else {
      unawaited(_refreshBackupsSafely());
    }
  }

  Future<void> _refreshBackupsSafely() async {
    try {
      await _service.refreshBackups();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        Get.snackbar('پشتیبان اطلاعات', 'خواندن نسخه‌های پشتیبان انجام نشد.');
      }
    }
  }

  String _persianDigits(String value) {
    const latin = '0123456789';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    return value.split('').map((char) {
      final index = latin.indexOf(char);
      return index < 0 ? char : persian[index];
    }).join();
  }

  String _dateLabel(DateTime date) {
    final jalali = Jalali.fromDateTime(date);
    final weekday = AppStrings.days[jalali.weekDay - 1];
    final month = AppStrings.months[jalali.month - 1];
    return '$weekday ${_persianDigits(jalali.day.toString())} $month '
        'ساعت ${_persianDigits(jalali.hour.toString())}';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '${_persianDigits(bytes.toString())} بایت';
    if (bytes < 1024 * 1024) {
      return '${_persianDigits((bytes / 1024).toStringAsFixed(1))} کیلوبایت';
    }
    return '${_persianDigits((bytes / (1024 * 1024)).toStringAsFixed(2))} مگابایت';
  }

  Future<void> _shareBackup(BackupEntry entry) async {
    try {
      await _service.shareBackup(entry);
    } catch (_) {
      if (mounted) {
        Get.snackbar(
          'پشتیبان اطلاعات',
          'اشتراک‌گذاری نسخهٔ پشتیبان انجام نشد.',
        );
      }
    }
  }

  Future<void> _shareSelected() async {
    final selectedPath = _selectedPath;
    if (selectedPath == null) return;
    final entry = _service.backups.firstWhereOrNull(
      (item) => item.path == selectedPath,
    );
    if (entry == null) return;
    await _shareBackup(entry);
  }

  Future<void> _createNow() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final entry = await _service.createBackupNow();
      if (!mounted) return;
      if (entry != null) {
        _savedPathNoticeTimer?.cancel();
        final savedPath = _service.lastManualExportPath ?? entry.path;
        setState(() {
          _selectedPath = entry.path;
          _savedPathNotice = savedPath;
          _busy = false;
          _backupSavedInCurrentDialog = true;
        });
        _savedPathNoticeTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) setState(() => _savedPathNotice = null);
        });
        Get.snackbar(
          'پشتیبان اطلاعات',
          'نسخهٔ پشتیبان ذخیره شد.\nمسیر ذخیره:\n$savedPath',
          duration: const Duration(seconds: 3),
        );
      } else {
        setState(() => _busy = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        Get.snackbar('پشتیبان اطلاعات', 'ساخت نسخهٔ پشتیبان انجام نشد.');
      }
    }
  }

  Future<void> _pickBackupFromStorage() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final imported = await _service.importBackupFromStorage();
      if (!mounted) return;
      setState(() => _busy = false);
      if (imported == null) return;
      setState(() => _selectedPath = imported);
      Get.snackbar(
        'پشتیبان اطلاعات',
        'فایل انتخاب شد؛ برای ادامه دکمهٔ بازیابی را بزنید.',
      );
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        Get.snackbar(
          'پشتیبان اطلاعات',
          error is PlatformException
              ? error.message ?? 'خواندن فایل انتخاب‌شده انجام نشد.'
              : 'خواندن فایل انتخاب‌شده انجام نشد: $error',
        );
      }
    }
  }

  @override
  void dispose() {
    _savedPathNoticeTimer?.cancel();
    super.dispose();
  }

  Future<void> _restoreSelected() async {
    final selectedPath = _selectedPath;
    if (selectedPath == null) return;
    final entry = _service.backups.firstWhereOrNull(
      (item) => item.path == selectedPath,
    );
    if (entry == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('بازیابی اطلاعات'),
        content: const Text(
          'اطلاعات فعلی با این نسخه جایگزین می‌شود و برنامه بسته خواهد شد. ادامه می‌دهید؟',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('بازیابی'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    Navigator.pop(context);
    await _service.restoreBackup(entry);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Row(
          textDirection: TextDirection.rtl,
          children: [
            const Expanded(child: Text('پشتیبان اطلاعات')),
            IconButton(
              tooltip: AppStrings.close,
              onPressed: _busy ? null : () => Navigator.pop(context),
              icon: const Icon(Icons.close_outlined),
            ),
          ],
        ),
        content: SizedBox(
          width: 360,
          height: 390,
          child: Column(
            children: [
              if (_savedPathNotice != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'محل ذخیره پشتیبان:\n$_savedPathNotice',
                    textDirection: TextDirection.ltr,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (_busy && _service.backups.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (_service.backups.isEmpty) {
                      return const Center(
                        child: Text(
                          'بکاپ داخلی پیدا نشد. با دکمهٔ «انتخاب فایل پشتیبان از حافظه»، فایل .sqlite را از Downloads یا پوشهٔ Backup انتخاب کنید.',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: _service.backups.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final entry = _service.backups[index];
                        final selected = entry.path == _selectedPath;
                        return Card(
                          color: selected
                              ? Theme.of(context).colorScheme.primaryContainer
                              : null,
                          child: ListTile(
                            leading: Radio<String>(
                              value: entry.path,
                              groupValue: _selectedPath,
                              onChanged: (value) =>
                                  setState(() => _selectedPath = value),
                            ),
                            title: Text(_dateLabel(entry.createdAt)),
                            subtitle: Text(
                              '${entry.slotTitle} • ${_formatFileSize(entry.sizeBytes)}',
                            ),
                            onTap: () =>
                                setState(() => _selectedPath = entry.path),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _selectedPath == null || _busy
                            ? null
                            : _restoreSelected,
                        icon: const Icon(Icons.restore_outlined, size: 19),
                        label: const Text('بازیابی'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _selectedPath == null || _busy
                            ? null
                            : _shareSelected,
                        icon: const Icon(Icons.folder_zip_outlined, size: 19),
                        label: const Text('فایل سرور'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _busy || _backupSavedInCurrentDialog
                        ? null
                        : _createNow,
                    icon: const Icon(Icons.save_outlined, size: 19),
                    label: const Text('پشتیبان‌گیری اکنون'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _pickBackupFromStorage,
                    icon: const Icon(Icons.folder_open_outlined, size: 19),
                    label: const Text('انتخاب فایل پشتیبان از حافظه'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
