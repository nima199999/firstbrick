import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/utils/sync_status.dart';

void main() {
  test('merges duplicate invoice lines by ware and color', () {
    final merged = InvoiceRepository.mergeDuplicateDetails([
      InvoiceDetail(
        uuid: 'line-1',
        invoiceUuid: 'invoice-1',
        wareUuid: 'ware-1',
        colorUuid: 'color-1',
        row: 3,
        qty: 4,
        price: 100,
        syncStatus: SyncStatus.synced,
      ),
      InvoiceDetail(
        uuid: 'line-2',
        invoiceUuid: 'invoice-1',
        wareUuid: 'ware-1',
        colorUuid: 'color-1',
        row: 1,
        qty: 6,
        price: 100,
        syncStatus: SyncStatus.pending,
      ),
    ]);

    expect(merged, hasLength(1));
    expect(merged.single.uuid, 'line-1');
    expect(merged.single.qty, 10);
    expect(merged.single.row, 1);
    expect(merged.single.syncStatus, SyncStatus.pending);
  });

  test('keeps deleted lines separate for delete synchronization', () {
    final merged = InvoiceRepository.mergeDuplicateDetails([
      InvoiceDetail(
        uuid: 'line-active',
        invoiceUuid: 'invoice-1',
        wareUuid: 'ware-1',
        qty: 4,
      ),
      InvoiceDetail(
        uuid: 'line-deleted',
        invoiceUuid: 'invoice-1',
        wareUuid: 'ware-1',
        qty: 2,
        syncStatus: SyncStatus.deleted,
      ),
    ]);

    expect(merged, hasLength(2));
  });
}
