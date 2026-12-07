import 'dart:math' as math;

import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/utils/sync_status.dart';

/// Keeps every profit calculation on the same cost basis.
///
/// A valid supplier or warehouse supply row is authoritative for delivered
/// quantity. When no such row exists, the product purchase price is used for
/// the invoice quantity that is still unsupplied.
class InvoicePurchaseCost {
  const InvoicePurchaseCost._();

  /// Returns the price to use for customer-invoice quantity that has not
  /// been delivered yet. The catalog price is authoritative while the item
  /// is still pending; the invoice snapshot is a fallback for legacy rows
  /// whose product has no usable current price.
  static int currentPriceForUndelivered(InvoiceDetail detail) {
    final currentPrice = detail.ware?.buyPrice;
    if (currentPrice != null && currentPrice > 0) return currentPrice;
    return detail.buyPriceSnapshot ?? 0;
  }

  static List<SubmitDetail> submittedDetailsFor(
    InvoiceDetail detail,
    Iterable<Submit> submits, {
    Iterable<InvoiceDetail>? invoiceDetails,
    bool includeTemporary = false,
  }) {
    final result = <SubmitDetail>[];

    for (final submit in submits) {
      if ((!includeTemporary && submit.isTemp) ||
          submit.syncStatus == SyncStatus.deleted) {
        continue;
      }
      for (final submitted in submit.details) {
        if (submitted.syncStatus == SyncStatus.deleted ||
            submitted.wareUuid != detail.wareUuid) {
          continue;
        }

        final rawLineUuid = submitted.invoiceDetailUuid?.trim() ?? '';
        final explicitLineUuid = rawLineUuid == '0' ? '' : rawLineUuid;
        if (explicitLineUuid.isNotEmpty &&
            explicitLineUuid != (detail.uuid?.trim() ?? '')) {
          // A legacy supply row can point to a detail UUID that was replaced
          // during migration. Ignore it only when that UUID still belongs to
          // another live line; otherwise match by the stable ware/color key.
          final pointsToAnotherLiveLine =
              invoiceDetails?.any(
                (candidate) =>
                    candidate.syncStatus != SyncStatus.deleted &&
                    candidate.uuid == explicitLineUuid,
              ) ??
              false;
          if (pointsToAnotherLiveLine) continue;
        }

        // Older delivery rows often have no color even though the invoice
        // line has a color snapshot. When there is only one live line for
        // this ware, that colorless row is the valid delivery for it. An
        // explicit invoice-detail UUID remains authoritative even if its
        // legacy color field is empty.
        if (explicitLineUuid.isEmpty) {
          final submittedColor = (submitted.colorUuid ?? '').trim();
          final detailColor = (detail.colorUuid ?? '').trim();
          final sameWareLines = invoiceDetails
              ?.where(
                (candidate) =>
                    candidate.syncStatus != SyncStatus.deleted &&
                    candidate.syncStatus != SyncStatus.deletedSynced &&
                    candidate.wareUuid == detail.wareUuid,
              )
              .length;
          final exactColor = submittedColor == detailColor;
          final legacyColorlessMatch =
              submittedColor.isEmpty &&
              detailColor.isNotEmpty &&
              sameWareLines == 1;
          if (!exactColor && !legacyColorlessMatch) continue;
        }
        result.add(submitted);
      }
    }
    return result;
  }

  static int forDetail(
    InvoiceDetail detail,
    Iterable<Submit> submits, {
    Iterable<InvoiceDetail>? invoiceDetails,
    DateTime? returnedThrough,
  }) {
    final submitted = submittedDetailsFor(
      detail,
      submits,
      invoiceDetails: invoiceDetails,
    );
    return forSubmittedDetails(
      detail,
      submitted,
      returnedThrough: returnedThrough,
    );
  }

  static int forSubmittedDetails(
    InvoiceDetail detail,
    Iterable<SubmitDetail> submitted, {
    DateTime? returnedThrough,
  }) {
    var cost = 0.0;
    var submittedQty = 0.0;
    final fallbackPrice = currentPriceForUndelivered(detail);
    for (final line in submitted) {
      submittedQty += line.qty;
      // Some legacy supplier rows stored a zero snapshot even though the
      // invoice line still has a usable purchase price.
      final linePrice = line.price > 0 ? line.price : fallbackPrice;
      cost += line.qty * linePrice;
      for (final returned in line.returneds) {
        if (returned.isTemp ||
            returned.syncStatus == SyncStatus.deleted ||
            (returnedThrough != null &&
                returned.date.isAfter(returnedThrough))) {
          continue;
        }
        cost -= returned.qty * linePrice;
      }
    }

    final undeliveredQty = math.max(0.0, detail.qty - submittedQty);
    // Undelivered customer-invoice quantity is still valued at the current
    // catalog purchase price. The snapshot is only a legacy fallback for
    // records whose ware is no longer available or has no current price.
    return (cost + undeliveredQty * fallbackPrice).toInt();
  }

  /// The unit cost shown beside an invoice line. Prefer the historical
  /// supplier price when any quantity has been sent.
  static int unitPriceForDetail(
    InvoiceDetail detail, {
    Iterable<SubmitDetail> submittedDetails = const [],
  }) {
    var quantity = 0.0;
    var amount = 0.0;
    final fallbackPrice = currentPriceForUndelivered(detail);
    for (final line in submittedDetails) {
      if (line.syncStatus == SyncStatus.deleted) continue;
      quantity += line.qty;
      amount += line.qty * (line.price > 0 ? line.price : fallbackPrice);
    }
    if (quantity > 0) return (amount / quantity).round();
    // Before delivery, the customer invoice must follow the current ware
    // purchase price. Once delivery exists, its historical supplier price is
    // handled above from the submitted details.
    return currentPriceForUndelivered(detail);
  }
}
