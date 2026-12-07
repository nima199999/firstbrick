import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/syncing_progress_status.dart';
import 'package:khesht/utils/theme.dart';

class SyncStatusDialog extends StatefulWidget {
  const SyncStatusDialog({Key? key}) : super(key: key);

  @override
  State<SyncStatusDialog> createState() => _SyncStatusDialogState();
}

class _SyncStatusDialogState extends State<SyncStatusDialog>
    with SingleTickerProviderStateMixin {
  final SyncController _syncController = Get.find();
  final MainController _mainController = Get.find();
  late AnimationController _controller;
  bool _closeCheckScheduled = false;

  static const double _width = 300;
  static const double _height = 240;

  @override
  void initState() {
    super.initState();
    unawaited(_syncController.populatePendingSyncIssues());
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _closeWhenNoPendingData(bool isSyncing, int pendingCount) {
    if (_closeCheckScheduled || isSyncing || pendingCount > 0) return;
    _closeCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      _closeCheckScheduled = false;
      if (!mounted ||
          _syncController.syncingStatus.value != SyncProgressStatus.finished ||
          _syncController.allPendingCount() > 0) {
        return;
      }
      _mainController.hideSyncBox();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSyncing =
          _syncController.syncingStatus.value != SyncProgressStatus.finished;
      if (isSyncing) {
        if (!_controller.isAnimating) _controller.repeat();
      } else if (_controller.isAnimating) {
        _controller.stop();
      }

      final detail = _syncController.syncingDetail.value;
      final syncingLabel = _syncController.syncing.value;
      final phoneSyncSummary = _syncController.phoneSyncSummary.value;
      final issues = _syncController.syncingIssues.toList();
      final pendingCount = _syncController.allPendingCount();
      _closeWhenNoPendingData(isSyncing, pendingCount);
      final waitSeconds = _syncController.syncWaitSeconds.value;
      final waitLabel =
          '${(waitSeconds ~/ 60).toString().padLeft(2, '0')}'
          ':${(waitSeconds % 60).toString().padLeft(2, '0')}';
      return Container(
        width: _width,
        height: _height,
        margin: const EdgeInsets.all(AppDimensions.normal),
        padding: const EdgeInsets.all(AppDimensions.medium),
        decoration: AppTheme.thinBorder.copyWith(color: AppColors.itemLight),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                tooltip: 'بستن',
                onPressed: _mainController.hideSyncBox,
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: issues.isEmpty
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (syncingLabel.isNotEmpty)
                              Text(
                                syncingLabel,
                                textAlign: TextAlign.center,
                                style: AppTheme.bodySmall(context),
                              ),
                            if (syncingLabel.isNotEmpty)
                              const SizedBox(height: AppDimensions.small),
                            if (waitSeconds > 0) ...[
                              Text(
                                'ارسال بعدی تا $waitLabel',
                                textAlign: TextAlign.center,
                                style: AppTheme.bodySmall(context),
                              ),
                              const SizedBox(height: AppDimensions.small),
                            ],
                            if (pendingCount > 0) ...[
                              Text(
                                'ارسال‌نشده: $pendingCount',
                                textAlign: TextAlign.center,
                                style: AppTheme.bodySmall(context),
                              ),
                              const SizedBox(height: AppDimensions.small),
                            ],
                            Text(
                              detail.isNotEmpty
                                  ? detail
                                  : phoneSyncSummary.isNotEmpty
                                  ? phoneSyncSummary
                                  : pendingCount > 0
                                  ? 'در حال شناسایی ${pendingCount} مورد pending...'
                                  : 'مورد گیرکرده‌ای ثبت نشده است.',
                              textAlign: TextAlign.center,
                              style: AppTheme.bodySmall(context),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: issues
                              .map(
                                (issue) => ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.error_outline),
                                  title: Text(
                                    issue.title,
                                    style: AppTheme.bodySmall(context),
                                  ),
                                  subtitle: issue.detail.isEmpty
                                      ? null
                                      : Text(
                                          issue.detail,
                                          style: AppTheme.bodySmall(context),
                                        ),
                                ),
                              )
                              .toList(),
                        ),
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                _controller.repeat();
                _syncController.startSyncing(force: true, manual: true);
              },
              icon: RotationTransition(
                turns: _controller,
                child: const Icon(
                  Icons.sync,
                  size: AppDimensions.medium,
                  color: AppColors.textPrimary,
                ),
              ),
              label: Text(
                AppStrings.reSync,
                style: AppTheme.bodySmall(context),
              ),
            ),
          ],
        ),
      );
    });
  }
}
